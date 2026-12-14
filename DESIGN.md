# DESIGN.md | Sela UAS

**Progres 2 · Rekomendasi desain · 20 November 2026**

## Arah desain

Sela adalah direktori tempat belajar di Malang untuk mahasiswa yang sedang menentukan mau nugas sendiri atau diskusi kelompok. Pertanyaan utama saat membuka Sela adalah **“Di area mana gue bisa nugas, dan kenapa tempat itu cocok?”**

Rancangan melanjutkan karakter Sela sebagai panduan lokal yang tenang. Judul serif memberi karakter editorial, nama kawasan memberi konteks lokal, dan informasi praktis membantu pengguna membandingkan tempat.

**ENERGY 1 / RHYTHM 2 / MOTION 1.** Beranda berfokus pada pencarian, hasil memakai baris yang mudah dipindai, detail memberi ruang bagi penjelasan, dan simpanan mengutamakan jadwal. Gunakan transisi bawaan Flutter dengan animasi singkat untuk perubahan filter dan umpan balik tombol.

## Rekomendasi per halaman

| Halaman | Fokus | Susunan dari atas ke bawah |
| --- | --- | --- |
| Beranda | Memulai pencarian | Nama Sela dan akses berlabel **Tersimpan**, judul **Cari tempat buat nugas**, pencarian nama atau area, pilihan area, lalu pilihan **Nugas mandiri** atau **Diskusi kelompok**. Jika ada rekomendasi awal, tampilkan maksimal dua tempat dengan alasan singkat berdasarkan data. |
| Daftar tempat | Membandingkan hasil | Kolom pencarian, filter aktif yang bisa dilepas, jumlah hasil, lalu daftar vertikal. Kartu menampilkan nama, area, kategori belajar, biaya jika diketahui, dan satu alasan yang membedakan tempat itu. Aksi **Tambah tempat pribadi** tetap dapat dicapai dari daftar sebagai aksi sekunder. |
| Detail tempat | Menilai kecocokan | Foto jika tersedia, nama dan area, blok **Cocok untuk** dengan alasan, informasi penting berupa jam buka, alamat, biaya dan fasilitas, lalu sumber serta tanggal pengecekan. Gunakan aksi utama berlabel **Simpan tempat** dengan umpan balik saat status berubah. |
| Tempat Tersimpan | Menemukan kembali pilihan dan jadwal | Bagian **Pengingat belajar** di atas saat ada jadwal, lalu daftar simpanan. Sajikan nama tempat dan waktu pengingat dalam baris tersendiri. Tampilkan akses **Atur pengingat**, **Ubah jadwal**, dan **Batalkan pengingat** sesuai keadaan yang tersedia. |
| Tambah/Edit Tempat Pribadi | Menyunting catatan pengguna | Formulir yang sudah ada dengan label jelas, informasi wajib dan opsional yang terlihat, serta satu tindakan utama **Simpan tempat pribadi**. |

Alur utama menghubungkan pencarian, detail, dan simpanan.

```text
Beranda
  Pencarian / pilih area / pilih kebutuhan belajar
                       ↓
                 Daftar tempat
                       ↓
                 Detail tempat
                       ↓
                 Simpan tempat

Beranda → Tersimpan → Pilih tempat → Atur pengingat
Daftar tempat → Tambah tempat pribadi
```

Pilihan area awal adalah **Semua area**, **Sigura-gura**, dan **Dinoyo** jika katalog terverifikasi sudah mencakup keduanya. Filter dapat dikombinasikan dengan kebutuhan belajar. Status dipilih terlihat dari warna, tanda centang, dan label yang tetap bisa dibaca.

## Komponen dan gaya visual

