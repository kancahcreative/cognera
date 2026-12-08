# Cognera Tryout TKA dengan Token

## Yang ditambahkan
- Halaman peserta tanpa login: `app.html#/tka` dan tombol dari daftar Tryout.
- Input nama, sekolah, dan token bersama; tidak mensyaratkan Premium.
- Menu Admin **Token TKA** untuk membuat token, menentukan tryout, batas pemakaian, dan waktu kedaluwarsa.
- Token divalidasi dengan hash SHA-256; pada revisi 4 karakter, kode juga disimpan agar dapat dilihat kembali oleh admin yang berwenang.
- Rekap peserta dan hasil di Admin, termasuk ekspor CSV.
- Validasi token, batas penggunaan, periode tryout, dan pengumpulan jawaban dilakukan melalui fungsi PostgreSQL `SECURITY DEFINER`; jawaban benar tidak dikirim ke browser peserta.
- Formulir pemulihan password admin melalui Supabase Auth.

## Instalasi database wajib
1. Buka Supabase project yang dipakai Cognera.
2. Masuk ke **SQL Editor**.
3. Jalankan isi `supabase/migrations/20261208_tka_token_access.sql`.
4. Pastikan akun admin terdaftar pada tabel `public.admins` dengan `user_id` yang sama dengan ID akun di **Authentication → Users**.
5. Pastikan tryout tujuan aktif dan memiliki soal aktif dengan `questions.tryout_id` mengarah ke `tryouts.id`, serta `questions.kind = 'tryout'`.

## Cara menggunakan
1. Deploy file `admin.html` dan `app.html` bersama aset Cognera seperti biasa.
2. Masuk ke `admin.html`, buka **Tryout**. Buat tryout baru atau gunakan tryout yang sudah ada; hubungkan soal di Bank Soal / Kelola Soal.
3. Buka **Token TKA → Buat token**, pilih tryout, isi batas pemakaian, dan (opsional) tanggal kedaluwarsa.
4. Salin token saat modal sukses muncul. Pada revisi 4 karakter, token juga tetap tersedia di daftar admin setelah halaman dimuat ulang.
5. Peserta membuka `app.html#/tka`, mengisi nama, sekolah, dan token.
6. Rekap pengerjaan terlihat pada menu **Token TKA** di admin.

## Pemulihan password admin
- Buka `admin.html`, isi email akun admin, lalu klik **Lupa kata sandi?**.
- Buka tautan dari email dan atur password baru.
- Di Supabase **Authentication → URL Configuration**, pastikan URL halaman admin yang dideploy diizinkan sebagai Redirect URL, misalnya `https://DOMAIN-COGNERA/admin.html`.
- Reset password tidak mengubah daftar `admins` dan tidak membuat akun admin baru. Jika akun tidak tercatat di tabel `admins`, login tetap ditolak.

## Catatan keamanan dan keterbatasan
- Jalankan migrasi SQL sebelum merilis HTML. Tanpa migrasi, RPC belum tersedia dan fitur token akan gagal.
- Tidak ada service-role key di browser; fungsi admin memeriksa `auth.uid()` terhadap `public.admins`.
- Batas penggunaan dihitung ketika sesi dimulai. Sesi yang ditinggalkan tetap menghabiskan satu penggunaan token.
- Skor otomatis ini cocok untuk soal pilihan ganda dengan `answer` berupa indeks opsi (mulai dari 0) atau `correct_answer` berupa huruf A–E. Soal esai/isian dan model penilaian khusus belum didukung dalam alur token ini.
- Migrasi ditulis berdasarkan struktur `tryouts` dan `questions` yang dipakai oleh HTML project ini. Uji pada project Supabase staging terlebih dahulu, lalu cek hasil SQL Editor dan browser console sebelum produksi.
- Password asli tidak dapat dipulihkan atau dibaca; gunakan reset Supabase Auth.

## Patch flow TKA 2 tahap

Jalankan migration `supabase/migrations/20261208_tka_token_flow_patch.sql` setelah migration TKA dasar. Patch ini menambahkan validasi token tanpa membuat attempt, membatasi token hanya untuk tryout jalur `tka`, memperketat fungsi start, dan memperbaiki perhitungan jawaban berdasarkan `questions.answer`/`correct_answer`.

Flow peserta:
1. Buka tab TKA pada daftar Tryout.
2. Pilih tryout TKA.
3. Masukkan token saja.
4. Setelah token valid, isi nama dan sekolah.
5. Klik Mulai tryout.
6. Kerjakan soal dan submit.

