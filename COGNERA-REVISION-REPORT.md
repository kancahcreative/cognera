# Cognera — Admin Subtes & TKA Fullscreen CBT Revision

## Basis

Revisi dibuat dari `cognera-fix.zip` yang diunggah pada 9 Desember 2026. Tidak menggunakan source code versi percakapan sebelumnya.

## Perubahan

### Admin (`admin.html`)

- Query tabel `subtests` diperbaiki menjadi `select('code,name,jalur')`; tidak lagi meminta kolom `title`.
- Label subtes menggunakan `name`, dengan fallback label lokal jika `name` kosong.
- Filter subtes pada form tryout menggunakan kecocokan `jalur` yang tepat; baris tanpa jalur tidak otomatis dimasukkan ke semua jalur.
- Form tambah/edit soal di menu Kelola Tryout menunggu pemuatan subtes sebelum dibuka dan memvalidasi kode terhadap jalur tryout.
- Filter soal tersedia di bank soal dan daftar soal per tryout.
- Nilai `all` dibatasi untuk kontrol filter. Semua jalur penyimpanan soal memvalidasi kode subtes dan menolak nilai `all`.
- Form latihan dan import PDF menunggu pemuatan subtes. Pilihan subtes import mengikuti jalur yang dipilih.
- Jika jalur TKA belum memiliki subtes di tabel `subtests`, Admin menampilkan penjelasan bahwa pembagian materi harus ditentukan terlebih dahulu. Tidak ada subtes TKA yang dibuat otomatis.

### CBT TKA (`app.html`)

- Mempertahankan mode ujian terpisah dari shell aplikasi; sidebar, topbar, dan tab navigasi website tidak dirender saat ujian.
- Layout desktop menggunakan area soal di kiri dan panel navigasi sticky di kanan, dengan pembagian sekitar 75:25.
- Grid navigasi menggunakan 9 kolom pada desktop dan lebih rapat pada perangkat kecil, dengan area scroll agar 50–100 nomor tetap ringkas.
- Ringkasan status menampilkan jumlah dijawab, belum dijawab, dan ragu-ragu.
- Nomor soal menampilkan status dijawab, ragu-ragu, dan aktif; klik nomor langsung berpindah soal.
- Tampilan soal disederhanakan: tanpa card besar atau shadow; pilihan jawaban memiliki area sentuh yang memadai.
- Panel navigasi menjadi panel lipat pada mobile dan tertutup secara default.
- Logo menggunakan file `assets/cognera.png` yang sudah ada. Ukuran desktop diselaraskan dengan logo utama, tanpa mengganti aset.
- Timer menghitung mundur dari `started_at` yang dikembalikan RPC start bila tersedia, menggunakan durasi sesi/tryout, memberi peringatan lima menit terakhir, dan mencoba submit otomatis saat nol.
- Submit manual tetap memakai dialog konfirmasi dan menampilkan jumlah soal kosong. Guard `submitting`/`confirming` mencegah submit ganda; jika submit gagal, sesi tidak dihapus dan peserta dapat mencoba kembali.
- Nama dan parameter RPC `submit_tka_token_attempt(p_attempt_id, p_answers)` dipertahankan.

## Database / SQL

Tidak ada migration baru. Revisi ini tidak mengubah tabel, foreign key, atau kontrak RPC. Source ZIP tidak menyertakan definisi SQL RPC TKA, sehingga definisi backend tidak diubah atau ditebak.

## Pemeriksaan yang dilakukan

- `node --check` pada seluruh inline JavaScript utama `admin.html` dan `app.html`: lulus.
- Pemeriksaan statis memastikan query subtes tepat `code,name,jalur` dan tidak meminta `subtests.title`.
- Pemeriksaan statis memastikan validasi menolak `all` saat menyimpan soal.
- Pemeriksaan statis memastikan filter jalur, pesan TKA tanpa subtes, layout panel kanan sticky, grid 9 kolom, mobile collapse, logo Cognera, dan kontrak RPC submit tetap ada.
- Arsip ZIP hasil diperiksa setelah dibuat.

## Batas pengujian

- Tidak terhubung ke project Supabase live; query, RLS, data subtes, dan RPC tidak dapat diuji terhadap database aktual.
- Definisi RPC `start_tka_token_attempt` dan `submit_tka_token_attempt` tidak tersedia dalam ZIP, sehingga validitas payload hasil backend dan sinkronisasi waktu server belum dapat diverifikasi secara end-to-end.
- Uji browser interaktif dan uji peserta nyata belum dilakukan. Percobaan membuka Chromium headless di lingkungan ini tidak selesai karena proses browser menggantung; karena itu tidak diklaim sebagai pengujian browser yang berhasil.

## Deployment

1. Backup source website yang sedang live.
2. Ganti `admin.html` dan `app.html` dengan file dari ZIP ini.
3. Pastikan `assets/cognera.png` tetap berada pada path yang sama.
4. Tidak perlu menjalankan SQL migration untuk perubahan frontend ini.
5. Uji pada staging: daftar subtes UTBK, Kedinasan, Mandiri; tambah/edit soal; filter subtes; TKA desktop/mobile; timer; submit manual; dan submit otomatis.
6. Untuk TKA, pastikan database sudah memiliki pembagian subtes resmi sebelum mengaktifkan input soal TKA. Jangan menambahkan subtes tanpa keputusan struktur materi.
