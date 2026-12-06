# DEVELOPMENT PLAN & ACTIONABLE TASK LIST
## Rancang Bangun Aplikasi On-Demand Jasa Bengkel Berjalan Menggunakan Algoritma Haversine Formula Berbasis Mobile

---

## 1. Strategi & Struktur Proyek

Untuk mempermudah pengelolaan kode, pengujian independen, dan penyusunan lampiran laporan tugas akhir, proyek diorganisasikan dengan arsitektur **Multi-Package / Monorepo Workspace**:

```text
on-demand/
├── docs/                   # Dokumen SRS, SDD, Laporan Bab 1-5, Format Kuesioner SUS
├── backend/                # REST API Server, WebSocket, Haversine Engine (Node.js/TypeScript)
│   ├── src/
│   │   ├── modules/
│   │   │   ├── auth/       # JWT Auth, Register User & Mitra
│   │   │   ├── haversine/  # Service & Controller komputasi jarak radius Haversine
│   │   │   ├── orders/     # Dispatching order, Lifecycle state machine
│   │   │   ├── mechanics/  # Lokasi mekanik, status online/offline
│   │   │   └── services/   # Master katalog perbaikan (tambal ban, aki, mogok, dll)
│   │   ├── database/       # Migrasi & Seeder PostgreSQL/Prisma
│   │   └── utils/          # Helper matematika & format respon API
│   └── tests/              # Unit test Haversine & Integration test API (Jest)
├── mobile_customer/        # Mobile App Pelanggan (Flutter)
│   ├── lib/
│   │   ├── core/           # Network client (Dio), GeoLocation service, Map helper
│   │   ├── features/       # Auth, Map Pinpoint, Nearby Mechanic, Tracking, Review
│   │   └── widgets/        # Reusable UI component (Custom Buttons, Card Bengkel)
└── mobile_mechanic/        # Mobile App Mekanik (Flutter) - atau modul role terpisah
    ├── lib/
        ├── features/       # Order Incoming Modal, Turn-by-Turn Map Launcher, Status Progress
```

---

## 2. Pemilihan & Spesifikasi Teknologi (Technology Stack)

Berikut adalah rincian lengkap tumpukan teknologi (*technology stack*), dependensi utama, dan justifikasi ilmiah/teknis yang digunakan dalam rancang bangun sistem ini:

### 2.1. Tabel Matriks Teknologi

| Lapisan Sistem / Komponen | Teknologi Terpilih | Versi Minimum | Peran & Tanggung Jawab Utama |
| :--- | :--- | :--- | :--- |
| **Mobile Frontend (Client)** | **Flutter (Dart)** | SDK 3.22+ / Dart 3.4+ | Antarmuka pengguna lintas platform (Android/iOS) untuk Pelanggan & Mitra Mekanik. |
| **Backend REST API** | **Node.js + Express / NestJS (TypeScript)** | Node v20 LTS / TS 5.4+ | Server pemrosesan logika bisnis, komputasi algoritma Haversine, manajemen transaksi order, dan REST API. |
| **Basis Data Relasional** | **PostgreSQL + PostGIS** | PostgreSQL 16+ | Penyimpanan data pengguna, riwayat pesanan, katalog perbaikan, serta indexing koordinat spasial. |
| **Object-Relational Mapping (ORM)** | **Prisma ORM** | Prisma 5.x+ | Type-safe database client, skema deklaratif, automated migration, dan seeder data dummy bengkel. |
| **Peta & Geolocation Platform** | **Google Maps Platform** | Maps SDK v3.x | Visualisasi peta interaktif, reverse-geocoding alamat, dan penyedia rute navigasi. |
| **Komunikasi Realtime** | **Socket.io / WebSockets** | Socket.io 4.7+ | Live-tracking posisi mekanik di peta secara realtime dengan latensi rendah (< 500ms). |
| **Push Notifications** | **Firebase Cloud Messaging (FCM)** | FCM v9+ | Mengirim notifikasi order darurat masuk saat aplikasi mekanik berada di background atau layar terkunci. |
| **Autentikasi & Keamanan** | **JWT (JSON Web Token) & Bcrypt** | Standard RFC 7519 | Otentikasi stateless berbasis token dan hashing kata sandi aman. |
| **State Management (Mobile)** | **Flutter BLoC / Riverpod** | BLoC 8.x / Riverpod 2.x | Pemisahan *Business Logic* dari antarmuka UI secara modular dan mudah diuji. |
| **Pengujian Perangkat Lunak** | **Jest & Supertest** (Backend)<br>**Flutter Test** (Mobile) | Jest 29+ | Unit testing fungsi matematis Haversine, pengujian API, dan uji antarmuka. |
| **Deployment / Infrastruktur** | **Docker, VPS Linux (Ubuntu), Nginx** | Ubuntu 22.04 LTS | Kontainerisasi layanan server, reverse proxy HTTPS dengan sertifikat SSL Let's Encrypt gratis. |

