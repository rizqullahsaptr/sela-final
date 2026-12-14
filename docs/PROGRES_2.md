# Progres 2 Sela UAS

## Perubahan sejak Progres 1

- Katalog publik Sela dibaca melalui `GET /places` dari server Node.js pada laptop untuk demo.
- Katalog awal berisi empat lokasi dengan sumber pengelola, dua di Sigura-gura dan dua di Dinoyo. Kategori belajar memakai informasi ruang dan layanan yang tersedia.
- Beranda menyediakan pilihan area dan kebutuhan belajar. Daftar menunjukkan alasan kecocokan dan detail menunjukkan sumber serta tanggal pengecekan.
- Simpanan pribadi dan pengingat tetap disimpan di Android. Tempat dari katalog REST yang sudah dimuat dapat dibuka kembali dari simpanan saat API tidak tersedia. Entri contoh Progres 1 dapat muncul kembali di simpanan lama dengan catatan sumbernya.
- Formulir tambah/edit tempat pribadi tersedia via aksi sekunder di halaman daftar. Rating dan ulasan lintas pengguna masih merupakan usulan lanjutan.

## Sumber katalog

Informasi berikut diperiksa pada 20 November 2026 WIB. Jam, akses, dan biaya mengikuti pengelola. Biaya yang belum terverifikasi ditampilkan sebagai **Biaya belum tersedia**. Kategori aktivitas adalah penilaian Sela berdasarkan fasilitas atau layanan yang disebutkan oleh sumber.

| Tempat dan area | Dasar kategori, jam, dan akses |
| --- | --- |
| La Luna Space · Sigura-gura | Pengelola menyediakan area kafe untuk bekerja dan ruang privat untuk pertemuan. Jam dan alamat menggunakan halaman lokasi. [Lokasi](https://www.lalunaspace.id/lokasi) · [Deskripsi area dan ruang](https://www.lalunaspace.id/) |
| Perpustakaan Pusat ITN Malang · Sigura-gura | Ruang baca dan alamat Kampus 1 disebut oleh perpustakaan. Fasilitas internet dinyatakan untuk mahasiswa ITN. Jam dan akses pengunjung luar perlu dikonfirmasi kepada pengelola. [Profil perpustakaan](https://library.itn.ac.id/index.php/https-library-itn-ac-id-index-php-2020-03-05-about-perpustakaan-itn-malang/) · [Fasilitas](https://library.itn.ac.id/index.php/fasilitas/) |
| Perpustakaan Pusat UIN Malang · Dinoyo | Perpustakaan mendokumentasikan ruang individual dan kolaboratif beserta aturan peminjaman, jam gedung, serta jam layanan ruang. [Ruang belajar](https://library.uin-malang.ac.id/study-rooms/) · [Jam layanan](https://library.uin-malang.ac.id/) · [Alamat kampus](https://uin-malang.ac.id/id) |
| Perpustakaan dan Kearsipan UNISMA · Dinoyo | Layanan referensi mendukung tugas yang memerlukan sumber pustaka. Alamat dan jam tersedia di situs pengelola. [Informasi perpustakaan](https://library.unisma.ac.id/) |

## Menjalankan demo

Klik dua kali `Mulai-Sela-UAS.cmd` di folder proyek. Launcher menyalakan API lokal dan membuka atau memakai ulang **Medium Phone**. Jika tersedia, launcher memasang `APK_HASIL/Sela_UAS_Direktori_Cepat_Debug.apk`. Jika berkas itu tidak ada, launcher memakai APK Progres 2 yang digunakan pada pengujian di bawah.

Untuk menjalankan dari source, dari folder yang berisi `pubspec.yaml`, jalankan API dan Flutter di dua terminal.

```powershell
node api/server.mjs
```

```powershell
flutter run
```

API tersedia di `http://127.0.0.1:8732/places` pada laptop. APK debug emulator mengakses endpoint ini melalui `http://10.0.2.2:8732`. Build yang ditujukan ke lingkungan lain dapat memakai `--dart-define=SELA_API_BASE_URL=https://alamat-api` dengan server HTTPS yang dapat dijangkau. [Pemetaan jaringan Android Emulator](https://developer.android.com/studio/run/emulator-networking-address).

Sumber publik server adalah `api/places.json`. Server membacanya saat setiap permintaan diterima. Untuk memperagakan perubahan, pakai salinan katalog uji dengan variabel lingkungan `SELA_CATALOG_PATH`. Secara default server hanya mendengarkan loopback laptop. Endpoint ini menyediakan operasi baca.

## Urutan demo

1. Buka aplikasi dan tunjukkan katalog berisi tempat nyata.
2. Pilih **Sigura-gura**, aktifkan **Diskusi kelompok**, lalu buka La Luna Space untuk melihat alasan kecocokan.
3. Kembali ke beranda, pilih **Dinoyo**, lalu buka tempat yang cocok untuk **Nugas mandiri**.
4. Pada skenario data uji, ubah satu informasi pada respons server, ketuk **Muat ulang katalog**, dan tunjukkan perubahan di aplikasi.
5. Buka kembali satu tempat dari **Tersimpan**. Pengingat tetap mengikuti alur Progres 1.

## Hasil verifikasi

- `flutter analyze` bersih dan 51 tes Flutter lulus. Tes mencakup pembacaan dan pemuatan ulang REST, respons kosong, kegagalan HTTP, serta alur yang sudah ada.
- Pemeriksaan endpoint lokal menghasilkan HTTP 200 untuk `GET /places`, 404 untuk rute tidak dikenal, dan 405 untuk `POST /places`.
- APK debug 1.2.0+3 dipasang di Medium Phone Android 17/API 37. Filter **Sigura-gura** menampilkan dua tempat di area itu dan kombinasi dengan **Diskusi kelompok** menyisakan La Luna Space.
- Katalog uji ditinggalkan terpisah dari katalog publik. Perubahan nama berlabel **UJI REST** muncul setelah **Muat ulang katalog**, lalu tampilan kembali ke nama asli setelah respons dipulihkan.
- Saat server uji dihentikan, Medium Phone menampilkan **Katalog belum bisa dimuat** dan tempat yang sudah disimpan tetap dapat dibuka. Launcher kemudian memulai API katalog publik yang isinya cocok dengan `api/places.json` dan katalog kembali tampil.
- SHA-256 APK Progres 2 `0CF47B380E7EF16E49AFD9461DD9225C87B2A25EF95441996ABD004474DC2A22`. SHA-256 APK Progres 1 tetap `F49AAA323C9DA9A55C1C6BB24F80EF14F60623539495FDFA72BD5E414FDC1E18`.

[Beranda](bukti-progres-2/01-beranda-rest.png) · [Filter area dan kebutuhan](bukti-progres-2/02-sigura-diskusi.png) · [Detail tempat](bukti-progres-2/03-detail-la-luna.png) · [Bukti perubahan data uji](bukti-progres-2/04-perubahan-data-uji.png) · [API tidak tersedia](bukti-progres-2/05-api-tidak-tersedia.png)
