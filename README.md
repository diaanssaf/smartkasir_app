# SmartKasir App — Perbaikan Praktikum Minggu 10

Proyek ini berisi source Flutter yang disesuaikan dengan Petunjuk Praktikum Mobile Programming Minggu 10.

## Perbaikan yang diterapkan

1. Tema utama menggunakan Material 3 dengan warna Teal (Live Tweak 1).
2. Splash screen menghitung mundur 10 detik, lalu berpindah otomatis ke navigasi utama (Live Tweak 2).
3. Katalog berisi tepat 6 produk dengan ID unik 1–6.
4. Produk pertama, Kopi Susu Gula Aren 250ml, memiliki `diskonPersen: 20` sehingga badge PROMO 20% muncul (Live Tweak 3).
5. Aksen dashboard, navigasi, dan splash diselaraskan dengan tema Teal.
6. Teks countdown yang sebelumnya tampil ganda pada splash screen dirapikan menjadi satu.

## Cara menggunakan di Antigravity IDE / VS Code

1. Ekstrak folder proyek ini.
2. Buka folder `smartkasir_app` melalui **File → Open Folder...**.
3. Pastikan Flutter SDK sudah terpasang dan target perangkat dipilih **Chrome**.
4. Buka terminal IDE pada folder proyek, jalankan `flutter pub get`.
5. Jalankan aplikasi dengan **Run → Run Without Debugging** atau `flutter run -d chrome`.
6. Periksa splash screen 10 detik, empat tab navigasi, filter kategori, badge stok, format Rupiah, dan badge PROMO 20% pada Kopi Susu.

## Catatan verifikasi

Source telah diperiksa dan diperbaiki secara statis berdasarkan modul. Lingkungan penyusunan file ini tidak memiliki Flutter/Dart SDK, jadi kompilasi akhir (`flutter analyze` dan `flutter run -d chrome`) tetap harus dijalankan di laptop yang memiliki Flutter SDK. Jangan menganggap bebas error kompilasi sebelum dua perintah verifikasi tersebut selesai tanpa error.
