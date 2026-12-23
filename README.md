# SmartRoom — Proyek Akhir Pemrograman Mobile (Tahap 1 / Minggu 1)

Aplikasi Android berbasis Flutter untuk **monitoring suhu ruangan dan otomasi pendingin laboratorium** (Soal D: SmartRoom).

> **Catatan:** Arsip ZIP ini berisi kode sumber fondasi **Tahap 1 (Minggu 1)** — model, state management `Provider`, dan kerangka navigasi multi-halaman — serta draf proposal singkat. Folder platform native (`android/`, dll.) tidak disertakan agar arsip tetap ringan dan bebas konflik path SDK.

## Anggota Kelompok
- `[Nama 1]` — `[NIM 1]`
- `[Nama 2]` — `[NIM 2]`
- `[Nama 3]` — `[NIM 3]`

## Cara Membuka dan Menjalankan Project

1. Ekstrak file `smart_room_tahap1.zip`.
2. Buka folder `smart_room` menggunakan **VS Code** atau **Android Studio**.
3. Buka terminal di dalam folder `smart_room`, lalu jalankan perintah berikut untuk membuat folder platform Android (file di `lib/`, `pubspec.yaml`, dan `test/` tidak akan tertimpa):

   ```bash
   flutter create . --project-name smart_room --platforms android
   ```

4. Unduh dependency dan cek analisis kode:

   ```bash
   flutter pub get
   flutter analyze
   flutter test
   ```

5. Jalankan aplikasi di emulator atau perangkat Android:

   ```bash
   flutter run
   ```

6. Inisialisasi Git untuk *check-off* Minggu 1:

   ```bash
   git init
   git add .
   git commit -m "feat(minggu-1): tambah model, kerangka Provider, dan navigasi SmartRoom"
   ```

## Persiapan Firebase (Lanjutan Minggu 1)
1. Buat project baru di Firebase Console (mis. `smart-room-ith`).
2. Aktifkan **Authentication > Email/Password** dan buat **Cloud Firestore Database** (*production mode*).
3. Jalankan `firebase login` lalu `flutterfire configure` di folder root `smart_room/` (pilih platform **Android**).

## Fitur Tahap 1 (Sudah Aktif)
- Navigasi multi-halaman (7 halaman): `WelcomePage`, `DashboardPage` (dengan `Drawer`), `DeviceDetailPage` (passing object `SmartDevice`), `AutomationPage`, `OutdoorWeatherPage` (kerangka Tahap 2), `LogsPage`, dan `SettingsPage`.
- State management dengan `MultiProvider`, `ThemeState` (Mode Gelap/Terang), dan `AutomationState` (daftar perangkat, set point suhu, saklar otomasi, simulasi suhu, dan log kejadian).
- Penggunaan `context.watch`, `context.select`, `context.read`, `Consumer`, dan `Selector`.

## Struktur Folder
```text
smart_room/
├── lib/
│   ├── main.dart
│   ├── models/
│   │   ├── room_log.dart
│   │   └── smart_device.dart
│   ├── state/
│   │   ├── automation_state.dart
│   │   └── theme_state.dart
│   ├── services/          # (Tahap 2 & 3)
│   ├── storage/           # (Tahap 2)
│   ├── messaging/         # (Tahap 3)
│   └── pages/
│       ├── automation_page.dart
│       ├── dashboard_page.dart
│       ├── device_detail_page.dart
│       ├── logs_page.dart
│       ├── outdoor_weather_page.dart
│       ├── settings_page.dart
│       └── welcome_page.dart
├── test/
│   ├── helpers/
│   ├── unit/
│   ├── widget/
│   └── widget_test.dart
├── integration_test/
├── tool/
├── analysis_options.yaml
├── PROPOSAL_SMARTROOM.md
├── pubspec.yaml
└── README.md
```

## Tahap Berikutnya
- **Tahap 2 (Minggu 2):** REST API Open-Meteo (`GET`) + laporan insiden (`POST`), `shared_preferences`, dan SQLite *offline-first* beserta sinkronisasi draf.
- **Tahap 3 (Minggu 3):** Firebase Auth (`AuthGate`), Cloud Firestore realtime + Security Rules, FCM, unit/widget/integration test, dan DevTools.
- **Tahap 4 (Minggu 4):** App icon, splash screen, signing keystore, build release APK & AAB, dokumentasi laporan PDF, dan video demo.
