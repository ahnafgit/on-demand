# WORK PLAN: Rancang Bangun Aplikasi On-Demand Jasa Bengkel Berjalan Menggunakan Algoritma Haversine Formula Berbasis Mobile

---

## 1. Profil & Ringkasan Proyek

- **Judul Proyek**: Rancang Bangun Aplikasi *On-Demand* Jasa Bengkel Berjalan Menggunakan Algoritma Haversine Formula Berbasis Mobile
- **Konteks**: Tugas Akhir / Skripsi (Semester 7 - 8) & Pengembangan Produk Digital
- **Objektif Utama**: Membangun ekosistem aplikasi mobile yang dapat menghubungkan pengguna kendaraan bermotor yang mengalami kendala darurat (mogok, ban bocor, kelistrikan/aki drop) dengan teknisi/mekanik bengkel terdekat secara cepat, transparan, dan akurat menggunakan perhitungan jarak **Haversine Formula**.
- **Estimasi Durasi**: 20 Minggu (~5 Bulan)
- **Metodologi Pengembangan**: SDLC Kombinasi *Agile Scrum* untuk iterasi fitur dan *Waterfall* untuk sistematika penyusunan laporan akademik.

---

## 2. Analisis Aktor & Kebutuhan Fungsional

### A. Pengguna / Pengendara (Customer Mobile App)
1. **Autentikasi & Profil**: Registrasi, login, kelola data kendaraan (motor/mobil, merk, plat nomor).
2. **Pendeteksian Lokasi & Pinpoint**: Akses GPS otomatis dan penyesuaian titik jemput manual pada peta.
3. **Pemesanan Darurat (Request Service)**: Pemilihan jenis kendala (Ban, Aki, Mesin, Ganti Oli Darurat, Derek/Towing), input deskripsi dan foto kerusakan.
4. **Pencarian Mekanik Terdekat**: Sistem menghitung jarak menggunakan Haversine Formula dalam radius tertentu ($r \le 10\text{ km}$) dan menampilkan daftar rekomendasi mekanik terurut.
5. **Live Tracking & Estimasi**: Pelacakan posisi mekanik secara *real-time* setelah order diterima.
6. **Pembayaran & Riwayat**: Estimasi biaya jasa + suku cadang, invoice digital, riwayat perbaikan.
7. **Rating & Ulasan**: Memberikan review dan rating performa teknisi.

### B. Mitra Mekanik / Bengkel (Mechanic Mobile App)
1. **Manajemen Ketersediaan**: Toggle status *Online / Offline / Sedang Menangani*.
2. **Penerimaan Order**: Notifikasi order masuk dengan timer konfirmasi, detail kendala, dan lokasi pemesan.
3. **Navigasi Rute**: Integrasi Google Maps / Mapbox turn-by-turn navigation menuju lokasi pelanggan.
4. **Diagnosis & Input Biaya**: Update status perbaikan (*Tiba di Lokasi*, *Pemeriksaan*, *Pengerjaan Selesai*) serta rincian biaya sparepart pengganti.
5. **Ringkasan Pendapatan**: Rekapitulasi pekerjaan dan penghasilan harian/bulanan.

### C. Administrator (Web Dashboard Admin)
1. **Verifikasi Mitra**: Validasi data bengkel/mekanik (KTP, sertifikasi/keahlian, lokasi pangkalan).
2. **Master Data**: Kelola katalog layanan, tarif dasar jasa per km/kategori, dan sparepart standar.
3. **Monitoring Transaksi**: Pemantauan pesanan aktif dan resolusi kendala.
4. **Laporan & Analitik**: Statistik pesanan, sebaran wilayah darurat, dan penilaian layanan.

---

## 3. Formulasi & Logika Algoritma Haversine

### 3.1. Teori Matematis
Haversine Formula digunakan untuk menghitung jarak lingkaran besar (*great-circle distance*) antara dua titik koordinat pada permukaan bola (bumi) berdasarkan garis lintang (*latitude*) dan garis bujur (*longitude*):

