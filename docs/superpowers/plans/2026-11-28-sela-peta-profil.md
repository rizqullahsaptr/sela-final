# Rencana implementasi Sela Peta dan Profil

**Spesifikasi** Bagian Navigasi Peta dan Profil di DESIGN.md.

1. Tambah koordinat opsional pada model dan enam entri REST API. Gunakan aset geometri dari preview OSM dan proyeksi yang sama untuk data baru. Uji filter Beranda ke Peta, dan detail dari pin.
2. Gunakan slot kelima untuk Peta dan navigasikan ikon kanan atas ke Profil. Pindahkan kontrol muat ulang dan status dari Profil ke Jelajah. Uji keberhasilan dan HTTP 503.
3. Buat Profil dengan sesi demo lokal, edit nama, keluar, pintasan notifikasi Android, Privasi & data, serta Tentang Sela. Uji keadaan tamu, masuk, ubah profil, keluar, dan pembacaan izin Android.
4. Jalankan formatter, analyzer, tes Flutter, dan pemeriksaan REST. Bangun APK demo baru tanpa menimpa build lama. Pasang lewat launcher dan cek Beranda, Peta, Profil, serta pengaturan notifikasi di Medium Phone.
