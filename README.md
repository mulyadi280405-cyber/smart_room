# SmartRoom

Aplikasi Flutter untuk pantau suhu ruangan dan atur pendingin lab otomatis. Dibuat untuk proyek akhir Praktikum Pemrograman Mobile.

## Anggota Kelompok
- Muhammad Mulyadi Sukri (241011140)
- Jeremia Anderson Sipayung (241011096)
- M Haydar (241011132)

## Fitur yang Sudah Jalan
- Dasbor perangkat sensor: lihat suhu tiap ruangan, tambah/hapus perangkat, dan simulasi ubah suhu.
- Aturan otomasi: atur batas suhu (set point) dan saklar otomasi pendingin pakai Provider.
- Cuaca luar: ambil suhu sekitar Parepare dari API Open-Meteo lalu bandingkan dengan rata-rata suhu ruangan.
- Laporan insiden: kirim laporan lewat POST ke JSONPlaceholder. Kalau sedang offline, laporan disimpan dulu jadi draf dan bisa dikirim ulang saat online.
- Penyimpanan lokal: tema gelap dan set point disimpan di `shared_preferences`; data perangkat, cache cuaca, dan draf laporan disimpan di SQLite (`smart_room.db`).
- Log kejadian: riwayat perubahan suhu dan status pendingin, bisa dicari dan difilter khusus peringatan.

## Rencana Selanjutnya
- Login email/password pakai Firebase Auth.
- Sinkronisasi data perangkat dan log ke Firestore + notifikasi FCM.
- Lengkapi unit/widget/integration test dan build APK release.

## API yang Dipakai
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