$$\Delta \phi = \phi_2 - \phi_1 \quad (\text{selisih latitude dalam radian})$$
$$\Delta \lambda = \lambda_2 - \lambda_1 \quad (\text{selisih longitude dalam radian})$$

$$a = \sin^2\left(\frac{\Delta \phi}{2}\right) + \cos(\phi_1) \cdot \cos(\phi_2) \cdot \sin^2\left(\frac{\Delta \lambda}{2}\right)$$
$$c = 2 \cdot \arctan2\left(\sqrt{a}, \sqrt{1 - a}\right) = 2 \cdot \arcsin\left(\sqrt{a}\right)$$
$$d = R \cdot c$$

*Keterangan:*
- $R$ = Radius rata-rata bumi ($6.371\text{ km}$).
- $\phi_1, \lambda_1$ = Koordinat lokasi pelanggan.
- $\phi_2, \lambda_2$ = Koordinat posisi bengkel / mekanik.
- $d$ = Jarak garis lurus dalam kilometer.

### 3.2. Alur Eksekusi (Flowchart & Pseudocode)
```text
INPUT: user_lat, user_lng, service_type, max_radius (misal 10 km)
1. Ambil daftar mekanik aktif (status = 'AVAILABLE') dari database
2. Untuk setiap mekanik:
     hitung d = Haversine(user_lat, user_lng, mechanic.lat, mechanic.lng)
     JIKA d <= max_radius MAKA:
        simpan mekanik dan nilai d ke list_kandidat
3. Urutkan list_kandidat secara ASCENDING berdasarkan d
4. RETURN list_kandidat (Mekanik terdekat berada di posisi teratas)
```

---

## 4. Rekomendasi Arsitektur & Tech Stack

```mermaid
graph TD
    subgraph Client Layer
        A[Mobile App Pelanggan - Flutter]
        B[Mobile App Mekanik - Flutter]
        C[Admin Web - React / Tailwind]
    end

    subgraph Gateway & Realtime
        D[REST API Gateway - HTTPS]
        E[WebSocket / Firebase Service]
    end

    subgraph Backend Logic
        F[Node.js NestJS / Express ATAU Laravel]
        G[Haversine Calculation Engine]
        H[Dispatch & Notification Worker]
    end

    subgraph Data & Cloud
        I[(PostgreSQL + PostGIS)]
        J[Firebase Cloud Messaging - FCM]
        K[Google Maps SDK / Mapbox]
    end

    A --> D
    B --> D
    C --> D
    A <--> E
    B <--> E

    D --> F
    F --> G
    F --> H
    F --> I
    H --> J
    A -. Map Display .-> K
    B -. Turn-by-Turn Nav .-> K
```

- **Frontend Mobile**: Flutter (Dart) — performa tinggi, satu basis kode untuk Android & iOS, dukungan background GPS & Google Maps optimal.
- **Backend**: Node.js (NestJS / Express) atau Laravel 11 — efisien untuk I/O operasi spasial dan RESTful API.
- **Basis Data**: PostgreSQL dengan ekstensi PostGIS (atau MySQL 8) — penyimpanan data spasial titik koordinat mekanik & riwayat pesanan.
- **Real-Time Communication**: Firebase Realtime Database / Socket.io — live tracking pergerakan teknisi di peta.
- **Notifikasi**: Firebase Cloud Messaging (FCM) — pemberitahuan pemesanan langsung saat aplikasi tertutup.

---

## 5. Work Breakdown Structure (WBS) & Timeline (20 Minggu)