---

### 2.2. Justifikasi Teknis Pemilihan Teknologi

1. **Mengapa Flutter (Dart) untuk Mobile App?**
   - **Single Codebase**: Mengembangkan dua sisi aplikasi (Pelanggan dan Mekanik) secara cepat dan konsisten tanpa harus mengelola dua bahasa native berbeda (Java/Kotlin dan Swift).
   - **Performa Native AOT (Ahead-of-Time)**: Flutter dikompilasi langsung ke kode mesin ARM native, memastikan render peta (*Google Maps SDK*) berjalan mulus pada 60 FPS tanpa stuttering (*bridge lag*) seperti pada framework berbasis hybrid WebView.
   - **Ekosistem Geospasial Matang**: Plugin resmi Flutter seperti `google_maps_flutter` dan `geolocator` memiliki stabilitas tinggi dalam mengakses chip GPS perangkat serta menangani permission di Android dan iOS.

2. **Mengapa Node.js (TypeScript) untuk Backend & Engine Haversine?**
   - **Non-Blocking Asynchronous I/O**: Sangat efisien dalam melayani request simultan (*concurrency*) ketika puluhan mekanik mengirimkan broadcast koordinat lokasi terkini mereka secara berkala.
   - **Eksekusi Komputasi Haversine Instan**: Operasi trigonometri Haversine Formula dieksekusi langsung di memori CPU server dalam hitungan mikrodetik ($< 1\text{ ms}$ per 100 data kandidat).
   - **Type Safety**: TypeScript meminimalkan kesalahan *runtime bug* saat memetakan parameter data koordinat (`latitude` & `longitude` bertipe `number`).

3. **Mengapa PostgreSQL + Prisma ORM?**
   - **Keandalan ACID**: Menjamin integritas transaksi pesanan darurat (misal mencegah dua mekanik mengambil satu order yang sama secara bersamaan).
   - **Dukungan PostGIS (Spatial Data)**: Memungkinkan validasi silang antara hasil perhitungan fungsi murni Haversine aplikasi dengan fungsi bawaan spasial database (`ST_DistanceSphere`).
   - **Prisma Studio & Migrations**: Menyediakan GUI visual inspeksi data dan migrasi skema tabel yang otomatis dan terstruktur.

4. **Mengapa Google Maps Platform?**
   - Tingkat akurasi geocoding alamat jalan dan kelengkapan data jalan raya di wilayah Indonesia jauh lebih tinggi dan presisi dibandingkan OpenStreetMap (OSM) atau alternatif lainnya.

5. **Mengapa Kombinasi Socket.io + FCM?**
   - **Socket.io**: Digunakan saat aplikasi aktif di layar (*foreground*) untuk menampilkan marker mekanik yang bergerak mendekati titik jemput pelanggan secara halus.
   - **FCM**: Menjadi penyelamat (*fallback*) saat mekanik tidak membuka aplikasi atau layar HP terkunci, dengan membangkitkan nada dering/notifikasi prioritas tinggi (*high-priority wake-up*).

---

### 2.3. Daftar Dependensi & Library Kunci

