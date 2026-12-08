# Catatan Revisi Cognera — TKA Token 4 Karakter

## Temuan audit pada ZIP sumber

1. `app.html` sudah memiliki RPC `validate_tka_token(p_token, p_tryout_id)` dan form dua tahap, tetapi input masih menerima token 8–64 karakter dengan contoh berprefiks `TKA-`.
2. `admin.html` membuat token berbentuk `TKA-` + 16 digit heksadesimal, sedangkan daftar token hanya mengambil metadata dan tidak mengambil kode token. Karena migration dasar hanya menyimpan `token_hash`, kode lama memang tidak bisa ditampilkan kembali.
3. Query tryout pada panel token admin hanya memilih `id,title,active`, tetapi kode berikutnya memfilter `jalur`. Akibatnya filter tryout TKA tidak mendapat data `jalur`.
4. Migration `20261208_tka_token_flow_patch.sql` membuat attempt dengan status `started`, sedangkan constraint tabel pada migration dasar mengizinkan `in_progress`, `submitted`, dan `expired`. Ini berpotensi membuat start attempt gagal.
5. Pada frontend, daftar soal sebelumnya dimuat setelah RPC start berhasil. Jika query soal gagal, attempt dan kuota sudah telanjur dibuat/terpakai.

## Perubahan yang diterapkan

### `app.html`
- Input kode akses sekarang tepat empat karakter sesuai alfabet yang dipakai database.
- Menampilkan label visual `CGNR` di sebelah kiri; label tidak masuk ke nilai input atau parameter RPC.
- Menambahkan validasi frontend, uppercase, batas empat karakter, dan feedback error.
- Form nama/sekolah tetap hanya muncul setelah RPC validasi menyatakan token valid.
- Daftar soal dimuat sebelum RPC start agar kegagalan mengambil soal tidak menghabiskan kuota.
- Query soal TKA dibatasi pada `kind = 'tryout'`, konsisten dengan hitungan soal pada database.
- Timer memakai timestamp mulai dari database jika tersedia.
- Tab TKA dipindahkan tepat setelah tab UTBK-SNBT.
- Filter tab Semua diperbaiki agar benar-benar menampilkan seluruh tryout.

### `admin.html`
- Query daftar tryout juga mengambil `jalur`, sehingga hanya tryout TKA yang ditawarkan untuk pembuatan token.
- Kode token dibuat empat karakter dengan `crypto.getRandomValues`.
- Pembuatan token mencoba ulang jika terjadi benturan kode unik.
- Daftar token mengambil `token_code` dan menampilkan kode yang tersedia, sisa kuota, status, serta aksi salin.
- Token lama yang hanya berupa hash ditampilkan sebagai tidak tersedia, bukan menampilkan hash palsu.
- Aksi salin tersedia pada daftar token dan modal sukses.

### Migration baru
`supabase/migrations/20261208160000_tka_token_4char_admin_persistence.sql`

- Menambah kolom `token_code` nullable dan indeks unik parsial.
- Mempertahankan hash SHA-256.
- Mengubah RPC admin agar menerima empat karakter dan hanya mengaitkan token dengan tryout aktif jalur TKA.
- Menyediakan validasi read-only tanpa membuat attempt atau menambah kuota.
- Memperbaiki fungsi start agar memvalidasi ulang token, mengunci baris token, menggunakan status `in_progress`, membuat attempt, dan menambah kuota dalam transaksi RPC yang sama.
- Menjaga pembacaan kode token di bawah RLS admin; role `anon` tidak diberi grant baca tabel token.
- Meminta PostgREST memuat ulang schema cache.

## File yang diubah/ditambahkan

- Diubah: `app.html`
- Diubah: `admin.html`
- Diubah: `TRYOUT-TKA-TOKEN-SETUP.md`
- Ditambahkan: `supabase/migrations/20261208160000_tka_token_4char_admin_persistence.sql`
- Ditambahkan: `TKA-REVISION-REPORT.md`

## Pemeriksaan yang dilakukan

- JavaScript inline pada `app.html`: `node --check` lulus.
- JavaScript inline pada `admin.html`: `node --check` lulus.
- Pemeriksaan statis kontrak RPC, parameter, format empat karakter, pemanggilan query token admin, dan nama migration dilakukan.
- Arsip ZIP hasil diperiksa kembali untuk memastikan file revisi dan migration ikut terkemas.

## Belum diuji / tindakan manual

- Migration belum dijalankan pada Supabase live.
- RPC belum diuji melalui PostgREST terhadap database aktual.
- RLS belum dapat diverifikasi terhadap akun admin dan anon pada project Supabase.
- Belum ada pengujian browser end-to-end atau uji konkurensi dua peserta secara langsung.
- Belum ada rate limiting backend khusus untuk endpoint validasi. Token empat karakter memiliki ruang tebakan terbatas; tambahkan rate limiting pada backend tepercaya sebelum penggunaan publik skala besar.
- Setelah menerapkan migration, lakukan skenario uji pada README dan verifikasi flow SNBT pada deployment staging.

## Penanganan token lama

Token lama yang hanya menyimpan `token_hash` tidak dapat dipulihkan menjadi kode asli. Migration membiarkan `token_code` lama bernilai `NULL`; buat dan bagikan token pengganti bila token tersebut masih dibutuhkan.