```mermaid
gantt
    title Timeline Pelaksanaan Proyek (20 Minggu)
    dateFormat  YYYY-MM-DD
    axisFormat  %b W%W

    section Fase 1: Inisiasi & Teori
    Studi Literatur & Rumusan Masalah     :2026-10-15, 14d
    Analisis Kebutuhan Sistem & SRS       :2026-10-22, 14d

    section Fase 2: Perancangan
    UML (Use Case, Activity, Sequence)   :2026-11-05, 12d
    Desain Basis Data (ERD & 3NF)        :2026-11-12, 10d
    Formulasi Logika Haversine           :2026-11-15, 7d
    UI/UX Design & Prototyping (Figma)   :2026-11-18, 16d

    section Fase 3: Backend & Database
    Setup Environment & DB Migration     :2026-12-01, 10d
    API Autentikasi & CRUD Master        :2026-12-08, 12d
    Implementasi Endpoint Haversine      :2026-12-15, 14d
    Order Dispatch & WebSocket Tracking  :2026-12-22, 14d

    section Fase 4: Frontend Mobile
    Setup Proyek Mobile & Slicing UI     :2026-12-18, 16d
    Integrasi GPS & Google Maps SDK      :2027-01-02, 14d
    Alur Order Sisi Pelanggan            :2027-01-12, 16d
    Alur Order Sisi Mekanik              :2027-01-20, 16d
    Integrasi End-to-End & FCM           :2027-01-30, 12d

    section Fase 5: Pengujian
    Black Box Testing                    :2027-02-08, 10d
    Uji Akurasi Algoritma Haversine      :2027-02-14, 10d
    UAT & Evaluasi SUS (Usability)       :2027-02-20, 10d

    section Fase 6: Finalisasi & Sidang
    Deployment Server & Build APK        :2027-02-26, 8d
    Penyusunan Naskah Skripsi Bab 1-5    :2027-02-15, 25d
    Simulasi Demo & Persiapan Sidang     :2027-03-05, 10d
```

---

## 6. Rincian Aktivitas per Minggu

### Fase 1: Inisiasi & Analisis Masalah (Minggu 1 - 3)
- **Minggu 1**:
  - Penelusuran jurnal referensi mengenai *Location-Based Service (LBS)* dan implementasi *Haversine Formula*.
  - Penyusunan latar belakang, batasan masalah, dan tujuan penelitian tugas akhir.
- **Minggu 2**:
  - Wawancara pendahuluan dengan pengendara dan bengkel motor/mobil untuk mengidentifikasi kendala darurat (*pain points*).
  - Analisis komparasi aplikasi sejenis di industri.
- **Minggu 3**:
  - Penyusunan dokumen **SRS (*Software Requirements Specification*)**.
  - Spesifikasi kebutuhan fungsional dan non-fungsional (akurasi GPS, response time < 2 detik).
  - **Deliverable**: Draft Bab 1 & Dokumen SRS.

### Fase 2: Perancangan Arsitektur, Algoritma & Desain UI/UX (Minggu 4 - 7)
- **Minggu 4**:
  - Pemodelan sistem: Use Case Diagram, Activity Diagram, dan Sequence Diagram (Alur order darurat).
- **Minggu 5**:
  - Perancangan basis data: Entity Relationship Diagram (ERD), skema konseptual, kamus data, dan normalisasi 3NF.
- **Minggu 6**:
  - Penurunan matematis rumus Haversine ke dalam spesifikasi algoritma backend (radius filter, sorting jarak terkecil).
  - Penentuan skenario komparasi pengujian jarak.
- **Minggu 7**:
  - Desain antarmuka (UI/UX) di Figma: Wireframe, High-Fidelity Mockup, dan Interactive Prototype (User App & Mechanic App).
  - **Deliverable**: Draft Bab 2 & Bab 3, Link Prototype Figma, Dokumen SDD.

### Fase 3: Pengembangan Backend & Database (Minggu 8 - 11)
- **Minggu 8**:
  - Setup repository, containerization (Docker opsional), migrasi tabel PostgreSQL.
  - Implementasi Autentikasi (JWT / OAuth2 / SMS OTP).
- **Minggu 9**:
  - Modul CRUD: Manajemen profil user, profil bengkel, jenis servis, dan inventaris sparepart.
- **Minggu 10**:
  - Implementasi algoritma Haversine pada endpoint pencarian: `POST /api/v1/services/nearby-mechanics`.
  - Optimasi query spasial dan indexing koordinat.
- **Minggu 11**:
  - Modul state machine order (*REQUESTED* $\rightarrow$ *ACCEPTED* $\rightarrow$ *OTW* $\rightarrow$ *IN_PROGRESS* $\rightarrow$ *DONE*).
  - Integrasi Socket.io / Firebase Presence untuk status online mekanik.
  - Dokumentasi API menggunakan Swagger / Postman Collection.
  - **Deliverable**: Backend API siap uji & Dokumentasi API.

