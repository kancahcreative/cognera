# Cognera — Audit & Revision Report (13 December 2026)

## Ringkasan

Perbaikan source code dilakukan pada `app.html` dan `admin.html`. Fokus implementasi adalah menghilangkan fallback kunci jawaban yang diam-diam menjadi pilihan A, menormalisasi evaluasi jawaban, memisahkan passage dari body pada alur import dan editor, serta mempertahankan paragraf ketika teks disimpan.

## Temuan dan perubahan

### 1. Penilaian tryout reguler

- Akar bug pada pemetaan jawaban ditemukan di loader soal remote: `Number(null)` dan `Number('')` bernilai `0`, sehingga field `answer` kosong dapat dianggap indeks A.
- Loader tryout dan latihan sekarang hanya menerima indeks numerik jika field benar-benar terisi, integer, dan tidak negatif. Jika tidak, loader mencoba membaca `correct_answer` sebagai huruf A–E. Jika keduanya tidak valid, kunci disimpan sebagai `-1`, bukan dipaksa menjadi A.
- `qCorrect()` sekarang menolak jawaban kosong dan kunci tidak valid; menerima indeks atau huruf untuk PG; dan membandingkan himpunan jawaban secara penuh untuk PGK.
- Jawaban PGK yang sebagian benar atau memiliki pilihan tambahan yang salah tidak dinilai benar.
- Jawaban kosong mencakup `null`, string kosong, dan array kosong. Skor PGK memakai exact-set matching dan tidak mengambil bobot opsi tunggal dari `points`.
- Tampilan evaluasi admin menggunakan aturan normalisasi yang sama dan tidak lagi menafsirkan `answer = null` sebagai A.

### 2. Parser PDF

- Ekstraksi PDF tidak lagi meratakan seluruh item teks halaman menjadi satu baris. Posisi vertikal dan horizontal dipakai untuk menyusun baris; jarak antarbari yang besar dipertahankan sebagai pemisah paragraf.
- Parser mempertahankan format eksplisit `SOAL 01 | PG/PGK` dan menambahkan fallback untuk nomor soal umum seperti `1.` atau `1)`.
- Parser memisahkan marker `Teks:`, `Bacaan:`, `Wacana:`, `Stimulus:`, `Perhatikan/Bacalah/Cermati ... berikut`, serta beberapa cue tabel/grafik/ilustrasi dari stem pertanyaan.
- Jika instruksi bacaan berada sebelum isi stimulus dan pertanyaan muncul setelah stimulus, parser mencoba memisahkan pertanyaan akhir berdasarkan pola kalimat tanya yang umum. Hasil yang tidak lengkap tetap ditandai `Perlu review`.
- Bacaan bersama yang secara eksplisit menyebut rentang nomor soal dipasangkan hanya ke rentang tersebut.
- Kunci jawaban tidak ditebak. Jika tidak ditemukan, status soal menjadi `Perlu review`.
- Ekstraksi gambar PDF tetap dipertahankan. Gambar satu halaman yang memuat beberapa soal ditandai untuk review pemetaan; parser tidak mengklaim dapat memahami semantik gambar/tabel secara otomatis.
- PDF hasil scan yang tidak memiliki text layer belum didukung OCR; sistem sekarang memberi pesan yang jelas alih-alih mengklaim berhasil membaca.

### 3. Editor, penyimpanan, dan frontend

- Preview import PDF menampilkan bagian `BACAAN` dan `PERTANYAAN` secara terpisah.
- Dialog edit hasil parser menyediakan field Bacaan/Stimulus dan Pertanyaan yang berbeda.
- `questionPayload()` menyimpan `passage` ke kolom yang sudah digunakan oleh aplikasi, dan mempertahankan `body` terpisah.
- `cleanQuestionText()` sekarang mempertahankan pemisah paragraf.
- Editor soal tryout, bank soal, dan latihan mendapat field Bacaan/Stimulus; proses simpan/update meneruskan nilainya ke kolom `passage`.
- Halaman pengerjaan reguler dan TKA menampilkan label visual `BACAAN / STIMULUS` terpisah dari pertanyaan. Kotak bacaan tidak ditampilkan ketika passage kosong.

## File yang diubah / ditambahkan

