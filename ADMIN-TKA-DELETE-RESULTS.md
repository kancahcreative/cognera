# Admin: Hapus Hasil Peserta Token TKA

Tambahan pada panel **Akses Tryout TKA → Hasil peserta token**: tombol **Hapus** pada setiap baris.

Sebelum penghapusan, admin diminta konfirmasi. RPC `admin_delete_tka_token_attempt` memverifikasi bahwa pengguna aktif tercatat pada `public.admins.user_id`, menghapus `irt_ability_estimates` yang terkait, lalu menghapus satu baris `tka_token_attempts`. Riwayat pemakaian token tidak dikurangi atau direset.

## Aktivasi

Jalankan migration `supabase/migrations/20261214_admin_delete_tka_token_attempt.sql` di Supabase SQL Editor setelah deploy file aplikasi. Fungsi hanya dapat dieksekusi oleh pengguna terautentikasi yang terdaftar di tabel `admins`.