### Fase 4: Pengembangan Aplikasi Mobile (Minggu 10 - 15)
- **Minggu 10 - 11**:
  - Inisialisasi arsitektur Flutter (Clean Architecture / BLoC / Riverpod).
  - Slicing antarmuka halaman login, register, dan dashboard.
- **Minggu 12**:
  - Integrasi geolokasi perangkat (*geolocator* package) dan Google Maps SDK.
  - Fitur reverse-geocoding alamat titik darurat.
- **Minggu 13**:
  - Modul Customer: Request bantuan darurat, melihat daftar mekanik terdekat terurut, dan detail estimasi harga.
- **Minggu 14**:
  - Modul Mechanic: Pop-up order masuk (dengan batas waktu terima 30-45 detik), navigasi ke lokasi customer.
  - Fitur update progres pekerjaan dan penambahan rincian suku cadang.
- **Minggu 15**:
  - Integrasi Firebase Cloud Messaging (FCM) untuk notifikasi background.
  - Fitur rating, ulasan, dan ringkasan pembayaran.
  - **Deliverable**: Source code mobile app & file APK Build Development.

### Fase 5: Pengujian, Validasi Algoritma & Usability (Minggu 16 - 18)
- **Minggu 16**:
  - **Black Box Testing**: Pengujian seluruh test case fungsional (login, booking, pembatalan, pembayaran).
- **Minggu 17**:
  - **Pengujian Akurasi Haversine Formula**:
    - Mengambil 20 - 30 titik sampel pengujian (koordinat pelanggan vs koordinat mekanik).
    - Membandingkan jarak Haversine (garis lurus) dengan jarak tempuh riil rute jalan (*Google Maps Distance Matrix* / Odometer).
    - Menghitung persentase deviasi rata-rata (*Mean Absolute Percentage Error - MAPE*).
- **Minggu 18**:
  - **Usability Testing (SUS)**:
    - Penyebaran kuesioner System Usability Scale (SUS) kepada 15-30 responden (pengendara & mekanik bengkel).
    - Rekapitulasi nilai skor kelayakan SUS (target skor > 70 / Grade B+).
  - **Deliverable**: Matriks Pengujian Blackbox, Lembar Hasil Uji Komparasi Haversine, Laporan Skor SUS.

### Fase 6: Deployment, Finalisasi Naskah Skripsi & Demo (Minggu 19 - 20)
- **Minggu 19**:
  - Deployment Backend ke VPS / Cloud Server (Railway / DigitalOcean / VPS Ubuntu) dengan HTTPS/SSL.
  - Build APK Release Android (signing keystore) dan publikasi internal/testing.
- **Minggu 20**:
  - Penyusunan lengkap Bab 4 (Hasil & Pembahasan) dan Bab 5 (Kesimpulan & Saran).
  - Penyusunan berkas kelengkapan sidang, slide presentasi, dan video demonstrasi interaktif.
  - **Deliverable**: Naskah Skripsi Lengkap (Bab 1 - 5), APK Release, Slide Presentasi Sidang.

---

## 7. Pemetaan Terhadap Struktur Laporan Skripsi (Bab 1 - 5)

| Bab Laporan | Kaitan Aktivitas pada Work Plan | Output Dokumen Akademik |
| :--- | :--- | :--- |
| **BAB I: PENDAHULUAN** | Fase 1 (Minggu 1 - 3) | Latar belakang masalah mogok kendaraan, rumusan masalah, batasan masalah, tujuan penelitian, dan manfaat aplikasi. |
| **BAB II: TINJAUAN PUSTAKA** | Fase 1 & 2 (Minggu 1 - 5) | Teori *On-Demand Services*, *Location-Based Services (LBS)*, penjabaran matematis *Haversine Formula*, mobile computing, dan kajian penelitian terdahulu. |
| **BAB III: METODOLOGI & PERANCANGAN** | Fase 2 (Minggu 4 - 7) | Metodologi SDLC, use case, activity diagram, sequence diagram, ERD 3NF, arsitektur sistem, dan perancangan antarmuka (wireframe/UI). |
| **BAB IV: IMPLEMENTASI & PENGUJIAN** | Fase 3, 4, & 5 (Minggu 8 - 18) | Hasil implementasi antarmuka & backend, cuplikan source code Haversine, hasil Black Box testing, tabel komparasi akurasi Haversine vs rute riil (MAPE), dan grafik skor SUS. |
| **BAB V: KESIMPULAN & SARAN** | Fase 6 (Minggu 19 - 20) | Kesimpulan ketercapaian tujuan, kelebihan/kelemahan algoritma Haversine pada kasus rute jalan raya, serta saran pengembangan fitur di masa depan. |

