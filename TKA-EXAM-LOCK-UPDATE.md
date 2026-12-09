# TKA Exam Lock Mode

## Perubahan
- Setelah peserta mengisi nama dan sekolah lalu menekan **Mulai tryout**, browser diminta masuk fullscreen melalui Fullscreen API sebelum attempt dibuat.
- Jika browser menolak/tidak mendukung fullscreen, attempt tidak dimulai dan peserta diminta mencoba kembali dengan browser yang mendukung fullscreen.
- Saat ujian berjalan, halaman memantau `visibilitychange`, `fullscreenchange`, dan `pagehide`.
- Jika tab menjadi tersembunyi atau fullscreen ditinggalkan, UI ujian langsung diblokir dan aplikasi mencoba mengumpulkan jawaban melalui RPC yang sudah ada: `submit_tka_token_attempt(p_attempt_id, p_answers)`.
- Setelah RPC mengonfirmasi submit, peserta diarahkan ke halaman hasil dengan status sesi dihentikan.
- Guard dilepas setelah submit normal/otomatis berhasil agar keluar fullscreen saat hasil ditampilkan tidak dianggap pelanggaran.

## Batasan browser dan keamanan
- Website biasa tidak dapat mencegah pengguna membuat tab baru, memakai shortcut browser, membuka aplikasi lain, atau menggunakan perangkat kedua. Implementasi ini mendeteksi sinyal yang tersedia dari browser; bukan kiosk mode/lockdown browser.
- Fullscreen API memerlukan interaksi pengguna. Karena itu permintaan fullscreen dipanggil langsung dari submit form identitas, bukan otomatis setelah proses async selesai.
- `visibilitychange` dapat terpicu saat pengguna berpindah aplikasi atau browser memutuskan halaman tidak terlihat; kondisi tersebut diperlakukan sebagai pelanggaran sesuai permintaan.
- Penguncian permanen lintas perangkat/sesi harus ditegakkan oleh database. Source ZIP tidak menyertakan definisi SQL RPC/tabel aktual untuk menambahkan status pelanggaran yang aman. Patch ini memakai RPC submit yang sudah ada dan tidak mengarang kolom atau mengubah kontrak RPC.
- Jika RPC submit gagal saat pelanggaran, halaman tetap diblokir dan menampilkan pesan bahwa penguncian server belum terkonfirmasi. Pengawas perlu memeriksa attempt di Admin/Supabase; jangan menganggap attempt sudah terkunci server.
- Ini bukan pengganti Safe Exam Browser, kiosk mode perangkat, atau pengawasan langsung. Peserta masih dapat mengakali proteksi sisi klien dengan browser/devtools/perangkat lain.

## Pengujian yang dilakukan
- Ekstraksi inline JavaScript dari `app.html`.
- `node --check` pada gabungan inline script: lulus tanpa syntax error.
- Integrasi browser nyata, Fullscreen API, pergantian tab, dan RPC Supabase live belum diuji dari lingkungan pengemasan ini.
