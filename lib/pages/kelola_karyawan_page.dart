import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/karyawan.dart';
import '../helpers/database_helper.dart';

class KelolaKaryawanPage extends StatefulWidget {
  const KelolaKaryawanPage({super.key});

  @override
  State<KelolaKaryawanPage> createState() => _KelolaKaryawanPageState();
}

class _KelolaKaryawanPageState extends State<KelolaKaryawanPage> {
  List<Karyawan> _karyawanList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _muatKaryawan();
  }

  Future<void> _muatKaryawan() async {
    setState(() => _isLoading = true);
    final data = await DatabaseHelper.instance.getAllKaryawan();
    setState(() {
      _karyawanList = data;
      _isLoading = false;
    });
  }

  Future<void> _pilihSebagaiKasirAktif(Karyawan k) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('active_cashier_name', k.namaKaryawan);
    await prefs.setString('nama_kasir_aktif', k.namaKaryawan);
    if (k.id != null) {
      await prefs.setInt('active_cashier_id', k.id!);
      await prefs.setInt('id_kasir_aktif', k.id!);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${k.namaKaryawan} dijadikan kasir aktif shift ini'),
        backgroundColor: const Color(0xFF1E3A8A),
      ),
    );
    Navigator.pop(context, true);
  }

  void _dialogTambahKaryawan() {
    final namaCtrl = TextEditingController();
    final pinCtrl = TextEditingController();
    String peran = 'Kasir';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Tambah Karyawan'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: namaCtrl,
                  decoration: const InputDecoration(labelText: 'Nama Karyawan'),
                ),
                TextField(
                  controller: pinCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'PIN (4 digit)'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: peran,
                  items: const [
                    DropdownMenuItem(value: 'Kasir', child: Text('Kasir')),
                    DropdownMenuItem(value: 'Manajer', child: Text('Manajer')),
                    DropdownMenuItem(value: 'Supervisor', child: Text('Supervisor')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() => peran = val);
                    }
                  },
                  decoration: const InputDecoration(labelText: 'Peran / Jabatan'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (namaCtrl.text.trim().isEmpty || pinCtrl.text.trim().isEmpty) return;
                final baru = Karyawan(
                  namaKaryawan: namaCtrl.text.trim(),
                  pin: pinCtrl.text.trim(),
                  peran: peran,
                );
                await DatabaseHelper.instance.insertKaryawan(baru);
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                _muatKaryawan();
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Staf Karyawan'),
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _karyawanList.isEmpty
              ? const Center(child: Text('Belum ada staf karyawan.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _karyawanList.length,
                  itemBuilder: (context, index) {
                    final k = _karyawanList[index];
                    return Card(
                      elevation: 1,
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFF1E3A8A),
                          child: Text(
                            k.namaKaryawan.isNotEmpty ? k.namaKaryawan[0].toUpperCase() : 'K',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        title: Text(k.namaKaryawan, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('Peran: ${k.peran} | PIN: ****'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.check_circle_outline, color: Color(0xFF0D9488)),
                              tooltip: 'Set Kasir Aktif',
                              onPressed: () => _pilihSebagaiKasirAktif(k),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.red),
                              tooltip: 'Hapus',
                              onPressed: () async {
                                await DatabaseHelper.instance.deleteKaryawan(k.id!);
                                _muatKaryawan();
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _dialogTambahKaryawan,
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}
