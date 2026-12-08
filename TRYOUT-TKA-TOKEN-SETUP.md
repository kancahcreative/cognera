# Cognera Tryout TKA dengan Token

## Yang ditambahkan
- Halaman peserta tanpa login: `app.html#/tka` dan tombol dari daftar Tryout.
- Input nama, sekolah, dan token bersama; tidak mensyaratkan Premium.
- Menu Admin **Token TKA** untuk membuat token, menentukan tryout, batas pemakaian, dan waktu kedaluwarsa.
- Token mentah hanya ditampilkan satu kali. Database menyimpan hash SHA-256 token.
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
4. Salin token saat modal sukses muncul. Token mentah tidak dapat dilihat lagi setelah modal ditutup.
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
