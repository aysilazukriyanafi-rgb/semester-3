# Math Maze: The Lost Temple (versi baru)

## Cara membuka
1. Ekstrak ZIP ke folder BARU (jangan menimpa proyek lamamu).
2. Buka Godot 4.7 > Import > pilih `project.godot`.
3. Tunggu impor selesai, lalu tekan **F5**.

Catatan: sebagian besar tampilan dibuat lewat script, jadi di editor scene terlihat kosong. Itu normal.

## Cara bermain
- Bergerak: W A S D / panah. Gerbang: E. Jeda atau tutup papan: Esc.
- Lihat teka-teki di atas layar, kumpulkan batu angka, susun di gerbang.
- Ada 3 level, masing-masing 3 gerbang. Level berikutnya terbuka setelah menang.
- Progres, koin, dan skin tersimpan otomatis.

## Fungsi tiap script (folder scripts)
| File | Tugas |
|---|---|
| data.gd | Autoload: daftar level dan skin, koin, simpan/muat |
| puzzle.gd | Membuat soal, menghitung jawaban, tips saat salah |
| maze.gd | Membuat labirin acak dan mencari jalur untuk mumi |
| level.gd | Mengatur permainan: dunia, HUD, gerbang, menang/kalah |
| gate_panel.gd | Papan untuk menyusun batu angka |
| player.gd | Gerak dan animasi karakter |
| mummy.gd | Mumi yang mengejar |
| pickup.gd | Gambar batu angka dan koin |
| menu, intro, howto, level_select, shop | Layar-layar menu |
| ui.gd | Gaya tombol dan panel |

## Mengubah sendiri
- Harga atau warna skin: `SKINS` di data.gd
- Pola soal tiap level: `LEVELS` di data.gd (pola baru juga perlu ditambahkan di `generate` pada puzzle.gd)
- Rentang angka soal: `generate` di puzzle.gd
- Kecepatan pemain: `SPEED` di player.gd. Kecepatan mumi: `SPEED` di mummy.gd
- Jumlah batu pengecoh: `EXTRA_STONES` di level.gd

## Kemungkinan pertanyaan dosen
**Apa unsur edukasinya?** Pemain menyusun sendiri persamaan, bukan menebak pilihan ganda.
Yang dilatih: operasi hitung, urutan operasi, dan kurung. Saat salah, hasil hitungan dan tips ditampilkan.

**Bagaimana labirinnya dibuat?** Algoritma *recursive backtracker*: berjalan ke petak acak yang belum
dikunjungi, mundur kalau buntu, sampai semua petak terhubung. Lalu beberapa dinding dibuka agar ada jalan memutar.

**Bagaimana mumi mengejar?** *Breadth-First Search* (BFS) mencari jalur terpendek dari mumi ke pemain.

**Apakah teka-teki selalu bisa diselesaikan?** Ya. Angka jawaban dibuat dulu, hasilnya dihitung,
lalu batu jawaban diletakkan di labirin bersama batu pengecoh. Susunan lain yang hasilnya benar juga diterima.

**Bagaimana skin bekerja?** Shader (skin.gdshader) mengganti warna cokelat muda pada topi, rompi, dan celana.

## Rencana 2 hari
- Hari 1: mainkan ketiga level, catat yang terasa terlalu mudah, sulit, atau aneh. Pelajari puzzle.gd dan data.gd.
- Hari 2: perbaikan terakhir, pelajari maze.gd dan level.gd, coba di komputer yang dipakai presentasi.

## Yang belum ada
- Suara dan musik (belum ada file audio).
- Karakter mumi, batu, dan koin masih gambar sederhana buatan baru; bisa diganti kalau punya aset lebih bagus.