#### A. Paket Mobile (Flutter `pubspec.yaml`)
```yaml
dependencies:
  flutter:
    sdk: flutter
  # Peta & Lokasi
  google_maps_flutter: ^2.6.0     # Widget render peta Google
  geolocator: ^11.0.0              # Akses chip GPS & izin lokasi
  geocoding: ^3.0.0               # Konversi koordinat (lat, lng) ke teks nama jalan
  # Network & Realtime
  dio: ^5.4.0                     # HTTP Client dengan interceptor JWT token
  socket_io_client: ^2.0.3+1      # Client WebSocket tracking posisi live
  # Notifikasi
  firebase_core: ^2.27.0          # Inisialisasi Firebase
  firebase_messaging: ^14.7.19    # Push notification order masuk
  # State Management & Storage
  flutter_bloc: ^8.1.3            # Manajemen state BLoC
  shared_preferences: ^2.2.2      # Penyimpanan token JWT lokal
  # Navigasi & Utilitas
  url_launcher: ^6.2.5            # Membuka aplikasi navigasi Google Maps/Waze mekanik
  intl: ^0.19.0                   # Pemformat mata uang Rupiah & format jam
```

#### B. Paket Backend (Node.js `package.json`)
```json
{
  "dependencies": {
    "express": "^4.19.2",
    "@prisma/client": "^5.14.0",
    "socket.io": "^4.7.5",
    "jsonwebtoken": "^9.0.2",
    "bcryptjs": "^2.4.3",
    "cors": "^2.8.5",
    "dotenv": "^16.4.5",
    "zod": "^3.23.8",
    "firebase-admin": "^12.1.0"
  },
  "devDependencies": {
    "typescript": "^5.4.5",
    "ts-node": "^10.9.2",
    "prisma": "^5.14.0",
    "jest": "^29.7.0",
    "ts-jest": "^29.1.2",
    "supertest": "^6.3.4",
    "@types/express": "^4.17.21",
    "@types/node": "^20.12.7"
  }
}
```

---

### 2.4. Spesifikasi Kebutuhan Sistem (System Requirements)

- **Perangkat Keras & OS Client (Mobile)**:
  - Android versi minimum: Android 8.0 (Oreo, API Level 26) atau lebih baru.
  - iOS versi minimum (opsional): iOS 13.0 ke atas.
  - Perangkat wajib dilengkapi modul hardware GPS (*Location Services*) dan koneksi internet stabil (4G/5G/WiFi).
- **Lingkungan Server (Production)**:
  - Cloud VPS: Ubuntu 22.04 LTS (RAM 1 - 2 GB, 1 vCPU, 25 GB SSD Storage).
  - Node.js LTS v20.x, PostgreSQL 16.x.
- **Lingkungan Pengembangan (Developer Machine)**:
  - Windows 10/11 / macOS / Linux dengan RAM minimum 8 GB (disarankan 16 GB).
  - Flutter SDK 3.22+, Dart SDK 3.4+, Node.js 20+, VS Code / Android Studio, Google Chrome.

---

## 3. Sprint Roadmap & Development Milestones

```mermaid
flowchart TD
    S0[Sprint 0: Setup & Fondasi Basis Data] --> S1[Sprint 1: Auth & Engine Algoritma Haversine]
    S1 --> S2[Sprint 2: Order Lifecycle & Realtime Dispatch]
    S2 --> S3[Sprint 3: Frontend Customer Mobile App]
    S3 --> S4[Sprint 4: Frontend Mechanic Mobile App]
    S4 --> S5[Sprint 5: Pengujian Ilmiah MAPE, Blackbox & SUS]
```

---

## 4. Rincian Task per Sprint (Actionable Task List)

### SPRINT 0: Project Setup, Environment & Basis Data (Durasi: 1 - 2 Minggu)
**Tujuan**: Menyediakan infrastruktur lokal, koneksi database, skema tabel, dan repositori siap pakai.

- [ ] **TASK-001: Inisialisasi Repositori & Environment**
  - Buat repositori Git (`git init`) dengan `.gitignore` untuk Node.js, Flutter, dan file environment.
  - Setup environment variable template (`.env.example`): DB host, port, secret key JWT, Google Maps API Key.
  - *Definition of Done (DoD)*: Repositori terhubung ke GitHub/GitLab, environment dapat di-load tanpa error.

