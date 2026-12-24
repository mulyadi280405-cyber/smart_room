# SmartRoom

Aplikasi Flutter untuk pantau suhu ruangan dan atur pendingin lab otomatis. Dibuat untuk proyek akhir Praktikum Pemrograman Mobile.

## Anggota Kelompok
- Muhammad Mulyadi Sukri (241011140)
- Jeremia Anderason Sipayung (241011096)
- M Haydar (241011132)

## Fitur yang Sudah Jalan
- Autentikasi Firebase Auth (login, daftar akun, dan AuthGate otomatis).
- Dasbor perangkat sensor: lihat suhu tiap ruangan, tambah/hapus perangkat, dan simulasi ubah suhu.
- Sinkronisasi realtime Cloud Firestore per akun (`users/{uid}/devices` dan `users/{uid}/logs`) lengkap dengan aturan keamanan (`firestore.rules`).
- Notifikasi push FCM (simpan `fcmToken` ke Firestore serta terima pesan foreground dan background).
- Aturan otomasi: atur batas suhu (set point) dan saklar otomasi pendingin pakai Provider.
- Cuaca luar: ambil suhu sekitar Parepare dari API Open-Meteo lalu bandingkan dengan rata-rata suhu ruangan.
- Laporan insiden: kirim laporan lewat POST ke JSONPlaceholder. Kalau sedang offline, laporan disimpan dulu jadi draf dan bisa dikirim ulang saat online.
- Penyimpanan lokal: tema gelap dan set point disimpan di `shared_preferences`; data perangkat, cache cuaca, dan draf laporan disimpan di SQLite (`smart_room.db`).
- Log kejadian: riwayat perubahan suhu dan status pendingin, bisa dicari dan difilter khusus peringatan.

## Rencana Selanjutnya
- App icon, splash screen, signing keystore, dan build APK/AAB release.
- Dokumentasi profiling Flutter DevTools.

## API dan Layanan yang Dipakai
- Firebase Authentication, Cloud Firestore, dan Firebase Cloud Messaging (FCM).
- Open-Meteo (`https://api.open-meteo.com/v1/forecast`) untuk data cuaca luar.
- JSONPlaceholder (`https://jsonplaceholder.typicode.com/posts`) untuk tes kirim laporan insiden.

## Tabel SQLite (`smart_room.db`)
- `devices_cache` : daftar perangkat sensor dan suhu terakhir.
- `weather_cache` : data cuaca terakhir untuk tampilan offline.
- `pending_reports` : draf laporan yang belum terkirim ke server.

## Cara Menjalankan

```bash
flutter pub get
flutter run
```

Untuk cek kode dan jalankan test:

```bash
flutter analyze
flutter test
```

Untuk jalankan integration test di emulator/HP:

```bash
flutter test integration_test/app_test.dart
```
