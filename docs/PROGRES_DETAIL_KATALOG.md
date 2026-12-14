# Progres Sela UAS — Detail tempat dan katalog Malang

24 November 2026 WIB. Rancangan visual yang dipilih Putra menggunakan dasar putih dan aksen terakota.

## Perubahan dari versi sebelumnya

- Katalog publik bertambah dari 4 menjadi 19 tempat di 13 kawasan Malang. Empat ID awal dipertahankan agar katalog baru tetap terhubung dengan simpanan yang sudah ada.
- Pilihan kawasan memakai satu dropdown di beranda dan daftar supaya hasil tetap dekat dengan pencarian, termasuk saat katalog bertambah.
- Tema Flutter memakai dasar putih dan aksen terakota. Halaman detail mengelompokkan biaya, jam buka, dan rating yang tersedia sebelum penjelasan kecocokan aktivitas.
- Angka rating dan jumlah ulasan diambil dari catatan pengecekan Google Maps pada 22 November 2026. Tautan Google Maps membuka listing terkait untuk melihat foto dan ulasan terkini. Tautan pengelola digunakan untuk konfirmasi biaya atau jam yang belum tersedia.
- Foto Perpustakaan UIN memakai foto lokasi dari Bennylin. Gambar pada 18 tempat lain merupakan ilustrasi AI yang ditandai pada daftar dan halaman detail.

## Alur REST API

1. `api/server.mjs` menerima `GET /places` dan membaca `api/places.json`.
2. `lib/data/place_repository.dart` meminta endpoint melalui HTTP dan mengubah JSON menjadi objek `Place`.
3. Flutter menampilkan katalog, menyaring data yang dimuat sesuai kawasan, dan meneruskan tempat pilihan ke halaman detail. Endpoint ini melayani operasi baca.

## Urutan demonstrasi

1. Klik ganda `Mulai-Sela-UAS.cmd` untuk menjalankan API lokal dan membuka Sela di Medium Phone.
2. Pilih **Gading Kasri**, buka **Toko Kopi TUKU Malang**, lalu tunjukkan rating bertanggal dan aksi untuk membuka Google Maps.
3. Pilih **Bakalankrajan** untuk melihat contoh biaya gratis dan **Soekarno Hatta** untuk melihat contoh jam buka Fore.
4. Buka `http://127.0.0.1:8732/places` di laptop dan tunjukkan bahwa data tempat dikirim sebagai JSON. Untuk demo perubahan, gunakan salinan katalog uji dengan `SELA_CATALOG_PATH`, lalu ketuk **Muat ulang katalog** di Sela.

## Sumber dan cakupan data