- [ ] **TASK-002: Perancangan Skema Database (DDL & Migrasi)**
  - Implementasi skema Prisma / migrasi tabel:
    - `users` (id, nama, email, no_hp, password, role: `CUSTOMER` | `MECHANIC` | `ADMIN`).
    - `mechanic_profiles` (id, user_id, nama_bengkel, latitude, longitude, status_aktif: `ONLINE` | `OFFLINE` | `BUSY`, rating_rata2).
    - `service_categories` (id, nama_layanan, deskripsi, estimasi_harga_dasar).
    - `orders` (id, customer_id, mechanic_id, service_id, status: `PENDING` | `ACCEPTED` | `ON_THE_WAY` | `WORKING` | `COMPLETED` | `CANCELLED`, pickup_lat, pickup_lng, pickup_address, calculated_distance_km, final_cost).
    - `reviews` (id, order_id, rating, komentar).
  - Buat script seeder data tiruan (*dummy seeds*): 10 bengkel/mitra dengan titik koordinat nyata di area uji (misal: radius kota Anda).
  - *DoD*: `npx prisma migrate dev` & `npx prisma db seed` sukses dieksekusi ke PostgreSQL / MySQL.

---

### SPRINT 1: Autentikasi & Core Engine Algoritma Haversine (Durasi: 2 Minggu)
**Tujuan**: Membangun algoritma pencarian mekanik terdekat berbasis koordinat GPS dan endpoint REST API.

- [ ] **TASK-101: Modul Autentikasi & JWT**
  - Endpoint `POST /api/v1/auth/register` (Customer & Mechanic).
  - Endpoint `POST /api/v1/auth/login` (Generate token JWT beserta data payload role).
  - Middleware otentikasi (`authGuard`) dan otorisasi role (`roleGuard`).
  - *DoD*: Token valid dapat memproteksi endpoint privat; unit test auth lulus.

- [ ] **TASK-102: Implementasi Service Matematis Haversine Formula**
  - Buat modul fungsi murni `calculateHaversineDistance(lat1, lon1, lat2, lon2)`:
    - Konversi derajat ke radian ($\frac{\pi}{180}$).
    - Nilai radius bumi $R = 6371\text{ km}$.
    - Perhitungan $\Delta \phi$, $\Delta \lambda$, nilai $a$, dan jarak $d$.
  - Buat **Unit Test Matematis (Jest)**:
    - Uji titik A dan Titik B yang jaraknya sudah diketahui secara geodesi (misal: Monas ke Bundaran HI $\approx 2.4\text{ km}$).
    - Validasi batas toleransi galat hitung $< 0.01\%$.
  - *DoD*: 100% test case matematis lolos pengujian.

- [ ] **TASK-103: Endpoint Pencarian Mekanik Terdekat (Nearby Search API)**
  - Endpoint `GET /api/v1/mechanics/nearby?lat={user_lat}&lng={user_lng}&radius={max_km}&service_id={id}`:
    1. Ambil semua mitra mekanik yang berstatus `ONLINE` dari database.
    2. Looping data mekanik dan hitung jarak terhadap `(user_lat, user_lng)` menggunakan service Haversine.
    3. Filter mekanik yang memiliki $d \le \text{radius}$ (default: $10\text{ km}$).
    4. Sorting list mekanik dari yang paling dekat ($d$ terkecil) hingga terjauh (*ascending*).
    5. Kembalikan response JSON berisi profil mekanik, jarak dalam km, dan estimasi waktu tempuh.
  - *DoD*: API mengembalikan list terurut dalam waktu response $< 500\text{ ms}$.

- [ ] **TASK-104: Endpoint Update Lokasi Mekanik (Live Position)**
  - Endpoint `PATCH /api/v1/mechanics/location`:
    - Memperbarui `latitude` dan `longitude` terkini dari mekanik ke database/redis.
  - Endpoint `PATCH /api/v1/mechanics/toggle-status`:
    - Mengubah status aktif `ONLINE` atau `OFFLINE`.
  - *DoD*: Perubahan status & koordinat mekanik tersimpan dengan timestamp update.

---

### SPRINT 2: Modul Pemesanan (Order Lifecycle) & Realtime Dispatch (Durasi: 2 Minggu)
**Tujuan**: Mengelola alur transaksi darurat dari pembuatan order, konfirmasi mekanik, hingga selesai.

