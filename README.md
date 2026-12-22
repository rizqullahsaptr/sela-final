# Sela

**Aplikasi Android untuk mencari tempat belajar di Malang** · Versi 2.0.12+27

Mau belajar sendiri atau diskusi kelompok? Pilih kawasan dan kegiatan, bandingkan fasilitas, lalu atur pengingat langsung dari halaman tempat pilihanmu.

<picture>
  <source media="(max-width: 600px)" srcset="docs/screens/sela-phone.jpg">
  <img width="100%" src="docs/screens/sela-showcase.jpg" alt="Sela di Android. Beranda, detail EJSC Co-Working Space, dan kalender pengingat belajar.">
</picture>

**Lihat layar asli**

[Beranda](docs/bukti-progres-4/15-beranda-siap-demo.png) · [Detail](docs/bukti-progres-4/12-detail.png) · [Pengingat](docs/bukti-progres-4/13-pemilih-jadwal.png)

## Coba satu sesi belajar

1. Di **Beranda**, pilih kawasan atau cari tempat lewat **Jelajah**. Gunakan filter **Nugas mandiri** atau **Diskusi kelompok**.
2. Buka **Peta** untuk membandingkan lokasi. Ketuk tempat pilihanmu untuk melihat fasilitas, catatan kunjungan, serta biaya dan jam buka jika tersedia.
3. Simpan tempat dengan ikon penanda. Di halaman detail, pilih **Atur pengingat**, tentukan tanggal dan jam mendatang, lalu izinkan notifikasi Android.
4. Setelah berkunjung, pilih **Sudah berkunjung**. Buka **Profil → Riwayat kunjungan** untuk menulis atau mengedit ulasan.

Untuk mencoba fitur akun tanpa mendaftar, buka **Profil → Masuk → Coba akun demo**. Riwayat dan ulasan awal pada akun ini berisi data contoh.

## Menjalankan aplikasi

Siapkan Flutter dengan Dart yang memenuhi `^3.13.1`, Node.js 24, serta Android SDK dan emulator Android yang sudah aktif. Petunjuk ini memakai mode debug.

**1. Unduh proyek dan pasang dependensi Flutter.**

```sh
git clone https://github.com/rizqullahsaptr/sela-final.git
cd sela-final
flutter pub get
```

**2. Jalankan API di terminal pertama.**

```sh
node api/server.mjs --progress4
```

Biarkan terminal ini terbuka. Buka [katalog lokal](http://127.0.0.1:8733/places) dari komputer. Respons JSON berisi array `places`. Opsi `--progress4` mengaktifkan rute akun dan memilih port 8733.

**3. Buka terminal kedua di folder `sela-final`.**

```sh
flutter devices
flutter run
```

Pilih emulator Android jika ada beberapa perangkat. Dalam mode debug, [lib/main.dart](lib/main.dart) memakai `http://10.0.2.2:8733` agar emulator bisa menjangkau API di komputer.

<details>
<summary>Jika katalog tidak muncul atau pengingat tidak berbunyi</summary>

- Pastikan API berjalan dengan `--progress4`. Tanpa opsi ini, port bawaan berubah menjadi 8732 dan rute akun tidak aktif.
- Untuk HP Android yang terhubung lewat USB debugging, jalankan `adb reverse tcp:8733 tcp:8733`, lalu `flutter run --dart-define=SELA_API_BASE_URL=http://127.0.0.1:8733` dengan HP sebagai target.
- Pilih waktu yang belum lewat dan periksa izin notifikasi Sela. Pengingat lokal hanya tersedia di Android.

</details>

## Arsitektur dan data

- [**Antarmuka Flutter**](lib/pages/) menampilkan katalog, peta, detail tempat, dan profil.
- [**PlaceRepository**](lib/data/place_repository.dart) mengambil katalog dari API. Jika URL API tidak dikonfigurasi, aplikasi membaca aset bawaan.
- [**Server Node.js**](api/server.mjs) melayani permintaan `GET /places` dari katalog JSON dan meneruskan permintaan akun.
- [**Modul akun**](api/accounts.mjs) menyimpan akun, sesi, riwayat kunjungan, dan ulasan di SQLite pada komputer yang menjalankan API.
- [**StudyPlanner**](lib/data/study_planner.dart) mengelola tempat pribadi, daftar tersimpan, dan pengingat di perangkat.

**Cakupan katalog.** Versi ini memuat 69 tempat di 13 kawasan. Rating dan jumlah ulasan mengikuti tanggal pencatatan sumber. Periksa kembali jam buka dan biaya sebelum berangkat. [Audit pin dan rating](docs/AUDIT_PIN_DAN_RATING.md) · [Sumber foto dan ilustrasi](docs/ASSET_SOURCES.md)

**Tempat pribadi.** Di **Jelajah → Tambah tempat pribadi**, pengguna dapat mencari foto dari Wikimedia Commons. Jika tidak ada hasil yang sesuai, aplikasi memakai ilustrasi berdasarkan jenis tempat.

## Pengujian

```sh
flutter test
```

[Paket pengujian](test/) mencakup pembacaan katalog, peta, daftar tersimpan, dan tata letak layar sempit. Untuk memeriksa notifikasi di Android, jadwalkan pengingat beberapa menit ke depan lalu pindahkan aplikasi ke latar belakang.

## Tentang proyek

Dikembangkan oleh [Muhammad Rizqullah Saputra](https://github.com/rizqullahsaptr) untuk Praktikum Mobile Programming. [Versi awal](https://github.com/rizqullahsaptr/sela-final/tree/f758d051b1f22bde10913eedf796b3fc2b2c2a35) · [Catatan pengembangan](docs/PROGRES_UAS.md) · [Repositori praktikum](https://github.com/rizqullahsaptr/Mobile-Programming-Practicum)
