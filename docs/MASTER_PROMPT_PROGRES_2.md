# Master Prompt Progres 2 | Sela UAS

Gunakan bagian instruksi di bawah untuk melanjutkan Sela UAS pada proyek Flutter yang sudah ada.

## Tujuan

Lanjutkan Sela untuk Progres 2 Mobile Programming Practicum kelas E. Ubah sumber katalog utama agar Flutter memuat **tempat belajar nyata di Malang melalui REST API**. Fokuskan pengalaman pada memilih tempat berdasarkan area dan kebutuhan belajar. Terapkan arah visual dari [DESIGN.md](../DESIGN.md) pada alur pencarian, daftar, detail, dan simpanan.

## Konteks proyek

- Folder implementasi adalah `08_Mobile_Programming_Practicum/tugas/FLUTTER_MODUL_1_11/UAS_SELA`. Baca instruksi proyek yang berlaku dan [catatan Progres UAS](PROGRES_UAS.md) sebelum mengubah kode.
- Pada Progres 1, Putra menyampaikan bookmark pribadi dan pengingat belajar Android. Formulir tambah/edit tempat pribadi juga telah tersedia pada build. Katalog bawaan masih memakai data contoh dari `assets/data/places.json`.
- Arahan aslab yang disampaikan Putra adalah memakai REST API dan memakai tempat nyata sesuai domisili. Sigura-gura dan Dinoyo menjadi usulan area awal.
- Rating dan ulasan komunitas merupakan ide pengembangan. Kebutuhan API tulis dan CRUD penuh masih menunggu ketentuan yang lebih spesifik.

## Lingkup implementasi

1. Audit `lib/data/place_repository.dart`, `lib/models/place.dart`, dan `lib/data/study_planner.dart`. Gunakan alur yang ada untuk memuat katalog, mencocokkan pencarian dan fasilitas, menyimpan ID tempat, dan menangani pengingat.
2. Siapkan katalog kecil dari tempat nyata. Utamakan sumber pengelola, tautan lokasi yang bisa diperiksa, serta bukti kunjungan dari Putra bila tersedia. Catat sumber dan tanggal pengecekan untuk tiap entri. Gunakan jumlah lokasi yang bisa diverifikasi dengan layak.
3. Hubungkan Flutter ke endpoint baca katalog. Perlakukan perubahan respons server sebagai sumber perubahan data yang terlihat di aplikasi. Base URL dikonfigurasi per lingkungan dan dapat dijangkau emulator.
4. Sesuaikan antarmuka berdasarkan `DESIGN.md`. Sediakan pencarian nama atau area, filter area dan kebutuhan **Nugas mandiri** / **Diskusi kelompok**, alasan singkat pada hasil, serta detail yang memuat informasi praktis.
5. Jaga alur Progres 1. Simpanan, formulir pribadi, dan pengingat tetap menggunakan penyimpanan lokal Android sesuai perilaku yang sudah berjalan. Gunakan ID katalog yang stabil dan berbeda dari ID contoh atau ID tempat pribadi. Pertahankan akses ke simpanan lama serta pengingatnya melalui resolusi data lama yang diberi label sesuai sumbernya.

## Data katalog dan REST API

Endpoint minimum yang diusulkan untuk Progres 2 adalah `GET /places`. Kembalikan HTTP 200 dan JSON dengan objek `{"places": [...]}`. Pertahankan struktur data yang cocok dengan model Flutter atau adaptasikan di repository.