- [ ] **TASK-201: State Machine & Endpoint Pembuatan Pesanan**
  - Endpoint `POST /api/v1/orders/request`:
    - Input: `service_id`, `pickup_lat`, `pickup_lng`, `pickup_address`, `vehicle_notes`, `mechanic_id_target` (opsional atau auto-assign terdekat).
    - Simpan order dengan status `PENDING`.
  - Endpoint `GET /api/v1/orders/{id}`:
    - Mengambil status terkini dan info lengkap transaksi.
  - *DoD*: Order record tersimpan lengkap beserta snapshot koordinat saat memesan.

- [ ] **TASK-202: Notifikasi & Konfirmasi Order (Mekanik)**
  - Endpoint `PATCH /api/v1/orders/{id}/accept`:
    - Mekanik menyetujui order. Status berubah menjadi `ACCEPTED`, dan status mekanik menjadi `BUSY`.
  - Endpoint `PATCH /api/v1/orders/{id}/reject`:
    - Mekanik menolak order $\rightarrow$ sistem mengalihkan pesanan ke kandidat mekanik terdekat berikutnya.
  - Integrasi Firebase Cloud Messaging (FCM) / WebSockets agar mekanik menerima notifikasi pop-up saat ada order baru.
  - *DoD*: Mekanik dapat merespons order dalam batas waktu (timeout countdown 45 detik).

- [ ] **TASK-203: Pelacakan Status & Penyelesaian Pekerjaan**
  - Endpoint `PATCH /api/v1/orders/{id}/status`:
    - Transisi status: `ON_THE_WAY` $\rightarrow$ `WORKING` $\rightarrow$ `COMPLETED`.
  - Endpoint input invoice & biaya suku cadang tambahan:
    - Input rincian sparepart yang diganti + total tagihan akhir.
  - Endpoint `POST /api/v1/orders/{id}/review`:
    - Pelanggan mengirim rating (1-5 bintang) dan feedback ulasan.
  - *DoD*: Siklus lengkap transaksi (Request $\rightarrow$ Selesai $\rightarrow$ Review) teruji melalui Postman Collection.

---

### SPRINT 3: Frontend Mobile App - Pelanggan / Customer (Durasi: 2 - 3 Minggu)
**Tujuan**: Membangun antarmuka mobile untuk pengendara yang membutuhkan bantuan darurat di jalan.

- [ ] **TASK-301: Setup Proyek Flutter & Desain Sistem Tema**
  - Inisialisasi Flutter project (`flutter create mobile_customer`).
  - Pasang dependensi utama: `google_maps_flutter`, `geolocator`, `dio`, `flutter_bloc`, `shared_preferences`.
  - Konfigurasi permission GPS di `AndroidManifest.xml` & `Info.plist`.
  - Buat tema antarmuka bersih & responsif (Dark/Light mode, font modern).
  - *DoD*: Aplikasi berhasil build di Android Emulator & device fisik.

- [ ] **TASK-302: Layar Peta Darurat & Auto-GPS Pinpoint**
  - Tampilkan Google Map dengan posisi pengguna saat ini (*current location*).
  - Sediakan fitur marker titik jemput yang dapat digeser (*Draggable Pin*) dan tombol *"Pusatkan ke Lokasi Saya"*.
  - Reverse geocoding: Menampilkan teks nama jalan otomatis berdasarkan koordinat GPS pin via package `geocoding`.
  - *DoD*: Pengguna dapat melihat posisinya di peta dan menyesuaikan titik jemput darurat.

- [ ] **TASK-303: Form Request Layanan & Katalog Masalah**
  - Tampilkan pilihan kategori masalah:
    - Ban Bocor / Kurang Angin
    - Aki Soak / Kelistrikan Mati
    - Mesin Mogok / Overheat
    - Ganti Oli & Busi Darurat
    - Jasa Derek / Towing
  - Input catatan tambahan (Merk & seri motor/mobil, plat nomor, deskripsi gejala).
  - *DoD*: Data form tervalidasi dan siap dikirim ke backend.

- [ ] **TASK-304: Tampilan Rekomendasi Mekanik Terdekat (Hasil Haversine)**
  - Tampilkan modal/bottom-sheet daftar mekanik terdekat hasil dari endpoint Haversine.
  - Informasi pada setiap kartu mekanik: Nama bengkel, jarak garis lurus ($x\text{ km}$), badge rating, dan estimasi waktu sampai.
  - Tombol aksi *"Panggil Mekanik Ini"*.
  - *DoD*: Pengguna melihat rekomendasi mekanik terurut dari jarak terdekat secara akurat.

