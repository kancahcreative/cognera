# Cognera: Layout Gambar & Hapus Tryout

## Layout pengerjaan
- Gambar/ilustrasi soal ditampilkan sebelum teks pertanyaan.
- Grid navigasi soal tetap menggunakan aturan layout responsif sebelumnya.

## Hapus permanen tryout
- Tombol Hapus meminta konfirmasi dua kali dan memanggil RPC `admin_delete_tryout_completely`.
- RPC memverifikasi bahwa pengguna terautentikasi terdaftar pada `public.admins`.
- Dalam satu transaksi, RPC menghapus riwayat token TKA, hasil di tabel `attempts`, hasil lama pada `user_data.data->attempts`, token TKA, bukti peserta, soal, lalu data tryout. Jika operasi database gagal, transaksi dibatalkan seluruhnya.
- Setelah penghapusan database berhasil, aplikasi mencoba menghapus file gambar dari bucket `community-media` dan file bukti dari bucket `tryout-proofs`. Jika policy Storage menolak penghapusan, aplikasi menampilkan peringatan agar policy DELETE Storage diperiksa.
- Migration `supabase/migrations/20261210_admin_delete_tryout_completely.sql` wajib diterapkan pada Supabase project sebelum tombol digunakan.

## Verifikasi
- Pemeriksaan sintaks JavaScript dilakukan setelah perubahan.
- RPC dan penghapusan data belum dapat diuji terhadap Supabase pengguna; terapkan migration di staging lalu uji dengan tryout dummy terlebih dahulu.


## Update durasi TKA SDN 01 GONDANG
- Durasi pada tampilan dan timer peserta di frontend dipatok menjadi 75 menit untuk tryout dengan judul yang cocok dengan `TKA SDN 01 GONDANG`.
- Jalankan SQL `supabase/migrations/20261210_set_tka_sdn01_gondang_duration_75_minutes.sql` di Supabase SQL Editor agar nilai `public.tryouts.minutes` juga menjadi 75 dan durasi dari backend konsisten.