| Elemen | Rekomendasi |
| --- | --- |
| Palet | Pertahankan latar krem `#FAF7F0`, permukaan putih `#FFFFFF`, teks `#23201C`, dan metadata `#6B645C`. Gunakan hijau `#1E4B3D` pada aksi utama, fokus, dan pilihan aktif. Hijau pucat `#E7EFE9` cocok untuk penekanan informasi seperti alasan rekomendasi. |
| Tipografi | Gunakan Newsreader untuk judul layar dan bagian. Gunakan Inter untuk nama di daftar, deskripsi, metadata, tombol, dan input. Gunakan token yang sudah ada pada `AppText`. |
| Komposisi | Gunakan jarak 16 dp di tepi layar ponsel, 8–12 dp di dalam kelompok informasi, dan 24 dp antarbagian. Gunakan satu fokus visual per layar. |
| Kartu hasil | Pilih satu kolom pada layar sempit. Pakai thumbnail kecil jika fotonya sesuai dengan tempat. Bila tidak ada, gunakan penanda lokasi atau tata letak teks. Detail tanpa foto dimulai dari nama tempat. |
| Ikon dan tombol | Pasangkan ikon bookmark dengan label **Tersimpan** di beranda. Pada detail, beri label aksi simpan. Ikon tanpa teks yang disediakan oleh komponen bawaan tetap punya nama aksesibel. |
| Aset | Logo, font, dan komponen Sela yang sudah ada menjadi acuan. Foto tempat nyata harus sesuai dengan lokasi dan memiliki sumber serta izin penggunaan yang jelas. |

## Kondisi layar dan aksesibilitas

| Kondisi | Tampilan |
| --- | --- |
| Memuat katalog | Sediakan indikator dan teks singkat **Memuat tempat**. Pertahankan tinggi area hasil agar tata letak tidak melompat. |
| API gagal atau waktu habis | Tampilkan **Katalog belum bisa dimuat** dan aksi **Coba lagi**. Akses ke simpanan dan pengingat lokal tetap tersedia. |
| Katalog berhasil dimuat tetapi kosong | Tampilkan **Belum ada tempat di katalog**. |
| Hasil pencarian atau filter kosong | Tampilkan **Belum ada tempat yang cocok** dan aksi **Reset filter** ketika filter aktif. Pertahankan kata kunci sehingga pengguna bisa mengoreksinya. |
| Informasi tempat belum tersedia | Tampilkan **Jam buka belum tersedia** atau **Biaya belum tersedia** sesuai field. |
| Simpanan kosong | Jelaskan bahwa pengguna bisa menyimpan dari detail tempat. Beri aksi **Cari tempat**. |

Uji desain pada lebar ponsel sekitar 320–430 dp dan satu ukuran layar lebar. Penyaring membungkus ke baris baru saat ruang berkurang. Daftar serta detail boleh bergulir ketika ukuran teks diperbesar. Target sentuh minimal 48 dp, ada fokus yang terlihat, dan teks normal ditargetkan memiliki rasio kontras minimal 4,5:1. Aksi di bawah layar perlu menghormati area aman dan keyboard.

## Arah setelah Progres 2

Jika jam buka per hari telah terverifikasi, **Buka Sekarang** dapat menjadi filter yang membantu pengguna sebelum berangkat. **Favorit Komunitas** dapat memakai rata-rata rating dan jumlah ulasan ketika fitur ulasan lintas pengguna sudah disepakati dan tersedia. Posisi yang paling sesuai adalah di daftar atau detail sebagai informasi tambahan. Simpanan pribadi tetap punya halaman sendiri.

Dokumen ini menjadi spesifikasi desain untuk implementasi. Tampilan rancangan perlu diverifikasi melalui Flutter dan emulator setelah diterapkan.

## Direktori Cepat · 22 November 2026

