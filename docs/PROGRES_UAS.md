# Progres UAS Mobile Programming Practicum

**Sela, Panduan Tempat Belajar**
Muhammad Rizqullah Saputra · 240605110102 · Kelas E
19 November 2026

## Perubahan dari UTS ke UAS

| Aspek | UTS | Progres UAS |
| --- | --- | --- |
| Halaman | Beranda, Daftar Tempat, Detail Tempat | Ditambah Tempat Tersimpan dan formulir Tambah/Edit Tempat Pribadi |
| Sumber data | Delapan tempat fiktif dari JSON bawaan | Data contoh dipertahankan sebagai katalog awal. Pengguna dapat menambah dan mengubah tempat pribadi. Data tersimpan di perangkat Android dan langsung masuk ke daftar, pencarian, dan filter. |
| Informasi tempat | Jam buka, kisaran biaya, suasana, dan fasilitas pada katalog contoh | Pengguna dapat mengisi nama, area, jam buka, perkiraan biaya, kebutuhan belajar, fasilitas, dan catatan untuk tempat pribadi. |
| Fitur | Rekomendasi, pencarian, dan filter | Simpan atau keluarkan tempat dari halaman detail dan buka kembali dari Tempat Tersimpan. |
| Notifikasi | Belum ada | Pengguna dapat menjadwalkan, mengubah, dan membatalkan pengingat belajar satu kali per tempat. Android memerlukan izin notifikasi. |

## Alur demo

1. Dari beranda, buka **Daftar**, lalu ketuk ikon **Tambah tempat pribadi**. Masukkan nama, area, perkiraan biaya, dan informasi lain yang ingin ditunjukkan.
2. Cari nama yang baru dimasukkan. Buka detail dan ubah jam buka melalui ikon **Edit tempat pribadi**. Perlihatkan jam yang berubah pada detail.
3. Ketuk ikon **Simpan tempat** pada detail. Kembali ke beranda dan buka ikon **Tempat tersimpan**.
4. Pilih **Atur pengingat**, lalu tentukan tanggal dan jam. Izinkan notifikasi Android jika diminta. Perlihatkan jadwal pada halaman Tempat Tersimpan.
5. Gunakan menu pada jadwal untuk menunjukkan opsi **Ubah jadwal** dan **Batalkan pengingat**.

Android dapat menunda alarm sesuai kebijakan daya perangkat. Jadwal menggunakan waktu lokal perangkat. [Dokumentasi penjadwalan alarm Android](https://developer.android.com/develop/background-work/services/alarms).

## Penjelasan kode singkat

`PlaceRepository` membaca katalog contoh. `StudyPlanner` menggabungkan tempat pribadi dengan katalog itu dan menyediakan daftar simpanan serta jadwal ke halaman Flutter. Di Android, `MainActivity` menangani panggilan Flutter melalui `MethodChannel`. `StudyReminderReceiver` menerima alarm dari Android dan menampilkan notifikasi.

Tempat bawaan adalah data contoh. Tempat pribadi disimpan pada perangkat Android. Pengembangan tahap ini menggunakan penyimpanan lokal. Pilihan sinkronisasi Firestore dan fitur lokasi GPS masih terbuka untuk tahap selanjutnya.

## Hasil pemeriksaan

- `flutter analyze` selesai tanpa temuan. Seluruh 47 tes Flutter lulus, termasuk penyimpanan dan pengeluaran tempat dari simpanan, pencarian tempat pribadi, perubahan jam buka, serta regresi alur UTS.
- APK debug 1.1.0+2 berhasil dibangun, dipasang, dan dibuka pada emulator Medium Phone, Android 17/API 37. APK demo ada di `APK_HASIL/Sela_UAS_Progress_Debug.apk`. SHA-256 `F49AAA323C9DA9A55C1C6BB24F80EF14F60623539495FDFA72BD5E414FDC1E18`.
- Entri uji **Contoh Ruang Uji** menambah katalog dari delapan menjadi sembilan tempat. Kata kunci **Ruang Uji** menghasilkan satu hasil. Jam pada detail berubah dari 09.00–17.00 menjadi 10.00–18.00 setelah diedit.
- Setelah proses aplikasi dihentikan dan dibuka ulang, jam yang diedit dan tempat tersimpan masih dapat dibuka. Mengeluarkan tempat terakhir dari simpanan memunculkan keadaan kosong.
- Android menampilkan dialog izin saat jadwal pertama dibuat. Pengingat untuk Perpustakaan Cahaya Tlogomas pada 19 November pukul 15.53 WIB muncul pada panel notifikasi sistem dengan judul **Waktunya belajar**. Pada skenario kedua, tanggal diubah menjadi 20 November dan jadwal kemudian berhasil dibatalkan.
- Identitas visual melanjutkan Sela UTS dengan Newsreader, Inter, krem hangat, dan hijau tua. Jadwal dibaca sebagai baris tanggal dan jam. Tempat pribadi menggunakan penanda lokasi pada kartu, dan detailnya langsung menampilkan metadata karena pengguna tidak memasok foto. Catatan data contoh muncul saat katalog bawaan ditampilkan. Kontras warna teks pada pasangan palet yang diperiksa berada di kisaran 4,97:1–15,16:1. Pemeriksaan tampilan mencakup layar emulator dan tes Flutter beresolusi 320 serta 1.024 piksel logis pada halaman yang diuji.
- Bukti aktual tersedia untuk [beranda](bukti/01-beranda.png), [simpanan kosong](bukti/02-simpanan-kosong.png), [pengingat terjadwal](bukti/03-pengingat-terjadwal.png), [formulir](bukti/04-form-tempat.png), [hasil pencarian](bukti/05-katalog-dinamis.png), [notifikasi sistem](bukti/06-notifikasi-android.png), dan [detail setelah diedit](bukti/07-detail-setelah-edit.png). Pengujian perangkat fisik dan pembaca layar belum dilakukan.
