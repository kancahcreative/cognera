# Cognera PDF Image Extraction & Question Grid Fix

## Perubahan pada revisi ini
- `admin.html`: ekstraksi gambar PDF diperluas untuk operator image XObject, inline image, image mask, dan varian repeat/group yang didukung PDF.js. Konversi menangani RGBA, RGB, grayscale, ImageBitmap, serta objek bitmap PDF.js. Timeout pengambilan objek dinaikkan agar gambar berukuran besar tidak langsung dianggap gagal.
- `admin.html`: penentuan halaman soal memakai nomor/header `SOAL n | PG/PGK`, bukan potongan teks panjang dari seluruh blok soal yang mudah gagal cocok.
- `admin.html`: gambar pada halaman yang memuat beberapa soal tidak lagi dibagikan secara bergilir ke beberapa soal. Gambar halaman dihubungkan ke soal pertama yang terdeteksi pada halaman dan ditandai untuk review bila pemetaan berpotensi ambigu.
- `admin.html`: status preview menyebut gambar sudah diekstrak, tetapi belum disimpan, agar tidak disalahartikan sebagai bukti bahwa upload Storage sudah berhasil.
- `app.html`: mempertahankan grid navigasi nomor soal dengan rasio `1 / 1`.
- `supabase/migrations/20261210_question_image_urls.sql`: migration aditif untuk kolom referensi gambar jamak, tanpa menghapus kolom gambar lama.

## Pemeriksaan contoh PDF pengguna
File contoh berisi 19 halaman. Pemeriksaan `pdfimages -list` mendeteksi 12 objek gambar tertanam pada halaman PDF 8–19. Halaman-halaman tersebut secara visual memuat ilustrasi/diagram pada soal matematika, misalnya soal 16–19 dan 22–30. Ini membuktikan PDF contoh memang memiliki gambar tertanam, bukan hanya teks.

## Pengujian yang dilakukan
- `node --check` terhadap JavaScript inline gabungan `admin.html`: lulus.
- `unzip -t` pada ZIP hasil: lulus.
- `pdfinfo` dan `pdfimages -list` pada PDF contoh: lulus; 19 halaman dan 12 objek gambar tertanam terdeteksi.

## Belum diuji / batasan
- Belum menjalankan parser ini di browser dengan PDF contoh, jadi ekstraksi runtime PDF.js belum dinyatakan lulus end-to-end.
- Belum menguji upload Storage dan baca ulang URL menggunakan proyek Supabase pengguna.
- PDF dengan beberapa soal dan beberapa ilustrasi pada halaman yang sama masih memerlukan review pemetaan di preview admin; pencocokan semantik/opsi jawaban belum otomatis dijamin.
- Belum menjalankan regresi login, token, timer, submit, scoring, dan dashboard dalam sesi Supabase nyata.

## Cara validasi sebelum produksi
1. Deploy source pada staging.
2. Buka Admin → Import PDF, pilih jalur TKA, lalu unggah PDF contoh.
3. Pastikan gambar pada soal 16–19 dan 22–30 tampil pada preview dan periksa mapping setiap gambar.
4. Simpan, refresh halaman, lalu periksa URL `image_url`/`image_urls` pada record `questions` dan keberadaan file pada bucket `community-media`.
5. Buka tryout sebagai peserta dan pastikan gambar terlihat.
6. Jalankan regression test sebelum memublikasikan tryout.
