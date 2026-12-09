# Cognera — Perbaikan gambar PDF dan grid navigasi

## Perubahan

- `admin.html`
  - Parser PDF.js sekarang memeriksa operator gambar pada setiap halaman dan mencoba mengekstrak image XObject menjadi PNG tanpa memperbesar gambar melebihi resolusi sumber.
  - Gambar hasil ekstraksi ditautkan ke soal berdasarkan halaman yang terdeteksi parser. Jika satu halaman berisi beberapa soal, gambar dibagikan berurutan dan perlu diverifikasi admin pada preview; hubungan semantik yang tepat tidak dapat dipastikan otomatis hanya dari posisi halaman.
  - Preview menampilkan thumbnail gambar yang terdeteksi. Label preview menyatakan gambar belum disimpan; URL baru dihasilkan setelah upload berhasil ke bucket `community-media`.
  - Gambar pilihan manual bernama `soal-03.png`, `q-03.png`, atau `question-03.png` tetap didukung. Beberapa gambar untuk satu soal dipertahankan.
  - Payload menyimpan URL pertama pada kolom lama `image_url` dan seluruh URL pada kolom baru `image_urls`.
- `app.html`
  - CBT TKA, tryout umum, dan latihan memuat semua URL pada `image_urls`, dengan fallback ke `image_url` lama.
  - Grid nomor soal menggunakan kolom CSS Grid responsif dan tombol dengan `aspect-ratio: 1 / 1`; tinggi minimum yang sebelumnya dapat memaksa tombol menjadi persegi panjang dinonaktifkan.
  - Status aktif, dijawab, ditandai, dan belum dijawab tetap menggunakan kelas/status yang sudah ada.
- `supabase/migrations/20261210_question_image_urls.sql`
  - Menambah kolom JSONB secara aditif dan melakukan backfill dari `image_url` lama. Tidak menghapus tabel, kolom, atau baris.

## Batasan yang perlu diketahui

- Pemetaan gambar otomatis menggunakan halaman dan urutan gambar. Bila satu halaman memuat beberapa soal, gambar dibagikan berurutan sebagai kandidat dan harus diperiksa admin. Ini bukan jaminan pemahaman konteks visual.
- Gambar yang merupakan bagian dari opsi jawaban belum dipetakan ke opsi A–E secara semantik; skema opsi saat ini menyimpan teks opsi, sedangkan gambar baru ditautkan sebagai gambar soal. Jangan gunakan hasil otomatis tanpa review untuk PDF dengan gambar opsi.
- Ekstraksi PDF.js bergantung pada bentuk encoding gambar yang didukung browser/PDF.js. Gambar yang tidak dapat diekstrak harus diperiksa melalui sumber PDF; preview tidak menyatakan gambar tersimpan sampai upload dilakukan.
- Jalankan migration sebelum memakai build ini. Tidak ada perubahan kebijakan RLS atau bucket; upload menggunakan bucket `community-media` yang telah dipakai fitur gambar soal sebelumnya.

## Pemeriksaan yang dilakukan dalam lingkungan ini

- `node --check` terhadap seluruh inline JavaScript pada `admin.html` dan `app.html`: lulus.
- `unzip -t` terhadap ZIP hasil: lulus.
- Pemeriksaan statis: aturan auto-subtes TKA 1–15 `tka_bi` dan 16–30 `tka_mat` tetap ada.
- Belum dapat diuji di lingkungan ini: upload PDF 30 soal sungguhan, render image XObject di browser, upload dan read-back Supabase Storage, persistensi setelah refresh, login peserta, timer/token/submit/scoring, serta screenshot desktop/tablet/mobile. Tidak tersedia PDF uji representatif maupun kredensial/proyek Supabase untuk menjalankan alur end-to-end.