- [ ] **TASK-305: Layar Tracking Posisi Mekanik & Struk Digital**
  - Layar pelacakan saat mekanik dalam perjalanan (`ON_THE_WAY`):
    - Marker posisi mekanik dan marker posisi pelanggan di peta via Socket.io.
    - Tombol cepat Hubungi Mekanik via WhatsApp / Telepon.
  - Layar invoice setelah status `COMPLETED`:
    - Rincian biaya jasa + suku cadang.
    - Dialog pemberian rating bintang & ulasan.
  - *DoD*: Alur pesanan dari sisi pengguna selesai secara mulus.

---

### SPRINT 4: Frontend Mobile App - Mitra Mekanik / Bengkel (Durasi: 2 Minggu)
**Tujuan**: Membangun antarmuka mobile untuk mekanik menerima panggilan servis darurat.

- [ ] **TASK-401: Setup Proyek & Toggle Status Ketersediaan**
  - Switch status besar di beranda: `ONLINE (Siap Terima Order)` vs `OFFLINE`.
  - Background location service: Mengirim koordinat GPS terkini mekanik setiap interval waktu ke backend saat status `ONLINE`.
  - *DoD*: Status online mekanik tercatat di server dan dapat ditemukan oleh pengguna terdekat.

- [ ] **TASK-402: Pop-up Notifikasi Order Masuk (Incoming Alert)**
  - Suara alarm/getar dan dialog fullscreen ketika ada order baru masuk via FCM / WebSocket:
    - Menampilkan: Jenis kerusakan, nama pelanggan, alamat, jarak tempuh, dan tombol *Terima* / *Tolak*.
    - Timer hitung mundur 45 detik (auto-reject jika tidak direspons).
  - *DoD*: Mekanik dapat menerima pesanan dengan satu ketukan tombol.

- [ ] **TASK-403: Navigasi Rute Menuju Lokasi Pelanggan**
  - Tombol *"Buka Google Maps Navigation"*:
    - Meluncurkan Google Maps / Waze langsung menuju koordinat `pickup_lat` dan `pickup_lng` pelanggan via `url_launcher` (`google.navigation:q=lat,lng`).
  - *DoD*: Mekanik dapat langsung berpindah ke aplikasi navigasi untuk menuju lokasi tanpa perlu mengetik alamat manual.

- [ ] **TASK-404: Input Diagnosis & Rincian Suku Cadang**
  - Tombol update progres: *"Saya Sudah Tiba di Lokasi"*, *"Mulai Pengerjaan"*.
  - Form rincian biaya: Input nama sparepart yang diganti dan harga sparepart.
  - Tombol final *"Pekerjaan Selesai & Kirim Tagihan"*.
  - *DoD*: Total tagihan terhitung otomatis dan terkirim ke customer.

---

### SPRINT 5: Pengujian Ilmiah, Evaluasi Haversine & Finalisasi (Durasi: 2 Minggu)
**Tujuan**: Menghasilkan data kuantitatif & kualitatif untuk isi Bab IV Laporan Skripsi/Tugas Akhir.

- [ ] **TASK-501: Pengujian Black-Box (Uji Fungsionalitas)**
  - Buat tabel matriks pengujian minimal 25 skenario uji:
    - Skenario pendaftaran & login dengan data valid/invalid.
    - Skenario pencarian mekanik ketika di luar radius maksimal ($> 10\text{ km}$).
    - Skenario pembatalan order oleh pelanggan saat mekanik belum bergerak.
    - Skenario penolakan order oleh mekanik dan re-dispatch ke mekanik kedua.
  - *DoD*: Lembar hasil uji Black-Box 100% berstatus *Valid / Passed*.

