# SmartRoom

Aplikasi Android berbasis Flutter untuk memantau suhu ruangan dan mengatur otomasi pendingin laboratorium. Dibuat untuk proyek akhir mata kuliah Praktikum Pemrograman Mobile.

## Anggota Kelompok
- Muhammad Mulyadi Sukri (241011140)
- Jeremia Anderson Sipayung (241011096)
- M Haydar (241011132)

## Fitur

Yang sudah jalan (Minggu 1):
- Halaman Welcome, Dashboard perangkat, Detail Perangkat, Aturan Otomasi, Log Kejadian, Cuaca Luar (kerangka), dan Pengaturan.
- Drawer navigasi dan pengiriman data objek `SmartDevice` antar halaman.
- State management pakai Provider (`MultiProvider`):
  - `ThemeState` untuk mode gelap/terang.
  - `AutomationState` untuk daftar perangkat, atur set point suhu, saklar otomasi, simulasi suhu, dan log kejadian.

Yang menyusul (Minggu 2 - 4):
- Ambil data suhu luar ruangan dari API Open-Meteo dan kirim laporan insiden (`POST`).
- Simpan tema dan preferensi di `shared_preferences`, serta cache dan draf laporan offline di SQLite.
- Login email/password, sync data perangkat dan log realtime lewat Firebase Firestore, plus notifikasi FCM.
- Unit test, widget test, integration test, dan build APK/AAB release.

## API yang Dipakai (Rencana)
- Open-Meteo (`https://api.open-meteo.com`) untuk data suhu luar ruangan (`GET`).
- JSONPlaceholder (`https://jsonplaceholder.typicode.com/posts`) untuk simulasi kirim laporan insiden (`POST`).

## Rancangan Struktur Data

SQLite (`smart_room.db`):
- `devices_cache` (`id`, `name`, `location`, `temperature`, `is_cooler_on`, `updated_at`)
- `weather_cache` (`id`, `city`, `temperature`, `wind_speed`, `fetched_at`)
- `pending_reports` (`id`, `title`, `body`, `created_at`, `synced`)

Firestore:
- `users/{uid}` -> `name`, `nim`, `email`, `age`, `role`, `fcmToken`, `setPoint`, `automationEnabled`, `createdAt`
- `users/{uid}/devices/{deviceId}` -> `name`, `location`, `temperature`, `isCoolerOn`, `updatedAt`
- `users/{uid}/logs/{logId}` -> `deviceName`, `temperature`, `setPoint`, `message`, `isAlert`, `createdAt`

## Cara Menjalankan

Pastikan Flutter SDK sudah terpasang dan emulator/HP Android sudah terhubung.

```bash
flutter pub get
flutter run
```

Untuk cek kode dan menjalankan test:

```bash
flutter analyze
flutter test
```

## Struktur Folder `lib/`

```text
lib/
├── main.dart
├── models/       # smart_device.dart, room_log.dart
├── state/        # automation_state.dart, theme_state.dart
├── pages/        # welcome, dashboard, device_detail, automation, logs, outdoor_weather, settings
├── services/     # diisi di tahap API & Firebase
├── storage/      # diisi di tahap SQLite & shared_preferences
└── messaging/    # diisi di tahap FCM
```

## Catatan
- Proposal proyek ada di file `PROPOSAL_SMARTROOM.md`.
- File kredensial seperti `android/key.properties` dan `*.jks` diabaikan lewat `.gitignore`.