- `app.html` — normalisasi kunci jawaban, evaluasi PG/PGK, deteksi jawaban kosong, dan pemisahan visual bacaan/pertanyaan.
- `admin.html` — ekstraksi teks PDF berbasis posisi, parser nomor soal dan stimulus, editor passage, penyimpanan passage, serta perbaikan evaluasi admin.
- `COGNERA-PREVIEW-QUESTION-STRUCTURE.html` — preview statis tampilan pemisahan bacaan dan pertanyaan.
- `SUPABASE-SCORING-AUDIT.sql` — query audit read-only untuk struktur tabel, definisi RPC, dan trigger.
- `COGNERA-AUDIT-REVISION-REPORT.md` — laporan ini.

## Pengujian yang benar-benar dijalankan

- `node --check` pada seluruh inline JavaScript `app.html` dan `admin.html`: **lulus**.
- Tes parser contoh Jumat Bersepeda: **lulus** — judul dan seluruh paragraf masuk `passage`, stem pertanyaan tetap pada `body`, opsi terpisah, kunci A tetap A.
- Tes satu passage untuk dua soal dalam rentang yang dinyatakan: **lulus** — kedua soal menerima passage yang sama.
- Tes cue bacaan di awal blok (`Bacalah teks berikut!`) dan pertanyaan setelah isi bacaan: **lulus**.
- Tes penyusunan ulang baris PDF berdasarkan koordinat posisi teks: **lulus**.
- Tes payload database untuk kunci kosong, PG, PGK, dan passage berparagraf: **lulus**.
- Tes penilaian PG: kunci A + jawaban A benar; kunci B + jawaban B benar; pilihan salah salah; kunci kosong tidak otomatis menjadi A; jawaban kosong tidak benar: **lulus**.
- Tes PGK: semua pilihan benar dipilih = benar; pilihan parsial, pilihan ekstra, dan array kosong = tidak benar: **lulus**.

## Batas verifikasi — jangan dianggap selesai end-to-end

1. ZIP sumber tidak menyertakan definisi SQL fungsi `submit_tka_token_attempt`, `start_tka_token_attempt`, dan migration TKA yang dirujuk oleh dokumentasi proyek. Karena itu, scoring TKA yang dilakukan di server Supabase tidak dapat diperbaiki atau diverifikasi dengan aman dari source ZIP ini. Implementasi frontend tetap mengirim kontrak RPC yang sama (`p_attempt_id`, `p_answers`).
2. Dokumentasi TKA di dalam ZIP menyatakan scoring token yang tersedia mendukung PG tunggal berbasis indeks/label, tetapi tidak memberikan definisi RPC untuk memverifikasi dukungan PGK berbentuk array. Jangan aktifkan PGK TKA di produksi sebelum definisi RPC diperiksa dan dites.
3. Tidak ada koneksi ke project Supabase live pada sesi ini. RLS, schema cache, isi data, trigger, serta hasil RPC aktual belum diuji.
4. Browser end-to-end terhadap aplikasi yang terhubung ke Supabase belum dijalankan. Preview HTML yang disertakan adalah preview statis komponen, bukan screenshot sesi peserta yang hidup.
5. Tidak dibuat migration SQL mutatif. Source aplikasi sudah membaca dan menggunakan `questions.passage`; membuat migration baru tanpa memeriksa schema live berisiko merusak kompatibilitas. Gunakan `SUPABASE-SCORING-AUDIT.sql` terlebih dahulu untuk mengumpulkan definisi aktual.

## Deployment

1. Backup source website dan database sebelum deployment.
2. Deploy `app.html` dan `admin.html` hasil revisi bersama aset Cognera yang sudah ada.
3. Tidak ada migration untuk `passage` yang disertakan karena source saat ini sudah memilih/menggunakan kolom tersebut. Pastikan kolom `public.questions.passage` memang tersedia di project aktif.
4. Jalankan `SUPABASE-SCORING-AUDIT.sql` di SQL Editor dan simpan hasilnya. Khusus TKA, tinjau definisi `submit_tka_token_attempt` sebelum menguji PGK.
5. Uji pada staging: PG A/B/C, kunci kosong, PGK exact/partial/extra, bacaan tunggal, bacaan bersama, soal tanpa bacaan, gambar/tabel, timer, navigasi, submit manual, dan submit otomatis.
6. Jangan menganggap hasil TKA siap produksi sebelum skor server dibandingkan dengan jawaban uji dan hasil pada tabel `tka_token_attempts`.