| Field | Isi |
| --- | --- |
| `id`, `name`, `area` | ID unik dan stabil, nama tempat sesuai sumber, serta area yang bisa dipakai untuk filter. |
| `address`, `openingHours` | Alamat dan jam operasional yang dapat diverifikasi. Nilai kosong atau null berarti informasinya belum tersedia. |
| `priceMin`, `priceMax` | Integer dalam rupiah jika diketahui. Gunakan null untuk nilai yang belum diketahui. Nilai 0 berarti gratis jika sudah dipastikan. |
| `studyModes`, `modeNotes` | Gunakan nilai `fokus` dan/atau `diskusi`. Beri alasan berbasis atribut tempat, seperti bukti meja yang mendukung kerja kelompok. |
| `facilities` | Kode fasilitas yang dikenali proyek dan sesuai bukti. |
| `sourceUrl`, `verifiedAt` | Tautan sumber utama dan tanggal pemeriksaan. Bila informasi berasal dari beberapa sumber, catat per field di daftar sumber katalog. |
| `photoUrl` | Opsional, hanya untuk foto tempat yang sesuai dan boleh digunakan. |

Untuk demo awal, kamu dapat memakai API sederhana yang dapat dikendalikan proyek atau sumber REST yang sudah tersedia dan sesuai. Pilih pendekatan sesuai perangkat yang tersedia. Dengan katalog kecil, filter dan pengurutan dapat memakai `PlaceQuery` setelah respons diterima. Jika aslab meminta operasi tulis, sesuaikan endpoint dan validasi berdasarkan ketentuan yang sudah dipastikan.

Pastikan respons kosong, JSON rusak, koneksi terputus, waktu habis, dan HTTP gagal ditangani terpisah sesuai keadaan. Saat API gagal, beri pesan dan tombol **Coba lagi**. Area simpanan lokal tetap bisa diakses. Data contoh historis hanya muncul dengan label sumber yang jelas.

## Batas dan keputusan

- Pertahankan folder UTS, APK Progres 1, versi lama, serta data pengguna. Simpan hasil baru secara terpisah dengan penamaan versi yang jelas.
- Status rekomendasi awal adalah **cocok untuk aktivitas**, berdasarkan informasi yang tersedia. Rating, jumlah ulasan, dan klaim popularitas berasal dari penggunaan aktual setelah fitur komunitas tersedia.
- Kebutuhan akun, ulasan publik, rating agregat, GPS, dan filter **Buka Sekarang** dicatat sebagai pengembangan lanjutan. Buka Sekarang membutuhkan jadwal per hari yang sudah terverifikasi.
- Gunakan data nyata dengan sumber yang tercatat. Entri contoh atau data uji harus diberi label sesuai asalnya. Konfigurasi publik hanya boleh berisi data yang aman untuk dibagikan. Simpan kredensial di luar source, laporan, log yang dibagikan, dan riwayat Git.

## Verifikasi dan bahan demo

- Uji `GET /places` secara langsung dan lihat bahwa Flutter menerima responsnya. Siapkan bukti permintaan dan tangkapan layar katalog.
- Buktikan data dinamis dengan memperbarui satu informasi yang punya bukti atau memakai entri khusus yang jelas berlabel **data uji**. Muat ulang dan cocokkan nilai lama serta nilai baru. Bersihkan status uji sesuai cara kerja sumber data yang disetujui.
- Uji pencarian nama dan area, kategori mandiri dan diskusi, hasil kosong, kegagalan API serta pemulihannya. Uji bahwa simpanan, perubahan tempat pribadi, dan pengingat berjalan seperti semula.
- Jalankan analisis dan tes Flutter yang relevan. Bangun APK terpisah dan verifikasi jalur demo di Medium Phone. Tandai dengan jelas jika suatu uji baru dilakukan pada lingkungan lokal atau jika belum bisa diverifikasi.
- Perbarui bahan Progres 2 dengan daftar perubahan dari Progres 1, sumber data, cara menjalankan API dan aplikasi, hasil uji, serta tangkapan layar aktual. Jika API masih berjalan secara lokal untuk demo, tuliskan status tersebut di laporan.

## Alur demo

Buka Sela dan muat katalog dari API. Pilih area dan kebutuhan belajar, lalu buka satu tempat dan jelaskan kenapa informasinya membantu memilih lokasi. Tunjukkan satu perubahan respons API yang terbaca kembali di aplikasi.
