# PROPOSAL PROYEK AKHIR PEMROGRAMAN MOBILE

## A. Identitas & Ringkasan Proyek
- **Judul Aplikasi:** SmartRoom — Aplikasi Monitoring dan Otomasi Suhu Ruangan Berbasis Android (Flutter)
- **Pilihan Soal:** Soal D (SmartRoom: Monitoring dan Otomasi Ruangan)
- **Kelas / Program Studi:** `[IK24-B]` / Ilmu Komputer (Konsentrasi Software Engineering)
- **Anggota Kelompok:**
  1. `[Jeremia Anderson Sipayung]` — `[241011096]`
  2. `[Muhammad Mulyadi Sukri]` — `[241011140]`
  3. `[M Hayadar]` — `[241011132]`

### Deskripsi Singkat
SmartRoom membantu pengelola laboratorium memantau suhu ruangan secara realtime, membandingkannya dengan suhu luar ruangan dari API Open-Meteo, mengatur set point suhu dan saklar otomasi pendingin, mencatat log kejadian saat suhu melewati ambang batas, serta menerima notifikasi peringatan melalui Firebase Cloud Messaging (FCM).

---

## B. User Story (10 Skenario)
1. Sebagai pengguna, saya ingin mendaftar dan masuk menggunakan email dan kata sandi agar data perangkat ruangan saya tersimpan aman per akun.
2. Sebagai pengguna, saya ingin melihat dasbor daftar perangkat dan suhu ruangan saat ini agar dapat memantau kondisi laboratorium secara realtime.
3. Sebagai pengguna, saya ingin membuka halaman detail perangkat untuk melihat lokasi, suhu terakhir, status pendingin, dan menyimulasikan perubahan suhu.
4. Sebagai pengguna, saya ingin mengatur set point suhu dan menyalakan/mematikan aturan otomasi agar pendingin aktif otomatis ketika suhu melampaui batas.
5. Sebagai pengguna, saya ingin melihat log kejadian saat suhu melebihi set point agar dapat meninjau riwayat anomali suhu ruangan.
6. Sebagai pengguna, saya ingin membandingkan suhu ruangan dengan suhu luar ruangan dari API Open-Meteo agar memahami pengaruh cuaca sekitar.
7. Sebagai pengguna, saya ingin mengirim laporan insiden suhu ke layanan eksternal (REST API) dan menyimpannya sebagai draf lokal saat offline agar laporan tidak hilang.
8. Sebagai pengguna, saya ingin tetap dapat melihat data perangkat dan cuaca terakhir saat tidak ada koneksi internet (pola offline-first).
9. Sebagai pengguna, saya ingin menerima notifikasi push (FCM) ketika suhu melampaui batas agar dapat segera mengambil tindakan.
10. Sebagai pengguna, saya ingin mengubah tema (Mode Gelap/Terang) dan preferensi set point default yang tersimpan permanen di perangkat.

---

## C. Rancangan Wireframe & Alur Navigasi (8 Halaman)
1. **WelcomePage:** Logo aplikasi, deskripsi singkat SmartRoom, tombol **Masuk** dan **Daftar** (Tahap 1 memakai tombol langsung ke dasbor, Tahap 3 dihubungkan ke `AuthGate`).
2. **LoginPage & RegisterPage:** Form validasi email, kata sandi (dengan tombol tampil/sembunyi), serta nama dan NIM pada halaman registrasi.
3. **DashboardPage (Home):** AppBar dengan chip jumlah log (`Selector`), `Drawer` navigasi, kartu ringkasan status otomasi, dan daftar kartu perangkat (`SmartDevice`) beserta suhu dan status pendingin.
4. **DeviceDetailPage:** Menerima object `SmartDevice` lewat constructor; menampilkan lokasi, suhu terakhir, indikator status pendingin, slider simulasi suhu sensor, dan saklar pendingin manual.
5. **AutomationPage:** Saklar aktif/nonaktif aturan otomasi dan slider pengatur set point suhu (16 °C - 35 °C).
6. **OutdoorWeatherPage:** Menampilkan suhu luar ruangan dari API Open-Meteo (`FutureBuilder`), banner mode offline saat membaca cache SQLite, serta tombol **Kirim Laporan Insiden** (`POST` + penyimpanan draf lokal saat offline + badge sinkronisasi).
7. **LogsPage:** Daftar log kejadian realtime dari Cloud Firestore (`StreamBuilder`) dengan filter kejadian peringatan suhu.
8. **SettingsPage:** Saklar Mode Gelap, nilai set point default, informasi jumlah cache SQLite dan draf pending, serta tombol hapus cache.

---

## D. Rancangan Struktur Data

### 1. Model Dart (`lib/models/`)
- `User`: `name`, `nim`, `email`, `age`, `role`
- `SmartDevice`: `id`, `name`, `location`, `temperature`, `isCoolerOn`, `updatedAt`
- `RoomLog`: `id`, `deviceName`, `temperature`, `setPoint`, `message`, `isAlert`, `createdAt`
- `WeatherData`: `city`, `temperature`, `windSpeed`, `fetchedAt`
- `PendingReport`: `id`, `title`, `body`, `createdAt`, `synced`

### 2. Tabel SQLite (`smart_room.db`)
- `devices_cache` (`id TEXT PRIMARY KEY, name TEXT, location TEXT, temperature REAL, is_cooler_on INTEGER, updated_at TEXT`)
- `weather_cache` (`id INTEGER PRIMARY KEY, city TEXT, temperature REAL, wind_speed REAL, fetched_at TEXT`)
- `pending_reports` (`id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT, body TEXT, created_at TEXT, synced INTEGER DEFAULT 0`)

### 3. Koleksi Cloud Firestore
- `users/{uid}`: `name`, `nim`, `email`, `age`, `role`, `fcmToken`, `setPoint`, `automationEnabled`, `createdAt`
- `users/{uid}/devices/{deviceId}`: `name`, `location`, `temperature`, `isCoolerOn`, `updatedAt`
- `users/{uid}/logs/{logId}`: `deviceName`, `temperature`, `setPoint`, `message`, `isAlert`, `createdAt`

---

> Catatan format pengumpulan PDF: kertas A4, font Times New Roman 12 pt, spasi 1,15, margin kiri 3 cm, kanan 2 cm, atas 3 cm, dan bawah 2 cm.