Setiap entri API mencantumkan tautan sumber di `sourceUrl`. Jam buka dicantumkan jika ada jadwal yang dapat dirujuk, antara lain pada [Fore Soekarno Hatta](https://stores.fore.coffee/fore-coffee-jl-soekarno-hatta-malang-coffee-shop-kec-lowokwaru-malang-562002/Home), [Fore Plaza Begawan](https://fore.cafe/id/lokasi-store/), dan [EJSC](https://pppbulu.dkp.jatimprov.go.id/baca/berkolaborasi-dengan-ejsc-malang-luncurkan-program-circle-hub-siparimanta-20-untuk-tingkatkan-kompetensi-alumni-magang). Biaya gratis pada tiga coworking Pemkot mengikuti [informasi Pemerintah Kota Malang](https://malangkota.go.id/2025/02/27/pemkot-sediakan-coworking-space-solusi-kerja-fleksibel-era-kekinian/). Alamat TUKU memakai Jl. Jombang No. 27 berdasarkan [laporan RRI](https://rri.co.id/malang/kuliner/866822/kopi-tuku-hadir-di-kota-malang-dengan-konsep-minimalis-dan-modern) dan tautan Maps dipakai untuk melihat pin.

Rating merupakan catatan bertanggal. Sumber harga umum yang belum dapat dicocokkan ke tempat atau paket disimpan sebagai data kosong. Perhitungan jarak perangkat belum tersedia.

## Verifikasi

- `flutter analyze --no-pub` bersih dan 54 tes Flutter lulus, termasuk filter kawasan, alur detail tanpa biaya atau jam, dan penerusan tautan lokasi.
- Server Node yang dijalankan untuk uji mengembalikan HTTP 200 dengan 19 entri di 13 kawasan. Filter Gading Kasri menemukan satu entri, Toko Kopi TUKU Malang. HTTP `POST /places` mengembalikan status 405.
- APK debug 1.3.0+5 tersedia di `APK_HASIL/Sela_UAS_Detail_Katalog_Debug.apk`. SHA-256 `375C746EBFFE4999D8DEF371B3AAD9A0C6554FEF79C7C016940B2444944AAA57`.
- Launcher memasang dan membuka APK di Medium Phone. Pemilihan **Gading Kasri** lewat dropdown menyisakan TUKU, detail menampilkan rating dan label ilustrasi, dan Android meneruskan tautan TUKU ke Google Maps. [Bukti filter](bukti-detail-katalog/01-filter-gading-kasri.png) dan [bukti detail](bukti-detail-katalog/02-detail-tuku.png).

## Beranda putih-terakota di Android

APK implementasi awal beranda adalah `APK_HASIL/Sela_UAS_Terakota_Debug.apk` versi 1.4.0+6. SHA-256 `E3C511BD4FB355FFDB542CC36181E970BD6580B522173E64E107F35AD44F76D5`.

- Beranda memakai header bergaris grid dengan dropdown kawasan, banner foto dan tombol **Cari tempat**, dua kartu rekomendasi, serta daftar ringkas **Pilihan lain**. Header dan dock tetap terlihat saat daftar digulir.
- Dock menghubungkan **Beranda**, **Tersimpan**, **Jelajah**, **Pengingat**, dan **Profil**. Pilihan kawasan menyaring beranda dan diteruskan saat masuk ke Jelajah.
- Verifikasi akhir di Medium Phone mencakup lima tujuan dock, scroll beranda, pemilihan **Gading Kasri**, dan detail TUKU. Endpoint mengirim 19 tempat publik di 13 kawasan. `flutter analyze --no-pub` bersih dan 54 tes lulus.

[Beranda di emulator](bukti-beranda-terakota/01-beranda.png) · [Daftar saat digulir](bukti-beranda-terakota/02-beranda-digulir.png).

APK demo `APK_HASIL/Sela_UAS_Header_Kontras_Debug.apk` versi 1.4.1+7 memakai grid header yang lebih renggang, garis pemisah bawah header yang lebih tegas, dan garis luar abu hangat pada dua kartu rekomendasi. Analisis Flutter bersih dan 54 tes lulus. SHA-256 `C0BDC29FD2254EC75D38027DD6167E332343ED13647B446D7484A15C00B42623`. [Beranda versi 1.4.1 di emulator](bukti-beranda-terakota/03-header-kontras.png).

## Preview Terakota muda di Flutter · 28 November 2026

Putra memilih Terakota muda dan menyetujui susunan preview. Keputusan warna dan komponen dicatat di [DESIGN.md](../DESIGN.md). Sela 1.5.0+8 memakai kepala layar `#F2D4CB` dan satu garis bawah `#A15443`, wordmark espresso, serta dock putih mengambang. Detail memakai bookmark di atas dan tombol **Atur pengingat** di bawah.

Harga TUKU adalah Rp27.000 untuk Kopi Susu Tetangga pada [menu GoFood cabang Malang](https://alpha.gofood.co.id/malang/restaurant/toko-kopi-tuku-malang-406214ff-be73-426d-b039-80f586d0f4ad). Harga Rp25.000–Rp33.000 pada Fore Soekarno Hatta merangkum kopi pilihan yang tercantum pada [halaman cabang](https://stores.fore.coffee/fore-coffee-jl-soekarno-hatta-malang-coffee-shop-kec-lowokwaru-malang-562002/Home) dan [menu resmi Fore](https://fore.coffee/menu/). Kartu dan detail menampilkan harga yang tersedia. Tempat gratis melewati baris kisaran biaya.

Launcher `Mulai-Sela-UAS.cmd` memasang APK `APK_HASIL/Sela_UAS_Terakota_Muda_Debug.apk` dan membuka Medium Phone. SHA-256 `8C6044E6B9AD22D4E1BC27771A5C29B4A5BC823BA357983990D2E66A6A87A3B8`. Analisis Flutter bersih, 57 tes lulus, dan REST API memuat 19 tempat. Verifikasi perangkat mencakup Beranda, filter Gading Kasri, harga TUKU pada kartu dan detail, alasan aktivitas EJSC, serta pemilihan waktu pengingat dari detail.

Kelima tujuan dock diuji langsung. Panel Android menampilkan nama **Sela**, ikon **S**, dan notifikasi pengingat EJSC setelah emulator dimulai ulang untuk menyegarkan ikon sistem. Pengingat uji dijadwalkan pukul 12.04 dan terlihat pukul 12.05 WIB. Label tombol **Ubah pengingat** dapat bertahan jika halaman detail tetap terbuka saat notifikasi masuk. Pemilih waktu tetap dapat menjadwalkan sesi berikutnya.

[Beranda](bukti-terakota-muda/01-beranda.png) · [Detail EJSC](bukti-terakota-muda/02-detail-ejsc.png) · [Detail TUKU](bukti-terakota-muda/05-detail-tuku.png) · [Ikon aplikasi Android](bukti-terakota-muda/07-ikon-aplikasi.png) · [Notifikasi setelah penyegaran ikon](bukti-terakota-muda/08-notifikasi-setelah-reboot.png).

## Status muat ulang di Profil · 28 November 2026

Putra melaporkan sulit mengetahui hasil setelah menekan **Muat ulang katalog**. Pada Sela 1.5.0, tampilan Profil ternyata sama sebelum dan sesudah tombol ditekan. Sela 1.5.1+9 memberi status ketika menunggu respons, saat berhasil beserta jumlah tempat, dan saat gagal beserta pesan server. Tombol dapat dipakai lagi setelah proses selesai.

Analisis Flutter bersih dan 57 tes lulus, termasuk respons 503 dan muat ulang saat isi katalog sama. Lewat Medium Phone, launcher memasang versi 1.5.1 dan tombol menampilkan **Katalog berhasil dimuat ulang. 19 tempat tersedia.** Paket terbaru `APK_HASIL/Sela_UAS_Status_Katalog_Debug.apk` dengan SHA-256 `44DAFCCFB3613C1F030C51FB8BA2FC511433C9F9A7EDA8D2BF30E67AE0757D1A`. [Bukti Profil di emulator](bukti-terakota-muda/09-profil-katalog.png).

## Peta dan Profil · 28 November 2026

Putra menyetujui opsi **Tambah Peta**, Profil di ikon kanan atas, dan pengaturan sederhana untuk demo. Arah dicatat di [DESIGN.md](../DESIGN.md) sebelum implementasi.

- Dock memuat lima tujuan dengan Jelajah di tengah. Beranda dapat digulir sampai **Pilihan lain**. Filter kawasan dan kategori Beranda berlaku pada Peta.
- REST API memuat 19 tempat, enam dengan koordinat yang sudah dirujuk. Peta dasar digambar dari data jalan OpenStreetMap melalui OpenFreeMap. Pilih pin, lalu buka detail dari kartu hasil.
- Profil berisi Akun, Notifikasi pengingat, Privasi & data, dan Tentang Sela. Akun demo lokal menyimpan nama dan status masuk di perangkat. Integrasi Google membutuhkan konfigurasi khusus Sela.
- **Muat ulang katalog** ada di Jelajah. Pemanggilan API yang berhasil menampilkan jumlah tempat.

Sela 1.6.0+10 dibangun sebagai `APK_HASIL/Sela_UAS_Peta_Profil_Debug.apk`. SHA-256 `692C60AAD9A789648D7C1B0C744670D2D34D3D96323E41B353B61EABFBD48565`. Analyzer bersih dan 59 tes Flutter lulus. Di Medium Phone, launcher memasang APK, Beranda digulir, filter **Gading Kasri + Kafe** menghasilkan pin TUKU yang membuka detail, akun demo bisa masuk, edit nama, dan keluar, halaman Privasi dan Tentang terbuka, pengaturan notifikasi Android terbuka, dan Jelajah memuat ulang 19 tempat.

[Beranda digulir](bukti-peta-profil/02-pilihan-lain.png) · [Peta](bukti-peta-profil/03-peta.png) · [Filter Peta](bukti-peta-profil/04-filter-peta.png) · [Profil tamu](bukti-peta-profil/05-profil-tamu.png) · [Akun demo](bukti-peta-profil/06-profil-akun-demo.png) · [Privasi](bukti-peta-profil/07-privasi.png) · [Tentang](bukti-peta-profil/08-tentang.png) · [Notifikasi Android](bukti-peta-profil/09-pengaturan-notifikasi-android.png) · [Muat ulang](bukti-peta-profil/10-jelajah-muat-ulang.png).

## Revisi portofolio · 28 November 2026

Sela 1.7.0+11 menampilkan kartu rekomendasi sejajar, judul dan jumlah bookmark di Tersimpan, peta yang menyesuaikan fokus dengan filter, dan Profil dengan kartu akun serta daftar pengaturan. Desain dicatat di [DESIGN.md](../DESIGN.md).

REST API `GET /places` memuat 69 tempat di 13 kawasan. Masing-masing memiliki 5–6 entri dengan lima titik peta sebelum kategori disaring. Tlogomas memuat Perpustakaan Pusat UMM, Fore Coffee Plaza Begawan, Paffee Coffee, CW Coffee & Eatery, dan Coffeeshop Kebon Cak Kin. Buring memuat Coworking GOR Ken Arok, KOPIBEAN, Warung 14, Cafe Jamu Tradisional Fatimah 88, dan Resto Sambat Luwe.

Label kawasan digunakan untuk penelusuran lokasi di dalam dan sekitar kawasan, termasuk koridor jalan dan alamat di kelurahan sekitar. Sumber nama dan lokasi tersedia pada setiap entri. Titik Fore mengacu pada gedung Plaza Begawan dan titik coworking Ken Arok mengacu pada GOR. Empat entri lama tetap dapat ditemukan dalam katalog sembari menunggu rujukan koordinat yang memadai. Kesesuaian belajar, harga, rating, jam buka, dan foto untuk entri tambahan ditampilkan apabila datanya tersedia. [OpenStreetMap](https://www.openstreetmap.org/copyright) · [OpenFreeMap](https://openfreemap.org/) · [Direktori Plaza Begawan](https://plazabegawan.com/direktori).

Analisis Flutter bersih dan 64 tes lulus, termasuk tata letak kartu, jumlah bookmark yang mengikuti data, dan pemilihan tempat dari pin yang berdekatan. API lokal mengembalikan lima koordinat unik di setiap kawasan. Launcher `Mulai-Sela-UAS.cmd` menggunakan `APK_HASIL/Sela_UAS_Portofolio_Debug.apk` dengan SHA-256 `151164DF16241ED960F5FC43C65BD2ACFCA266CDFA3F54A11A41627DE5399E24`.

Di Medium Phone, kartu Perpustakaan Pusat UMM dan Fore Coffee Plaza Begawan sama lebar dan tinggi. Peta menampilkan lima lokasi untuk Tlogomas dan Buring. Detail Warung 14 dapat dibuka dari pin, sedangkan Fore Coffee Plaza Begawan dapat dipilih dari penanda dengan tiga lokasi. Tersimpan menampilkan jumlah bookmark, sedangkan halaman Tentang Sela mengonfirmasi versi 1.7.0.

[Beranda Tlogomas](bukti-portofolio/01-beranda-tlogomas.png) · [Peta Tlogomas](bukti-portofolio/02-peta-tlogomas.png) · [Peta Buring](bukti-portofolio/03-peta-buring.png) · [Tersimpan](bukti-portofolio/04-tersimpan.png) · [Profil](bukti-portofolio/05-profil.png) · [Daftar tempat dari penanda](bukti-portofolio/06-peta-pilih-lokasi.png).

## Pembaruan informasi tempat · 5 Desember 2026

Sela 1.8.0+12 menampilkan deskripsi dan catatan kunjungan tersendiri pada 69 tempat. Respons REST API memuat 53 alamat, 21 jadwal, dan 8 entri dengan data biaya. Harga perkiraan mencantumkan sumber dan satuan. Informasi lokasi dan kecocokan belajar menggunakan rujukan dari pengelola, kampus, liputan, dan OpenStreetMap.

Katalog menyertakan dua foto lokasi Creative Commons dan 43 tautan foto atau galeri eksternal. Cuplikan peta memakai koordinat katalog dan atribusi OpenStreetMap. Foto atau ilustrasi versi sebelumnya disimpan bersama aset lama. Sumber foto dan lisensi tercatat di [ASSET_SOURCES.md](ASSET_SOURCES.md).

APK demo `APK_HASIL/Sela_UAS_Informasi_Tempat_Debug.apk` menggunakan SHA-256 `57ACF9B702DE3662EFC3C39F4334A41079B97667A750C2CC18FA9374D6C44F00`. Analisis Flutter bersih dan 65 tes lulus. Launcher memasang Sela 1.8.0 pada emulator Medium Phone dan REST API mengembalikan HTTP 200.

Di emulator, Kopi Handall menampilkan alamat, jadwal, estimasi biaya, peta dan tautan foto. Kopi Hamur menampilkan foto tempat yang tersimpan dalam APK. [Detail Kopi Handall](bukti-informasi-tempat/01-kopi-handall.png) · [Detail Kopi Hamur](bukti-informasi-tempat/02-kopi-hamur.png).

## Pratinjau foto lokasi · 5 Desember 2026

Sela 1.9.0+13 menampilkan foto lokasi pada kartu dan halaman detail, dengan akses ke galeri eksternal jika tersedia. Sebanyak 39 dari 69 tempat memiliki foto pada katalog. Dua foto Creative Commons disertakan secara lokal dan 37 foto dimuat dari situs sumber. Foto arsip dan foto hidangan diberi keterangan di bagian sumber.

APK demo `APK_HASIL/Sela_UAS_Foto_Tempat_Debug.apk` memiliki SHA-256 `B034E2A6D09847AE15C386323F303237DCA585579D10F425948E96197F277D43`. Analisis Flutter bersih dan 65 tes lulus. Foto Perpustakaan Pusat UMM dan Fore Plaza Begawan diperiksa pada kartu Beranda. Foto Kopi Handall dan Fore Plaza Begawan juga diperiksa pada halaman detail.

[Detail Kopi Handall](bukti-foto-asli/01-kopi-handall.png) · [Kartu Beranda Tlogomas](bukti-foto-asli/02-kartu-tlogomas.png) · [Detail Fore Plaza Begawan](bukti-foto-asli/03-fore-begawan.png).

### Lokasi yang masih membutuhkan sumber foto

| Kawasan | Tempat |
| --- | --- |
| Bakalankrajan | Coworking Bakalankrajan, kopimanehae, Warung Pondok Damai, Pecel & Soto Khas Pacitan, Pos Baca |
| Buring | Coworking GOR Ken Arok, KOPIBEAN, Warung 14, Cafe Jamu Tradisional Fatimah 88 |
| Dinoyo | Surya Cafe, Qudsi Book & Cafe |
| Gading Kasri | Tumbazz Kopi, Sebaya Coffee, Kopi Kenangan Bondowoso |
| Ijen | Cigyl and Craft, Coffee Toffee |
| Jatimulyo | FILKOM UB Library |
| Kauman | Bougenville Cafe |
| Oro-oro Dowo | Library Coffee, Teman Nongkrong Malang |
| Penanggungan | Terrace Malang, Kedai Robara, DW Coffee Shop |
| Sigura-gura | Perpustakaan Pusat ITN Malang |
| Soekarno Hatta | Nakoa, Labore Coffee Eatery, Circle Cafe & Resto |
| Tlogomas | Paffee Coffee |
| Trunojoyo | Coffee Trunojoyo, TOMORO Coffee Trunojoyo |

## Ilustrasi katalog · 5 Desember 2026

Sela 1.9.1+14 menampilkan gambar pada 69 tempat. Foto sumber lokasi tetap
menjadi gambar utama untuk 39 tempat. Tiga puluh tempat lainnya mendapat
ilustrasi berbeda sesuai jenis tempat, seperti warung lesehan, kedai jamu,
perpustakaan kampus, dan gerai kopi bawa pulang. Setiap entri memiliki
`illustrationAsset` yang dibundel dalam APK dan ditandai **Ilustrasi**
saat ditampilkan, termasuk ketika foto lokasi gagal dimuat.

REST API mengembalikan HTTP 200 dengan 69 entri dan 69 referensi aset
cadangan. Analisis Flutter bersih dan 67 tes lulus. Launcher
`Mulai-Sela-UAS.cmd` memasang `APK_HASIL/Sela_UAS_Katalog_Ilustrasi_Debug.apk`
dengan SHA-256 `6D86201441FDFADAFA4E163617A43BBAD44A746F2F4D77A3762BD3C7581ABC29`.

[Kartu Bakalankrajan](bukti-katalog-ilustrasi/01-beranda-bakalankrajan.png) ·
[Detail dengan ilustrasi](bukti-katalog-ilustrasi/02-detail-ilustrasi.png) ·
[Detail dengan foto lokasi](bukti-katalog-ilustrasi/03-detail-foto-lokasi.png).

## Arahan untuk Progres 4 · dicatat 5 Desember 2026

Sumbernya adalah transkrip percakapan Putra dengan asisten praktikum yang
dibagikan di chat setelah Progres 3.

- Tambahkan pendaftaran dan masuk akun melalui Profil. Alur akun pada versi
  sebelumnya masih berupa sesi demo.
- Tambahkan **Riwayat kunjungan** di bawah bagian akun pada Profil. Entri
  mencatat tempat yang sudah dikunjungi oleh pengguna.
- Pengunjung dapat memberi rating bintang 1–5 dan menulis ulasan berdasarkan
  pengalaman di tempat tersebut. Riwayat menampilkan rating dan ulasan pribadi
  bersama entri kunjungannya. Dinoyo disebut sebagai contoh kawasan.
- Cara mencatat kunjungan dan cara menampilkan ulasan kepada pengguna lain
  belum ditentukan dalam percakapan.
- Total ada empat sesi progres. Setelah Progres 3, tersisa Progres 4, lalu
  demo proyek ke Bu Khadijah. Asisten memperkirakan demo sekitar dua minggu
  dari sesi tersebut. Tanggal pastinya belum disebutkan.

Bagian ini mencatat arahan untuk tahap berikutnya.

## Implementasi Progres 4 · 5 Desember 2026

Sela 2.0.1+16 menerapkan tampilan putih hangat dan terakota muda pada
Beranda, Jelajah, Tersimpan, Pengingat, Peta, Detail, serta Profil. Beranda
menampilkan dua kartu unggulan dengan kawasan, nama, dan skor rating. Di
bawahnya ada tiga baris **Pilihan lainnya**. Dalam tampilan tanpa filter,
urutannya mengikuti pratinjau yang disetujui. Detail tempat tetap memuat
sumber rating, informasi harga apabila tersedia, fasilitas, dan informasi
lain dari katalog.

REST API lokal pada port 8733 menerima pendaftaran, masuk, keluar, dan
perubahan nama profil. SQLite menyimpan sesi dan riwayat per akun. Pengguna
mencatat **Sudah berkunjung** dari detail, kemudian mengisi atau mengubah
rating 1–5 dan ulasan melalui **Profil → Riwayat kunjungan**. Akun demo
menyertakan dua kunjungan dan satu ulasan contoh.

Analisis Flutter bersih dan 67 tes lulus. Pengujian API dengan database
uji memeriksa pendaftaran, masuk, keluar, validasi, pemisahan riwayat akun,
dan penyimpanan setelah server dimulai ulang. Uji pada Medium Phone
memeriksa navigasi, akun demo, rating dan ulasan yang muncul di riwayat,
pencatatan kunjungan dari detail, serta pemilih tanggal dan jam pengingat.

`Mulai-Sela-UAS.cmd` memasang `APK_HASIL/Sela_UAS_Progres_4_Debug.apk`
dengan SHA-256 `7593AEC3DB5BC8684D4C8B3E53185BF56569015CFD50EC466B86DC3D4EE0386C`.

[Beranda final](bukti-progres-4/01-beranda.png) ·
[Peta](bukti-progres-4/06-peta.png) ·
[Profil dan riwayat](bukti-progres-4/09-profil-dan-riwayat.png) ·
[Ulasan tersimpan](bukti-progres-4/11-ulasan-tersimpan.png) ·
[Kunjungan baru](bukti-progres-4/14-kunjungan-baru.png).

## Gulir katalog lengkap pada Beranda · 9 Desember 2026

Sela 2.0.2+17 menampilkan dua kartu unggulan diikuti seluruh hasil yang
sesuai pada **Pilihan lainnya**. Pada pilihan **Malang** tanpa pencarian
atau kategori aktif, Beranda dapat digulir melalui 69 tempat dari REST API.
Tiga pilihan pertama tetap mengikuti susunan pratinjau yang disetujui.

Analisis Flutter bersih dan 68 tes lulus. Launcher memilih APK
`APK_HASIL/Sela_UAS_Progres_4_Katalog_Penuh_Debug.apk` dengan SHA-256
`14B23F8D2EE4F161012FEFED6FFD7D34A65B19C21E1DB691BB3F2139F7C3A26B`.
Medium Phone menampilkan 69 dari 69 tempat saat Beranda digulir hingga
akhir. [Bukti akhir daftar Beranda](bukti-progres-4/16-beranda-scroll-katalog.png).

## Catatan sesi Progres 4 dan pengumpulan UAS · dicatat 10 Desember 2026

Sumber: rekaman percakapan yang dibagikan Putra pada 10 Desember 2026.
Asisten praktikum menyebut Progres 4 sebagai sesi progres terakhir dan
mengingatkan untuk mengisi form Monitoring Progres. Berkas UAS disatukan
di repositori praktikum yang sama. Laporan disiapkan bersama folder UAS,
dan tautan GitHub dicantumkan pada halaman terakhir laporan.