Pilihan Putra diadaptasi dari [Cafe Finder karya Ryan Ramzani](https://dribbble.com/shots/21852450-Cafe-finder-Mobile-App). Daftar satu kolom menampilkan thumbnail di kiri, nama, area dan kecocokan belajar di tengah, serta tombol simpan di kanan. Gaya warna, tipografi, dan ruang kosong mengikuti Sela. Filter area dan kegiatan langsung terlihat di daftar, sedangkan filter fasilitas dibuka sesuai kebutuhan.

Foto asli Perpustakaan UIN Malang menggunakan lisensi CC BY-SA 4.0. Tempat yang belum memiliki foto memakai ikon kategori. [Sumber dan lisensi foto](https://commons.wikimedia.org/wiki/File:Perpustakaan_UIN_Malang_01.jpg)

## Spesifikasi yang disetujui · 28 November 2026

Putra memilih **Terakota muda** pada preview `sela-preview-revisi.html` dan menyetujui semua bagian lain. Preview dengan pilihan awal sudah dikunci (SHA-256 `DFBA72FF44718F89F38F6ACB8D23C2125E1830FCDA0917E8B5DBED74D240C11B`). Bagian ini menjadi acuan terbaru untuk Beranda, detail tempat, dan identitas Android.

- Kepala layar dan area status berwarna terakota muda `#F2D4CB`. Satu garis bawah 2 dp `#A15443`, tanpa pola. Wordmark Newsreader **Sela** di tengah memakai espresso `#30221C`; dropdown Malang, lonceng, dan avatar tetap ada. Isi putih, aksen `#973D27`.
- Beranda mempertahankan banner foto, tombol **Cari tempat**, pilihan kategori, dan dua kartu rekomendasi. Dock putih mengambang memakai garis hangat dan tombol **Jelajah** bundar yang menonjol. Seluruh kontrol terhubung ke fungsi yang ada.
- Detail memakai header berwarna sama, tombol kembali dan bookmark di atas, lalu foto, kawasan, nama, alamat, fakta yang tersedia, dan **Cocok untuk** dengan alasan spesifik. Aksi bawah **Atur pengingat** membuka pemilih tanggal dan jam yang sudah dipakai di Pengingat. Informasi sumber dan bagian lanjutan tersedia saat digulir.
- Kisaran harga tampil di kartu kafe dan detail saat bersumber. Tempat gratis melewati baris harga kafe. Angka TUKU di preview hanya contoh tata letak.
- Android menampilkan nama **Sela** dan ikon huruf **S** berwarna putih di atas terakota. Notifikasi memakai versi satu warna dari huruf yang sama dan berisi **Waktunya belajar** serta nama tempat.

## Navigasi Peta dan Profil · 28 November 2026

Putra memilih **Tambah Peta** pada preview `sela-peta-dan-dock-ringkas.html` dan menyetujui Profil sederhana untuk demo. Beranda memuat pencarian dan filter langsung. Profil dipakai untuk akun dan pengaturan. Dokumen ini menetapkan rancangan sebelum implementasi.

| Layar | Susunan dan interaksi |
| --- | --- |
| Beranda | Header terakota muda dengan dropdown kawasan, wordmark, lonceng, dan ikon Profil di kanan atas. Banner, pilihan **Semua**, **Kafe**, **Nugas mandiri**, dan **Diskusi kelompok**, dua rekomendasi, serta **Pilihan lain** mengikuti hasil filter dan bisa digulir. |
| Dock | Lima tujuan dalam urutan **Beranda · Tersimpan · Jelajah · Pengingat · Peta**. Tombol Jelajah tetap di tengah. Profil dibuka sebagai halaman tersendiri melalui ikon di header dan tombol kembali mengembalikan layar sebelumnya. |
| Peta | Peta jalan Malang dari OpenStreetMap melalui OpenFreeMap, kategori yang sama dengan Beranda, pin, dan satu kartu tempat terpilih. Kawasan dan kategori berlaku bersama antara Beranda dan Peta. Ketuk pin untuk memilih tempat, lalu ketuk **Lihat detail** pada kartu. Peta bisa diperbesar dan digeser. |
| Jelajah | Pencarian, filter, dan hasil. **Muat ulang katalog** ada di dekat hasil, dengan status menunggu, berhasil beserta jumlah tempat, serta gagal beserta tindakan mencoba lagi. Beranda dapat mencoba lagi bila pengambilan katalog gagal. |
| Profil | **Akun**, **Notifikasi pengingat**, **Privasi & data**, dan **Tentang Sela**, dalam urutan itu. Empat bagian dapat dilihat dari keadaan tamu. Latar putih, kartu dan pemisah hangat, judul Newsreader, aksen terakota. |

### Keadaan Profil

- **Tamu** melihat tombol **Masuk untuk demo**. Setelah masuk, kartu menampilkan avatar inisial, nama, email contoh, dan penanda **Akun demo**. **Edit profil** mengubah nama tampilan. **Keluar** mengakhiri sesi.
- Sela belum memiliki konfigurasi Google Sign-In. Rilis demo memakai sesi contoh lokal yang diberi label, tanpa akun Google atau data autentikasi. Nama tampilan dan status sesi disimpan di perangkat. Simpanan dan jadwal pengingat memakai penyimpanan lokal yang sudah ada.
- **Notifikasi pengingat** menampilkan **Aktif** atau **Nonaktif** dari Android dan membuka pengaturan notifikasi Sela. Setelah kembali, status diperbarui. Jadwal dibuat di detail tempat atau dikelola di Pengingat.
- **Privasi & data** menjelaskan akun contoh, penyimpanan perangkat, permintaan katalog, sumber peta, dan izin notifikasi. **Tentang Sela** memuat fungsi, versi, dan sumber.
- REST API tetap mengirim katalog. Peta hanya menampilkan entri dengan koordinat yang telah dirujuk dan memberi jumlah pin yang terlihat. Jika filter tidak punya pin, beri akses **Buka di Jelajah** untuk melihat daftar.

## Revisi tampilan dan cakupan kawasan · 28 November 2026

- **Beranda** memakai dua kartu rekomendasi dengan lebar dan tinggi setara. Posisi nama, rating, dan keterangan sejajar meski nama atau deskripsi membungkus ke baris berikutnya. Kartu ditumpuk pada lebar sempit atau ukuran teks besar agar isi tetap terbaca.
- **Tersimpan** memakai judul Newsreader, jumlah tempat dalam lingkaran, dan garis terakota yang memisahkan judul dari daftar. Jumlah berubah ketika bookmark ditambah atau dihapus.
- **Peta** menempatkan judul dan filter sebelum garis pemisah, kemudian menunjukkan jumlah lokasi hasil filter. Pilihan kawasan mengarahkan peta ke titik-titik yang relevan. Pin yang berdekatan muncul sebagai penanda bernomor yang membuka daftar tempat. Kartu di bawah peta membuka detail tempat yang dipilih.
- **Profil** memakai kartu akun terakota dan daftar pengaturan satu kolom. Aksi masuk, edit, dan keluar tersedia sesuai keadaan akun demo. Pengaturan notifikasi, privasi, dan informasi Sela berada pada halaman yang sama.

## Beranda dan halaman Progres 4 · 5 Desember 2026

Arahan visual mengikuti preview interaktif `sela-preview-semua-halaman.html` yang dipilih Putra. Latar putih hangat, aksen terakota muda, judul Varela Round, teks Nunito Sans, dan wordmark Sela menggunakan Newsreader. Pilihan kawasan berada dalam tombol bulat ringkas dengan daftar berpoin. Dock lima tujuan menggunakan warna cokelat tua. Jelajah berada di tengah.

Beranda menempatkan judul atau sapaan akun di atas pencarian dan kategori. Dua hasil teratas tampil sebagai kartu foto dengan kawasan, nama tebal, dan angka rating di bagian bawah. Saat semua kawasan ditampilkan, daftar **Pilihan lainnya** mengikuti urutan yang dipilih di preview, yaitu Titik Koma Buring, Perpustakaan Pusat UIN Malang, dan Toko Kopi TUKU Malang. Saat filter aktif, daftar mengikuti hasil filter. **Lihat semua** membuka Jelajah dengan filter beranda. Peta, Tersimpan, Pengingat, detail, serta formulir akun dan ulasan mengikuti palet dan tipografi tersebut.

Profil menempatkan Riwayat Kunjungan di bawah akun dan di atas Pengaturan. **Sudah berkunjung** pada detail mencatat kunjungan secara manual. Rating dan ulasan pengunjung muncul pada entri riwayat akun yang bersangkutan. Rating sumber Google Maps tetap berlabel sumber pada detail.

Keputusan Putra melalui chat pada 5 Desember 2026 menetapkan satu entri kunjungan per tempat per akun. Tombol **Edit ulasan** membuka rating dan ulasan yang telah tersimpan agar pengguna dapat memperbarui keduanya. Tanggal kunjungan pertama tetap tercatat.

Pada 9 Desember 2026, Putra meminta Beranda bisa digulir untuk melihat lebih banyak tempat saat kawasan **Malang** dipilih. Bagian **Pilihan lainnya** menampilkan seluruh hasil setelah dua kartu unggulan. Tiga tempat yang dipilih pada preview tetap menjadi urutan awal daftar tanpa filter.
