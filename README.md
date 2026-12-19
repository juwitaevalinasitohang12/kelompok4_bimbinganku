# BimbinganKu

Aplikasi Flutter untuk membantu mahasiswa mengajukan dan memantau bimbingan
tugas akhir, serta membantu dosen mengelola jadwal dan pengajuan.

## Antarmuka

Antarmuka disusun dari frame dan screenshot prototype yang tersedia, dengan
gaya sederhana dan ringan. Verifikasi pixel-perfect seluruh frame memerlukan
tautan atau berkas Figma lengkap.

- **Mahasiswa:** beranda menampilkan jadwal bimbingan berikutnya dan pengajuan
  terbaru. Navigasi bawah menyediakan Beranda, Bimbingan, dan Profil.
- **Jadwal mahasiswa:** kalender mingguan, jadwal tanggal terpilih, pengajuan
  yang menunggu respons, dan riwayat sesi.
- **Dosen:** beranda merangkum pengajuan masuk dan jadwal minggu ini. Navigasi
  menyediakan Beranda, Jadwal, Ketersediaan, dan Profil.
- **Pengajuan:** pilih dosen, tanggal dan slot waktu, isi topik/catatan, lalu
  periksa ringkasan sebelum mengirim.
- **Detail bimbingan:** status dan riwayat perubahan, percakapan real-time
  mahasiswa-dosen, serta berbagi lampiran PDF.
- **Progres skripsi:** mahasiswa dapat memperbarui status Bab 1–3 dan target
  selesai; persentase dihitung dari bab yang benar-benar berstatus selesai.
- Saat data dimuat, layar menampilkan skeleton. Data kosong dan kegagalan
  jaringan memiliki tampilan tersendiri; keduanya tidak diisi data contoh.
- Gaya visual menggunakan warna biru-toska, font Lato, kartu bersudut lembut,
  dan navigasi bawah yang konsisten di semua layar.

## Alur penggunaan

1. Daftarkan akun dosen dan akun mahasiswa menggunakan email serta kata sandi
   masing-masing.
2. Dosen mengatur ketersediaan hari dan jam bimbingan.
3. Mahasiswa memilih dosen, slot yang tersedia, dan topik bimbingan.
4. Dosen menerima atau menolak pengajuan; mahasiswa memantau statusnya di tab
   **Bimbingan**.

Pemilihan dosen memerlukan profil dosen yang sudah tersimpan. Jika belum ada,
daftar dosen dan slot waktu memang kosong sampai akun dosen dibuat dan jadwalnya
diatur.

## Teknologi

- Flutter dan Dart
- Firebase Authentication (email dan kata sandi)
- Cloud Firestore
- Firebase Storage (lampiran PDF maksimal 10 MB)

## Menjalankan aplikasi

Pastikan Flutter dan Android toolchain tersedia, lalu jalankan dari root
repository:

```powershell
flutter pub get
flutter run
```

Konfigurasi Firebase Android dan opsi FlutterFire tersedia di
`android/app/google-services.json` dan `lib/firebase_options.dart`. Pastikan
keduanya menunjuk ke proyek Firebase yang sama. Aktifkan provider
**Authentication → Email/Password**, aktifkan Firebase Storage, dan
publikasikan aturan Firestore serta Storage ke proyek tersebut. Pastikan project
ID yang dipilih adalah proyek aplikasi.

Aturan Firestore dapat dipublikasikan dengan Firebase CLI setelah memilih
proyek yang benar:

```powershell
firebase use <project-id>
firebase deploy --only firestore:rules,storage
```

Jangan menaruh service-account key atau kata sandi pengguna di repository.

Data utama Firestore:

- `users` — profil mahasiswa dan dosen
- `nomor_induk` — pemetaan NIM/NIP ke email untuk proses login
- `ketersediaan` — jam rutin yang dibuka oleh dosen
- `bimbingan` — pengajuan dan status bimbingan
- `bimbingan/{id}/pesan` — pesan dan metadata lampiran PDF
- `progres_skripsi` — status bab dan target selesai milik mahasiswa
- `slot_terisi` — penguncian slot agar jadwal tidak bentrok

## Build APK debug

```powershell
flutter build apk --debug
```

APK dibuat di `build/app/outputs/flutter-apk/app-debug.apk`.

## Struktur kode

- `lib/screens/` — layar autentikasi, beranda, jadwal, dan alur bimbingan
- `lib/widgets/` — kartu, status, pemilih jam, dan komponen bersama
- `lib/services/` — autentikasi dan akses Firestore
- `lib/models/` — model pengguna, bimbingan, dan ketersediaan
- `lib/theme/` — warna dan tema aplikasi
- `.github/prompts/ui-ux-pro-max.prompt.md` — panduan UI/UX Pro Max untuk
  GitHub Copilot pada workspace ini
