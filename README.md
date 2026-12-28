# BimbinganKu

Aplikasi Android untuk menghubungkan mahasiswa dan dosen dalam bimbingan tugas akhir. Mahasiswa dapat mengajukan jadwal dan memantau progres skripsi; dosen dapat mengatur ketersediaan serta merespons pengajuan.

## Fitur

- Pendaftaran menggunakan email dan kata sandi; login memakai email kampus.
- Pencarian dosen berdasarkan nama kampus yang diisi pada profil.
- Pengaturan ketersediaan dosen dan pengajuan jadwal bimbingan.
- Status bimbingan dan percakapan teks melalui Cloud Firestore.
- Lampiran PDF tidak tersedia pada konfigurasi gratis. Cloud Storage memerlukan paket Blaze berbayar.
- Progres Bab 1–3 dan target selesai skripsi.

Mahasiswa dan dosen harus memakai email masing-masing. Mereka dapat terhubung jika nama kampus di profil sama. Firebase Authentication mensyaratkan email unik untuk setiap akun. NIM/NIP tetap disimpan untuk profil dan pemeriksaan keunikan saat pendaftaran, tetapi tidak dipakai untuk mencari email saat login.

## Kontribusi Saya

- Mengembangkan alur aplikasi Flutter untuk mahasiswa dan dosen, termasuk pendaftaran, login, beranda, profil, dan navigasi.
- Membuat fitur ketersediaan dosen, pengajuan serta perubahan jadwal bimbingan, status pengajuan, dan penguncian slot agar jadwal tidak bentrok.
- Mengintegrasikan Firebase Authentication dan Cloud Firestore untuk profil, bimbingan, percakapan, serta progres skripsi.
- Menulis aturan keamanan Firestore untuk membatasi akses profil, bimbingan, pesan, progres, direktori dosen, dan slot jadwal berdasarkan peran serta peserta.
- Menyiapkan konfigurasi Android dan dokumentasi instalasi, penggunaan, serta pengaturan Firebase.

**Teknologi:** Flutter, Dart, Firebase Authentication, Cloud Firestore.

## Persyaratan

- Flutter SDK dan Dart yang memenuhi batas SDK di `pubspec.yaml`.
- Android Studio dengan Android SDK dan emulator, atau ponsel Android dengan USB debugging aktif.
- Java 17 untuk Android Gradle Plugin yang dipakai proyek.
- Koneksi internet untuk mengunduh paket dan mengakses Firebase.
- Node.js hanya diperlukan jika Anda ingin memasang Firebase CLI dan deploy aturan Firebase.

Periksa instalasi Flutter dan Android toolchain:

```sh
flutter doctor -v
```

Selesaikan masalah Android toolchain yang dilaporkan oleh perintah tersebut sebelum menjalankan aplikasi.

## Menjalankan di Android

```sh
git clone https://github.com/juwitaevalinasitohang12/kelompok4_bimbinganku.git
cd kelompok4_bimbinganku
flutter pub get
flutter devices
flutter run
```

Pastikan hanya ada satu emulator atau ponsel Android aktif, atau pilih perangkat dari daftar `flutter devices` dengan `flutter run -d ID_PERANGKAT`. Jalankan dari root proyek, yaitu folder yang berisi `pubspec.yaml`.

Konfigurasi Firebase Android untuk proyek ini sudah disertakan di `android/app/google-services.json` dan `lib/firebase_options.dart`. Keduanya menunjuk ke proyek Firebase `bimbinganku-5d13e`. Dengan konfigurasi bawaan, aplikasi mencoba memakai backend tersebut; akses tetap bergantung pada layanan Firebase aktif dan aturan keamanannya. Jangan memasukkan data nyata ke backend bersama tanpa izin pengelolanya.

Saat ini hanya Android yang dikonfigurasi. `flutter run` pada web, iOS, macOS, Windows, atau Linux akan gagal karena opsi Firebase untuk platform tersebut belum tersedia.

## Menggunakan proyek Firebase sendiri

Gunakan bagian ini jika Anda pemilik proyek atau memiliki izin untuk menyiapkan backend sendiri.

1. Buat proyek di Firebase Console dan daftarkan aplikasi Android dengan package name `com.example.kelompok4_bimbinganku` (lihat `android/app/build.gradle.kts`).
2. Ganti `android/app/google-services.json` dengan file dari aplikasi Android pada proyek Firebase Anda.
3. Instal FlutterFire CLI dan buat ulang opsi Firebase untuk Android:

   ```sh
   dart pub global activate flutterfire_cli
   flutterfire configure --project PROJECT_ID --platforms android
   ```

   Perintah ini memperbarui `lib/firebase_options.dart`. Jika `flutterfire` tidak dikenali, tambahkan direktori executable Pub Cache ke `PATH`, lalu buka terminal baru.

