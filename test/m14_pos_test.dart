import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:smartkasir_app/helpers/database_helper.dart';
import 'package:smartkasir_app/models/cart_item.dart';
import 'package:smartkasir_app/models/produk.dart';
import 'package:smartkasir_app/models/transaksi.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    tempDir = await Directory.systemTemp.createTemp('smartkasir_test_');
    await databaseFactory.setDatabasesPath(tempDir.path);
  });

  tearDownAll(() async {
    final db = await DatabaseHelper.instance.database;
    await db.close();
    if (await tempDir.exists()) {
      try {
        await tempDir.delete(recursive: true);
      } catch (_) {}
    }
  });

  group('Model CartItem (Tahap 4.1)', () {
    test('menghitung subtotal dan memvalidasi batas stok fisik', () {
      const produk = Produk(
        id: 1,
        kodeProduk: 'PRD-001',
        nama: 'Kopi Susu',
        kategori: 'Minuman',
        hargaBeli: 10000,
        hargaJual: 18000,
        stok: 2,
        gambarUrl: '',
      );

      final item = CartItem(produk: produk);
      expect(item.kuantiti, 1);
      expect(item.subtotal, 18000);

      expect(item.tambahKuantiti(), isTrue);
      expect(item.kuantiti, 2);
      expect(item.subtotal, 36000);

      // Melebihi stok (2) harus ditolak
      expect(item.tambahKuantiti(), isFalse);
      expect(item.kuantiti, 2);

      // Kurangi kembali ke 1
      expect(item.kurangiKuantiti(), isTrue);
      expect(item.kuantiti, 1);

      // Tidak bisa kurang dari 1
      expect(item.kurangiKuantiti(), isFalse);
      expect(item.kuantiti, 1);
    });
  });

  group('Model Transaksi & DetailTransaksi (Tahap 4.2)', () {
    test('serialisasi dan deserialisasi toMap/fromMap bekerja akurat', () {
      const trx = Transaksi(
        id: 10,
        nomorFaktur: 'INV-20261202-001',
        tanggalTransaksi: '2026-12-02T09:00:00.000',
        idKaryawan: 1,
        idPelanggan: 2,
        totalItem: 3,
        totalBelanja: 54000,
        nominalBayar: 60000,
        nominalKembali: 6000,
        metodePembayaran: 'TUNAI',
        statusTransaksi: 'SELESAI',
        namaKaryawan: 'Ahmad Kasir',
        namaPelanggan: 'Budi Santoso',
      );

      final map = trx.toMap();
      map['nama_karyawan'] = 'Ahmad Kasir';
      map['nama_pelanggan'] = 'Budi Santoso';
      final parsed = Transaksi.fromMap(map);

      expect(parsed.id, 10);
      expect(parsed.nomorFaktur, 'INV-20261202-001');
      expect(parsed.totalBelanja, 54000);
      expect(parsed.nominalKembali, 6000);
      expect(parsed.namaKaryawan, 'Ahmad Kasir');
      expect(parsed.namaPelanggan, 'Budi Santoso');

      const detail = DetailTransaksi(
        id: 5,
        idTransaksi: 10,
        idProduk: 1,
        namaProduk: 'Kopi Susu',
        hargaSatuan: 18000,
        jumlahQty: 3,
        subtotal: 54000,
      );
      final parsedDetail = DetailTransaksi.fromMap(detail.toMap());
      expect(parsedDetail.idTransaksi, 10);
      expect(parsedDetail.jumlahQty, 3);
      expect(parsedDetail.subtotal, 54000);
    });
  });

  group('DatabaseHelper v4 & Transaksi ACID (Tahap 4.3)', () {
    test('seeding awal, simpanTransaksi ACID, potong stok, dan omzet hari ini',
        () async {
      final dbHelper = DatabaseHelper.instance;
      final produkSebelum = await dbHelper.getAllProduk();
      expect(produkSebelum.length, 6);

      final targetProduk = produkSebelum.firstWhere((p) => p.stok >= 5);
      final stokAwal = targetProduk.stok;

      final trxAwal = await dbHelper.getAllTransaksi();
      expect(trxAwal.length, 2);

      final faktur = await dbHelper.generateNomorFaktur();
      expect(faktur, startsWith('INV-'));
      expect(faktur, endsWith('-003'));

      final trxBaru = Transaksi(
        nomorFaktur: faktur,
        tanggalTransaksi: DateTime.now().toIso8601String(),
        idKaryawan: 1,
        idPelanggan: 1,
        totalItem: 2,
        totalBelanja: targetProduk.hargaJual * 2,
        nominalBayar: targetProduk.hargaJual * 2 + 5000,
        nominalKembali: 5000,
        metodePembayaran: 'TUNAI',
      );

      final detailBaru = DetailTransaksi(
        idTransaksi: 0,
        idProduk: targetProduk.id!,
        namaProduk: targetProduk.nama,
        hargaSatuan: targetProduk.hargaJual,
        jumlahQty: 2,
        subtotal: targetProduk.hargaJual * 2,
      );

      final idBaru = await dbHelper.simpanTransaksi(trxBaru, [detailBaru]);
      expect(idBaru, greaterThan(0));

      // Verifikasi stok terpotong otomatis
      final produkSesudah = await dbHelper.getAllProduk();
      final updatedProduk =
          produkSesudah.firstWhere((p) => p.id == targetProduk.id);
      expect(updatedProduk.stok, stokAwal - 2);

      // Verifikasi detail transaksi tersimpan & JOIN nama kasir/pelanggan
      final semuaTrx = await dbHelper.getAllTransaksi();
      expect(semuaTrx.length, 3);
      expect(semuaTrx.first.nomorFaktur, faktur);
      expect(semuaTrx.first.namaKaryawan, 'Ahmad Kasir');
      expect(semuaTrx.first.namaPelanggan, 'Warung Bu Siti');

      final details = await dbHelper.getDetailTransaksi(idBaru);
      expect(details.length, 1);
      expect(details.first.jumlahQty, 2);

      // Verifikasi ringkasan omzet hari ini
      final omzet = await dbHelper.getRingkasanOmzetHariIni();
      expect(omzet['total_transaksi'], 3);
      expect(omzet['total_item_terjual'], 7);
    });
  });
}
