# Cognera Update: Posisi Ilustrasi dan Hapus Tryout

## Perubahan
- `app.html`: gambar/ilustrasi pada halaman pengerjaan tryout sekarang dirender sebelum passage dan teks pertanyaan. Beberapa gambar dalam `image_urls` tetap didukung; fallback `image_url` tetap dipakai.
- `admin.html`: menambahkan tombol **Hapus** pada bagian Admin > Tryout.
- Penghapusan meminta konfirmasi, memeriksa relasi ke `tka_access_tokens`, `tka_token_attempts`, dan `tryout_social_proofs`, serta menolak penghapusan jika masih ada referensi tersebut agar token/riwayat/bukti tidak ikut rusak.
- Jika tidak ada referensi terlindungi, soal terkait dihapus kemudian record tryout dihapus. Riwayat hasil peserta di `user_data` tidak dihapus oleh kode ini.

## Pengujian yang dilakukan
- `node --check` pada JavaScript inline `app.html`: lulus.
- `node --check` pada JavaScript inline `admin.html`: lulus.
- Pemeriksaan integritas ZIP: dijalankan setelah pengemasan.

## Belum diuji
- Pengujian visual langsung pada browser desktop/tablet/mobile.
- Pengujian delete pada Supabase nyata dengan role admin dan data relasional aktual.
- Jika policy SELECT/DELETE di Supabase menolak operasi, UI akan menampilkan error; tidak ada perubahan policy atau schema dalam update ini.
