# Cognera — Parser PDF TKA, Pilihan Ganda Kompleks, dan Ilustrasi

## Perubahan frontend
- Parser PDF mengenali format eksplisit `SOAL 01 | PG` dan `SOAL 02 | PGK`.
- Kunci satu jawaban menggunakan `KUNCI: B`; kunci pilihan ganda kompleks menggunakan `KUNCI: A,C`.
- Validasi parser memeriksa nomor, teks, empat opsi, jenis soal, dan format kunci. Soal yang tidak lengkap tetap ditandai untuk review.
- Tipe soal tiap nomor dipertahankan ketika pilihan jenis impor diset `Otomatis`.
- Opsi PGK disimpan sebagai metadata `{type, choices}` dan kunci multi disimpan pada `correct_answer` sebagai daftar huruf.
- Admin dapat memilih beberapa gambar sekaligus. Nama gambar harus memuat nomor soal, misalnya `soal-03.png`; gambar diunggah ke bucket `community-media` yang juga dipakai form gambar soal, lalu URL-nya disimpan ke `questions.image_url`.
- CBT TKA token menampilkan checkbox untuk PGK, radio untuk PG tunggal, dan mengirim pilihan jamak sebagai array pada payload jawaban.
- Query tryout mengambil `image_url`, sehingga ilustrasi soal dapat tampil pada CBT.

## Format PDF yang didukung
```text
SOAL 01 | PG
Pertanyaan ...
A. Opsi A
B. Opsi B
C. Opsi C
D. Opsi D
KUNCI: B

SOAL 02 | PGK
Pertanyaan ... Pilih semua jawaban yang benar.
A. Opsi A
B. Opsi B
C. Opsi C
D. Opsi D
KUNCI: A,C
```

## Penting untuk database / backend
- Tidak ada perubahan schema SQL pada paket ini.
- Penyimpanan multi jawaban di sisi browser sudah memakai array, tetapi definisi RPC `submit_tka_token_attempt` tidak disertakan di source ZIP. Karena itu, backend scoring untuk array PGK belum dapat dikonfirmasi tanpa definisi RPC/migration yang digunakan di project Supabase aktif.
- Sebelum dipakai untuk ujian resmi, uji satu soal PG dan satu PGK di staging sampai hasil penilaian server terverifikasi.
- Subtes TKA harus sudah tersedia di tabel `subtests`; paket ini tidak menambah subtes otomatis.
