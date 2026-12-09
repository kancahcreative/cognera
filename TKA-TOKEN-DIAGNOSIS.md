# Pemeriksaan perbaikan token TKA

Patch frontend memperjelas error RPC verifikasi token dan pemeriksaan daftar token admin. Setelah token dibuat, halaman admin mencoba membaca ulang token yang sama. Jika token tidak dapat dibaca, panel menampilkan peringatan policy SELECT/migration alih-alih memberi kesan bahwa token sudah tampil normal.

## Hal yang masih wajib di backend

Dokumentasi `TRYOUT-TKA-TOKEN-SETUP.md` menyebut tiga migration berikut, tetapi ketiga file SQL tersebut tidak ikut tersedia dalam ZIP sumber yang diterima:

1. `supabase/migrations/20261208_tka_token_access.sql`
2. `supabase/migrations/20261208_tka_token_flow_patch.sql`
3. `supabase/migrations/20261208160000_tka_token_4char_admin_persistence.sql`

Karena isi SQL aslinya tidak ada, patch ini tidak membuat migration pengganti dengan menebak struktur database. Backend Supabase harus memiliki tabel `tka_access_tokens`, `tka_token_attempts`, kolom `token_code`, serta RPC `admin_create_tka_token`, `validate_tka_token`, `start_tka_token_attempt`, dan `submit_tka_token_attempt` sesuai dokumentasi setup. Akun admin juga harus lolos policy admin.

## Uji setelah deploy

1. Deploy `app.html` dan `admin.html` dari paket ini.
2. Buka Admin → Token TKA, buat token, lalu perhatikan peringatan pemeriksaan baca ulang.
3. Refresh halaman admin. Token harus tetap muncul di tabel.
4. Gunakan token untuk tryout TKA yang dipasangkan. Jika gagal, pesan sekarang menampilkan error backend sebenarnya, termasuk kode PostgREST bila tersedia.
5. Pastikan token hanya menambah `used_count` saat peserta berhasil memulai attempt, bukan saat validasi awal.

**Catatan:** perubahan frontend ini membantu menemukan jalur error, tetapi tidak menerapkan migration ke project Supabase live. Jangan menyatakan sistem sudah berfungsi sebelum tes database dan tes peserta berhasil.
