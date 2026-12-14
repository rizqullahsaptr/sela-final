# Sumber Aset — Sela

Katalog publik UAS di `api/places.json` memuat tempat nyata, foto dari
sumber lokasi, dan gambar perwakilan sesuai jenis tempat. Data contoh UTS di
`assets/data/places.json` memakai foto ilustrasi yang dibundel secara lokal.

## Font

| Keluarga | Berkas | Sumber | Lisensi |
|---|---|---|---|
| Newsreader | `assets/fonts/Newsreader.ttf` | Google Fonts (`google/fonts`, berkas variabel `Newsreader[opsz,wght].ttf`) | SIL Open Font License 1.1 |
| Inter | `assets/fonts/Inter.ttf` | Google Fonts (`google/fonts`, berkas variabel `Inter[opsz,wght].ttf`) | SIL Open Font License 1.1 |
| Varela Round | `assets/fonts/VarelaRound.ttf` | [Google Fonts](https://github.com/google/fonts/tree/main/ofl/varelaround) | SIL Open Font License 1.1 |
| Nunito Sans | `assets/fonts/NunitoSans.ttf` | [Google Fonts](https://github.com/google/fonts/tree/main/ofl/nunitosans) | SIL Open Font License 1.1 |

Font aktif disertakan sebagai berkas agar aplikasi tidak mengunduh font saat
dijalankan. Lisensi OFL mengizinkan penyertaan dalam aplikasi, termasuk
penggunaan komersial, dengan syarat berkas lisensi tidak diubah dan nama
cadangan font tidak dipakai untuk versi modifikasi.

## Foto

Foto Wikimedia untuk data contoh dipotong tengah ke rasio 3:2 pada
1200 × 800 piksel, dan disimpan sebagai JPEG. Pemetaan berkas ke tempat pada
data fiktif hanya bertujuan ilustrasi.

| Berkas | Digunakan untuk | Judul sumber | Pemilik | Lisensi |
|---|---|---|---|---|
| `reading_room.jpg` | Ruang Baca Arunika | Graz University-Library reading-room | Dr. Marcus Gossler | CC BY-SA 3.0 |
| `cafe_window.jpg` | Kopi Teduh Sigura-gura | Café Kiasma tables and chairs designed by Steven Holl, 1998 | Nana Hietanen | CC BY 2.0 |
| `library_nook.jpg` | Pojok Literasi Dinoyo | Library interior with wooden tables and chairs in a reading space | Shixart1985 | CC BY 2.0 |
| `coworking_group.jpg` | Studio Kolaborasi Soekarno | Conectando editathon at University of Edinburgh library | Stinglehammer | CC BY-SA 4.0 |
| `computer_hall.jpg` | Aula Komputer Merjosari | Edinburgh University Library Computers | This is Edinburgh (edinburgh.org) | CC BY 2.0 |
| `window_lounge.jpg` | Teras Baca Ijen | Edinburgh University Library Cafe | Learning Space Toolkit | CC BY-SA 2.0 |
| `coworking_light.jpg` | Ruang Kerja Bersama Klojen | COWORKING desk overview | Vitaowen | CC BY-SA 4.0 |
| `sunlit_library.jpg` | Perpustakaan Cahaya Tlogomas | Vassar Library Study Area | Sabatheus (Jim Mills) | CC BY-SA 4.0 |
| `sela-banner.webp` | Banner beranda Sela UAS | Vassar Library Study Area, dikonversi dan diperkecil untuk banner | Sabatheus (Jim Mills) | CC BY-SA 4.0 |

Nama pemilik dan tautan halaman berkas tercatat pada tabel di bawah ini agar
atribusi dapat dilengkapi saat laporan disusun.

| Berkas | Halaman sumber |
|---|---|
| `reading_room.jpg` | https://commons.wikimedia.org/wiki/File:Graz_University-Library_reading-room.jpg |
| `cafe_window.jpg` | https://commons.wikimedia.org/wiki/File:Caf%C3%A9_Kiasma_tables_and_chairs_designed_by_Steven_Holl,_1998.jpg |
| `library_nook.jpg` | https://commons.wikimedia.org/wiki/File:Library_interior_with_wooden_tables_and_chairs_in_a_reading_space.jpg |
| `coworking_group.jpg` | https://commons.wikimedia.org/wiki/File:Conectando_editathon_at_University_of_Edinburgh_library.jpg |
| `computer_hall.jpg` | https://commons.wikimedia.org/wiki/File:Edinburgh_University_Library_Computers_(21572874396).jpg |
| `window_lounge.jpg` | https://commons.wikimedia.org/wiki/File:Edinburgh_University_Library_Cafe_(7139329703).jpg |
| `coworking_light.jpg` | https://commons.wikimedia.org/wiki/File:COWORKING_desk_overview.JPG |
| `sunlit_library.jpg` | https://commons.wikimedia.org/wiki/File:Vassar_Library_Study_Area.jpg |

Catatan lisensi:

- CC BY 2.0, CC BY-SA 2.0, CC BY-SA 3.0, dan CC BY-SA 4.0 mewajibkan
  atribusi; varian SA juga mewajibkan karya turunan memakai lisensi yang sama.
  Pemotongan gambar di sini adalah karya turunan, sehingga atribusi dan lisensi
  dicantumkan pada dokumen ini.
- Untuk laporan dan publikasi repository, cantumkan tabel atribusi di atas pada
  lampiran agar syarat lisensi terpenuhi.
- Nama dan foto pada tabel aset contoh di atas digunakan untuk data UTS.
  Katalog UAS mencantumkan sumber serta penanda foto atau ilustrasi per tempat.

### Foto katalog revisi 5 Desember 2026

| Aset | Foto | Pemilik | Lisensi |
|---|---|---|---|
| `assets/images/catalog/hamur-kayutangan.webp` | [Area dalam Kopi Hamur Mbah Ndut Kayutangan](https://commons.wikimedia.org/w/index.php?curid=158743398) | Annidafattiya | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| `assets/images/catalog/uin-area-layanan.webp` | [Area layanan Perpustakaan Pusat UIN Malang](https://commons.wikimedia.org/w/index.php?curid=128894941) | Wikimedia Indonesia | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) |

Kedua foto diperkecil dan dikonversi ke WebP. Tautan galeri menampilkan foto pada situs sumber. Empat entri yang masih menunggu koordinat tetap memakai alamat dan tautan yang tersedia.

Mulai versi 1.9.0, foto daring menggunakan `photoImageUrl` dan keterangan sumber `imageCredit` di katalog REST. `photoPageUrl` mengarah ke halaman sumber atau galeri. Dua aset Creative Commons di atas tetap tersedia secara lokal. Cuplikan peta sudah dipindahkan dari area foto, sedangkan titik koordinat tetap tampil di tab Peta.

### Ilustrasi katalog

Versi 1.9.1 menyertakan `illustrationAsset` untuk 69 entri publik. Sela
menampilkan ilustrasi lokal selama foto daring dimuat, saat foto itu gagal
dimuat, atau saat sumber foto lokasi belum tersedia. Kartu dan halaman
detail menandai gambar tersebut dengan label **Ilustrasi**.

Aset `illustration-*.webp` merupakan visual sintetis yang dibuat untuk Sela
dan memperlihatkan suasana umum sesuai jenis tempat. Aset lokal lain
memakai ilustrasi katalog versi sebelumnya atau foto berlisensi pada tabel
Wikimedia di atas. `cafe_window.jpg` juga dipakai untuk Circle Cafe & Resto
dan `window_lounge.jpg` untuk Paffee Coffee sebagai ilustrasi suasana.

## Peta tempat belajar

`assets/images/malang_basemap.webp` dirender dari salinan ubin vektor OpenFreeMap versi `20261122_124456_pt`, zoom 12. Ruas jalan dan sungai memakai data © OpenStreetMap contributors dengan lisensi ODbL. Aset Web Mercator beresolusi 1440 × 1084 piksel dengan batas barat 112,527° BT, timur 112,735° BT, utara 7,900° LS, dan selatan 8,055° LS. Label membantu orientasi kawasan. Pin mengambil koordinat dari katalog REST dengan sumber yang tercantum pada data tempat.

[OpenStreetMap dan lisensi](https://www.openstreetmap.org/copyright) · [OpenFreeMap](https://openfreemap.org/) · [OpenMapTiles](https://openmaptiles.org/).