- [ ] **TASK-502: Pengujian Akurasi Algoritma Haversine (MAPE Evaluation)**
  - Siapkan **20 - 30 pasang titik koordinat uji nyata** di area penelitian (misal: titik A ke titik B).
  - Catat:
    1. Jarak hitung matematis **Haversine Formula** (km).
    2. Jarak rute fisik jalan raya menggunakan **Google Maps Distance Matrix API** atau Odometer kendaraan (km).
  - Hitung deviasi dan *Mean Absolute Percentage Error* (MAPE):
    $$\text{Error} = \left| \frac{\text{Jarak Rute Riil} - \text{Jarak Haversine}}{\text{Jarak Rute Riil}} \right| \times 100\%$$
    $$\text{MAPE} = \frac{1}{N} \sum_{i=1}^{N} \text{Error}_i$$
  - Buat grafik perbandingan untuk dilampirkan pada naskah Bab IV.
  - *DoD*: Tabel dan grafik komparasi akurasi selesai diolah.

- [ ] **TASK-503: Pengujian Usability (System Usability Scale - SUS)**
  - Buat kuesioner 10 pertanyaan standar SUS (skala Likert 1-5).
  - Ujicobakan aplikasi langsung kepada 15 - 30 responden (pengendara motor/mobil dan pemilik bengkel).
  - Olah skor rata-rata SUS menggunakan formula standar SUS (skor akhir skala 0 - 100).
  - Target kelayakan: Skor $> 70$ (kategori *Acceptable / Good*).
  - *DoD*: Laporan skor SUS dan interpretasi hasil usability siap untuk Bab IV.

- [ ] **TASK-504: Build APK Release & Deployment Server**
  - Build file APK Release bertanda tangan (*Keystore signed*): `app-release.apk`.
  - Deploy backend API ke cloud server (Railway / DigitalOcean / VPS) dengan HTTPS/SSL.
  - Dokumentasikan rekaman video alur demonstrasi aplikasi (*Demo Video*).
  - *DoD*: File APK dapat diinstal di smartphone penguji dan terhubung ke server cloud aktif.

---

## 5. Referensi Implementasi: Algoritma Haversine

Sebagai panduan implementasi teknis di backend (Node.js / TypeScript):

```typescript
/**
 * Menghitung jarak garis lurus lingkaran besar (Great-Circle Distance)
 * antara dua koordinat bola bumi menggunakan Haversine Formula.
 * @param lat1 Latitude titik asal (derajat)
 * @param lon1 Longitude titik asal (derajat)
 * @param lat2 Latitude titik tujuan (derajat)
 * @param lon2 Longitude titik tujuan (derajat)
 * @returns Jarak dalam satuan Kilometer (km)
 */
export function calculateHaversineDistance(
  lat1: number,
  lon1: number,
  lat2: number,
  lon2: number
): number {
  const EARTH_RADIUS_KM = 6371; // Radius rata-rata bumi

  // Konversi derajat ke radian
  const toRadian = (degree: number) => (degree * Math.PI) / 180;

  const dLat = toRadian(lat2 - lat1);
  const dLon = toRadian(lon2 - lon1);

  const radLat1 = toRadian(lat1);
  const radLat2 = toRadian(lat2);

  // Formulasi Haversine
  const a =
    Math.sin(dLat / 2) * Math.sin(dLat / 2) +
    Math.cos(radLat1) * Math.cos(radLat2) * Math.sin(dLon / 2) * Math.sin(dLon / 2);

  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));

  const distance = EARTH_RADIUS_KM * c;
  
  // Dibulatkan ke 2 desimal
  return Math.round(distance * 100) / 100;
}
```

---

## 6. Rencana Aksi Segera (Kickoff Day 1 - Day 3)

| Hari | Fokus Utama | Tindakan Nyata |
| :---: | :--- | :--- |
| **Hari 1** | Setup Repositori & Environment | Inisialisasi git, buat struktur folder `backend/` dan `mobile_customer/`, buat file konfigurasi `.env`. |
| **Hari 2** | Skema Database & Migrasi Prisma | Inisialisasi project backend Node.js/TypeScript, setup schema Prisma (`users`, `mechanic_profiles`, `service_categories`, `orders`), jalankan migrasi & isi seeder 5 bengkel terdekat. |
| **Hari 3** | Algoritma Haversine & Endpoint Pertama | Tulis fungsi `calculateHaversineDistance` beserta unit test Jest, dan buat endpoint `GET /api/v1/mechanics/nearby` yang siap dites via Postman / Browser. |