4. Di Firebase Console, aktifkan **Authentication → Sign-in method → Email/Password** dan buat database **Cloud Firestore**.
5. Jika ingin menerapkan aturan Firestore dari repo, instal dan login ke Firebase CLI, lalu deploy ke project ID milik Anda:

   ```sh
   npm install -g firebase-tools
   firebase login
   firebase deploy --project PROJECT_ID --only firestore:rules
   ```

Pastikan `PROJECT_ID` benar sebelum deploy. Perintah tersebut menerbitkan `firestore.rules` ke proyek yang dipilih. Aturan baru menutup pencarian NIM/NIP sebelum login; pengguna masuk dengan email kampus. Slot jadwal baru tidak lagi menyimpan UID mahasiswa. Jika proyek sudah berisi dokumen `slot_terisi` versi lama yang menyertakan `mahasiswaId`, migrasikan dokumen tersebut terlebih dahulu; aturan baru menolak pembacaan dokumen lama sampai UID itu dihapus. Setelah deploy, dosen yang sudah punya akun perlu login sekali agar profil ringkasnya dibuat di `direktori_dosen`. Jangan deploy ke proyek produksi atau proyek orang lain tanpa izin.

Cloud Storage untuk lampiran PDF tidak disertakan pada konfigurasi gratis karena membutuhkan paket Blaze yang menghubungkan proyek dengan billing. Jangan aktifkan jika ingin tetap memakai paket gratis.

## Alur penggunaan awal

1. Daftarkan akun dosen dengan email unik, NIP, dan nama kampus.
2. Masuk sebagai dosen, lalu atur hari dan jam yang tersedia.
3. Daftarkan akun mahasiswa dengan email unik, NIM, dan nama kampus yang sama dengan dosen.
4. Masuk sebagai mahasiswa, pilih dosen dari kampus tersebut, lalu ajukan topik, tanggal, dan slot bimbingan.
5. Dosen merespons pengajuan. Keduanya dapat melihat status dan melanjutkan percakapan pada detail bimbingan.

Nama kampus dicocokkan setelah spasi dirapikan dan huruf diabaikan besar-kecilnya. Jika daftar dosen kosong, pastikan akun dosen sudah terdaftar dan nama kampusnya sesuai.

## Build APK debug

```sh
flutter build apk --debug
```

File APK dibuat di `build/app/outputs/flutter-apk/app-debug.apk`. APK debug untuk pengembangan, bukan rilis distribusi. Build pertama dapat lebih lama karena Gradle mengunduh komponen Android yang dibutuhkan.

## Pemeriksaan kode

```sh
flutter analyze
```

Jalankan perintah dari root proyek setelah `flutter pub get`.

## Pemecahan masalah

- **`No matching client found for package name`**: package name di `google-services.json` tidak cocok dengan `applicationId` di `android/app/build.gradle.kts`. Unduh file konfigurasi untuk package yang benar.
- **`DefaultFirebaseOptions have not been configured`**: platform yang dipakai belum didukung. Proyek ini saat ini hanya mengonfigurasi Android.
- **`operation-not-allowed`** saat mendaftar: aktifkan provider Email/Password pada Firebase Authentication.
- **`permission-denied`** dari Firestore atau Storage: pastikan aplikasi mengarah ke project Firebase yang benar dan aturan pada bagian di atas sudah diterbitkan.
- **Perangkat tidak muncul**: jalankan `flutter doctor -v`, aktifkan emulator atau USB debugging, lalu periksa kembali `flutter devices`.
- **Build Android gagal**: pastikan Android SDK dan Java 17 tersedia, lalu jalankan `flutter clean` dan `flutter pub get` sebelum mencoba lagi.
- **Peringatan Kotlin Gradle Plugin dari plugin Firebase**: build saat ini tetap berhasil. Ini peringatan kompatibilitas untuk versi Flutter mendatang; perbarui Flutter dan paket FlutterFire saat proyek melakukan upgrade besar.

## Struktur utama

- `lib/screens/` — layar autentikasi, beranda, jadwal, dan alur bimbingan.
- `lib/widgets/` — komponen antarmuka yang digunakan bersama.
- `lib/services/` — autentikasi dan akses Firebase.
- `lib/models/` — model data pengguna, bimbingan, dan ketersediaan.
- `lib/theme/` — warna dan tema aplikasi.
- `firestore.rules`, `storage.rules` — aturan keamanan Firebase.
