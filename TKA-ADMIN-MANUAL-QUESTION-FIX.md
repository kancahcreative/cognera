# Perbaikan input soal manual TKA

## Penyebab
Form tambah/edit soal memakai `subtestOptions()`, yang juga dipakai oleh filter. Fungsi tersebut menambahkan opsi `value="all"` (Semua soal/otomatis). Ketika opsi itu menjadi nilai awal form, nilai `all` terkirim ke `questions.subtest`, padahal tidak ada `subtests.code = 'all'`. Foreign key `questions_subtest_fkey` lalu menolak penyimpanan.

## Perbaikan pada admin.html
- Data subtest sekarang juga memuat kolom `jalur`.
- Form tambah/edit soal menggunakan opsi subtest khusus, bukan opsi filter `all`.
- Pilihan subtest difilter berdasarkan jalur tryout.
- Jika belum ada subtest untuk jalur tersebut, form menampilkan peringatan dan tidak mengirim nilai yang tidak valid.
- Sebelum insert/update, nilai subtest divalidasi terhadap daftar `subtests.code`.

## Langkah deploy
1. Jalankan SQL pada `supabase/migrations/20261209_add_tka_subtest.sql` di Supabase SQL Editor.
2. Deploy file `admin.html` yang sudah diperbaiki ke hosting Cognera.
3. Buka ulang Admin (hard refresh), masuk ke Tryout TKA, lalu coba tambah soal.

SQL menambahkan kode `tka` dengan nama `Tes Kemampuan Akademik` dan `jalur = 'tka'`. Ini adalah subtest umum sementara; jika nanti materi TKA dipecah menjadi beberapa subtes, tambahkan kode-kode resmi sesuai struktur materi tanpa menghapus kode `tka` sebelum soal yang menggunakannya dipindahkan.