Tryout TKA dibuat dari menu Admin > Tryout dengan Jalur = TKA. Token dibuat dari Admin > Token TKA dan hanya dapat dipasangkan dengan tryout jalur TKA.


## Revisi token 4 karakter dan daftar token admin

Migration tambahan: `supabase/migrations/20261208160000_tka_token_4char_admin_persistence.sql`.

Jalankan migration ini **setelah** dua migration TKA yang sudah ada:
1. `20261208_tka_token_access.sql`
2. `20261208_tka_token_flow_patch.sql`
3. `20261208160000_tka_token_4char_admin_persistence.sql`

Migration tambahan ini:
- Menambahkan `token_code` untuk menyimpan kode token empat karakter agar admin dapat melihat dan menyalinnya kembali.
- Mempertahankan `token_hash` untuk proses pencocokan token di RPC.
- Menggunakan alfabet `ABCDEFGHJKLMNPQRSTUVWXYZ23456789` (huruf kapital dan angka; karakter yang mudah tertukar seperti I, O, 0, dan 1 tidak digunakan).
- Membatasi kode token unik melalui indeks unik parsial.
- Mengubah `admin_create_tka_token` agar hanya menerima empat karakter dan hanya membuat token untuk tryout aktif dengan `jalur = 'tka'`.
- Menyediakan `validate_tka_token(p_token, p_tryout_id)` yang hanya memvalidasi dan tidak membuat attempt atau mengurangi kuota.
- Memastikan `start_tka_token_attempt` memvalidasi ulang token, mengunci baris token, membuat attempt dengan status `in_progress`, lalu menambah kuota dalam transaksi yang sama.
- Mengirim perintah refresh schema cache PostgREST.

### Catatan token yang sudah ada

Kode token lama yang hanya tersimpan sebagai `token_hash` tidak dapat dipulihkan. Migration tidak mengarang atau mengubah token lama; `token_code` untuk baris lama akan bernilai `NULL`. Panel admin akan menandainya sebagai **Tidak tersedia**. Jika token lama masih dibutuhkan untuk dibagikan, buat token pengganti dan distribusikan kode baru.

### Keamanan dan batasan

- `token_code` hanya dapat dibaca oleh role `authenticated` yang lolos policy admin pada tabel `tka_access_tokens`. Tidak ada grant baca tabel token untuk `anon`.
- RPC validasi publik hanya mengembalikan status dan metadata tryout; tidak mengembalikan kode token atau hash.
- Pemakaian token dihitung saat RPC start berhasil, bukan saat validasi awal.
- Penguncian baris token mencegah dua start bersamaan melewati kuota terakhir.
- Token empat karakter memiliki ruang kombinasi terbatas. Project ini belum memiliki rate limiting backend khusus untuk percobaan validasi; sebelum dipakai luas/produksi, tambahkan pembatasan percobaan pada backend tepercaya (misalnya Edge Function/API gateway) dan monitoring penyalahgunaan. Jangan menganggap validasi frontend sebagai mitigasi brute force.

### Deploy dan pengujian manual

1. Backup database dan terapkan tiga migration di atas pada staging terlebih dahulu.
2. Pastikan akun admin sudah tercatat pada `public.admins`.
3. Pastikan tryout aktif memiliki `jalur = 'tka'` dan soal aktif dengan `kind = 'tryout'`.
4. Deploy `app.html` dan `admin.html` hasil revisi.
5. Di Admin → Token TKA, buat token. Kode akan tampil dengan label visual `CGNR` di sebelah kiri, tetapi kode yang disalin hanya empat karakter.
6. Muat ulang halaman admin. Token baru harus tetap terlihat dan dapat disalin.
7. Coba validasi token yang benar untuk tryout yang tepat; form nama/sekolah baru muncul setelah validasi sukses.
8. Coba kode salah, kode untuk tryout berbeda, token nonaktif, kedaluwarsa, dan kuota habis. Pastikan tidak ada attempt atau perubahan kuota dari validasi saja.
9. Mulai attempt dengan nama dan sekolah yang valid. Pastikan kuota bertambah tepat satu dan peserta masuk ke soal untuk tryout yang dipilih.
10. Uji dua permintaan start bersamaan ketika kuota tinggal satu; hanya satu yang boleh berhasil.
11. Uji kembali flow tryout SNBT dan navigasi lain setelah deployment.

Migration hanya berupa file SQL di paket ini. Migration **belum diterapkan** ke project Supabase live oleh proses pengemasan ZIP.
