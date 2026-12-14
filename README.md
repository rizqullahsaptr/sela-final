# Sela 2.0.12

Sela membantu mahasiswa menemukan tempat belajar, menyimpan pilihan, dan memasang pengingat belajar. Versi ini melanjutkan proyek UTS Mobile Programming Practicum kelas E oleh Muhammad Rizqullah Saputra (240605110102).

Versi di branch `main` adalah versi akhir pengembangan untuk UAS. [Source pada repositori Praktikum](https://github.com/rizqullahsaptr/Mobile-Programming-Practicum/tree/main/UAS_SELA) dan [snapshot UTS](https://github.com/rizqullahsaptr/sela-uts-flutter/tree/f758d051b1f22bde10913eedf796b3fc2b2c2a35).

## Jalankan di Android

Dari folder proyek, jalankan `node api/server.mjs --progress4` pada terminal terpisah. Server memakai Node.js 24 dan mendengarkan di `127.0.0.1:8733`. Emulator Android mengakses server melalui `10.0.2.2:8733`.

Launcher `Mulai-Sela-UAS.cmd` dapat membuka emulator dan memasang APK apabila file `APK_HASIL/Sela_UAS_Rating_Lengkap_Debug.apk` tersedia secara lokal. Untuk menjalankan langsung dari source, gunakan langkah Flutter di bawah.

Katalog memuat 69 tempat di 13 kawasan Malang melalui `GET /places`. Setiap kawasan memiliki 5–6 entri dan seluruh 69 tempat mempunyai titik pada peta serta rating dan jumlah ulasan bersumber. Setiap detail memiliki deskripsi dan catatan kunjungan, dengan biaya, jam, serta rating apabila datanya tersedia. Kartu dan detail menampilkan foto yang tersedia dari aset lokal atau langsung dari situs sumber. Lihat [catatan perubahan, demo, dan cakupan foto](docs/PROGRES_DETAIL_KATALOG.md).

Buka folder repositori ini di Android Studio, pilih Medium Phone, lalu jalankan `lib/main.dart`. Perintah terminal berikut dijalankan dari folder yang sama.

```sh
flutter pub get
flutter run
```

Aplikasi Android menggunakan ID `com.rizqullahsaptr.sela.uas`. Tempat pribadi dan simpanan disimpan pada perangkat. Berikan izin notifikasi ketika menjadwalkan pengingat. Pada target non-Android pengingat tidak tersedia dan perubahan bertahan selama sesi aplikasi.

## Demo Sela UAS 2.0.12

1. Dari Beranda, buka daftar kawasan dan tunjukkan perubahan dua kartu unggulan dan bagian **Pilihan lainnya**. Gunakan **Lihat semua** untuk membuka Jelajah.
2. Ketuk **Profil → Masuk → Coba akun demo**. Profil menampilkan contoh kunjungan dan satu ulasan yang ditandai sebagai contoh.
3. Buka detail tempat lain dan pilih **Sudah berkunjung**. Buka **Profil → Riwayat kunjungan → Tulis ulasan**, pilih bintang dan tulis ulasan. Setelah menyimpan, gunakan **Edit ulasan** untuk memperbarui bintang dan teks pada entri yang sama.
4. Tunjukkan **Tersimpan**, **Peta**, dan **Pengingat** dari dock bawah. Untuk menguji notifikasi, buat jadwal dari detail tempat yang waktunya masih akan datang.

Akun, riwayat, dan ulasan disimpan per akun pada SQLite lokal di `api/.sela-data`. Sumber katalog publik tetap `GET /places`. Akun demo dibuat khusus untuk sesi demonstrasi.

Lihat [progres dan alur demo](docs/PROGRES_UAS.md) dan [sumber aset foto](docs/ASSET_SOURCES.md).
# Pencarian foto tempat pribadi

Di Jelajah, buka **Tambah tempat pribadi**, isi nama dan kawasan, lalu pilih jenis tempat. **Cari foto tempat** mencari di Wikimedia Commons. Jika hasilnya cocok, foto tampil dengan kredit dan lisensi, dan tautannya ikut disimpan. Jika foto tidak ditemukan, Sela memakai ilustrasi sesuai jenis tempat.

Pencarian baru tidak memerlukan akun atau API key. Perpustakaan Pusat UIN Malang di Dinoyo punya tautan foto Commons yang sudah dicocokkan dalam katalog. Untuk tempat lain, Sela hanya menerima hasil yang nama dan kawasannya cocok serta lisensinya mendukung penggunaan ulang.

[Audit rating dan titik katalog](docs/AUDIT_PIN_DAN_RATING.md)