---

## 8. Rencana Pengujian Ilmiah Khusus Algoritma Haversine

Sebagai poin krusial dalam tugas akhir, pengujian algoritma tidak hanya menguji "apakah kode berjalan", melainkan mengukur **akurasi & efisiensi komputasi**:

1. **Uji Validitas Perhitungan**:
   - Membandingkan hasil hitung fungsi Haversine di aplikasi dengan perhitungan manual menggunakan kalkulator geodesi standar.
2. **Uji Deviasi Jarak (Haversine vs Rute Riil Google Maps)**:
   - Karena Haversine menghitung jarak garis lurus (*as the crow flies*), akan terjadi deviasi terhadap jarak jalan raya yang berliku.
   - Rumus deviasi persentase:
     $$\text{Deviasi (\%)} = \left| \frac{\text{Jarak Rute Riil} - \text{Jarak Haversine}}{\text{Jarak Rute Riil}} \right| \times 100\%$$
   - Hal ini dibahas secara ilmiah di Bab IV sebagai justifikasi penggunaan Haversine untuk *initial filtering* cepat sebelum menggunakan Directions API untuk rute fisik.
3. **Uji Waktu Respons Komputasi**:
   - Mengukur durasi eksekusi query pencarian mekanik terdekat terhadap variasi jumlah data mitra (misal: 10, 50, 100, 500 titik mekanik).

---

## 9. Manajemen Risiko & Rencana Mitigasi

| No | Risiko Teknis / Akademik | Tingkat Dampak | Rencana Mitigasi |
| :-: | :--- | :-: | :--- |
| 1 | **Biaya Kuota Google Maps API** | Sedang | Gunakan Google Maps Platform gratis credit ($200/bulan), batasi pemanggilan Directions API hanya setelah order dikonfirmasi, dan gunakan caching titik koordinat. |
| 2 | **GPS Pelanggan Tidak Akurat di Ruang Tertutup** | Sedang | Sediakan fitur *draggable map pin* agar pelanggan dapat menggeser pin lokasi secara manual ke posisi jalan raya yang presisi. |
| 3 | **Aplikasi Mekanik Ditutup di Background (Doze Mode)** | Tinggi | Terapkan *Foreground Service* dengan sticky notification dan heartbeat ping via WebSocket / FCM high-priority message. |
| 4 | **Keterlambatan Progres Slicing Mobile** | Sedang | Gunakan UI Component Library (seperti Flutter Material 3 / Shadcn UI ports) agar tidak membuat komponen dari nol. |

---

## 10. Checklist Milestone Kunci (Key Milestones)

- [ ] **Milestone 1 (Minggu 3)**: Dokumen Proposal & SRS disetujui dosen pembimbing.
- [ ] **Milestone 2 (Minggu 7)**: Desain UI/UX Figma dan ERD database final.
- [ ] **Milestone 3 (Minggu 11)**: REST API & Endpoint Algoritma Haversine teruji via Postman.
- [ ] **Milestone 4 (Minggu 15)**: Aplikasi Mobile Customer & Mekanik terintegrasi end-to-end.
- [ ] **Milestone 5 (Minggu 18)**: Data pengujian Black Box, komparasi Haversine, dan kuesioner SUS terkumpul lengkap.
- [ ] **Milestone 6 (Minggu 20)**: Naskah skripsi Bab 1-5 siap uji sidang & APK Release siap didemonstrasikan.
