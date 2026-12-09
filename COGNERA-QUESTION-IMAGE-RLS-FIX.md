# Cognera — Perbaikan RLS upload ilustrasi soal

## Penyebab
Upload ilustrasi PDF menggunakan bucket `community-media` dengan path `questions/<uuid>.<ext>`. Supabase menolak operasi INSERT pada `storage.objects` jika tidak ada policy yang mengizinkan akun admin tersebut mengunggah ke path itu.

## Perbaikan
Migration `supabase/migrations/20261210_admin_question_image_storage_policy.sql` menambahkan policy INSERT untuk role `authenticated` yang:
- membatasi bucket ke `community-media`;
- membatasi path ke folder tingkat pertama `questions`;
- memverifikasi user melalui `public.admins.user_id = auth.uid()`.

Migration ini tidak mengubah status public/private bucket, tidak menghapus data, dan tidak memberikan izin upload kepada peserta biasa. Daftar MIME gambar ditambah tanpa mengganti setting public/private bucket.

## Penerapan wajib
Jalankan migration pada Supabase project yang digunakan Cognera melalui SQL Editor atau mekanisme migration deployment. ZIP source saja tidak dapat mengubah policy database yang sedang berjalan.

Setelah migration berhasil, login menggunakan akun yang memang terdaftar di `public.admins`, lalu ulangi impor PDF. Jika masih gagal, pastikan akun yang aktif ada di `public.admins` dan periksa policy lain yang bersifat RESTRICTIVE pada `storage.objects`.

## Status pengujian
- Pemeriksaan sintaks JavaScript source terkait upload: sebelumnya lulus.
- ZIP integrity setelah perubahan: diperiksa saat paket dibuat.
- Upload nyata ke Supabase: belum dapat diuji dari lingkungan ini karena tidak memiliki akses ke project Supabase pengguna.
