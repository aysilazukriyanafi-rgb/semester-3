# Math Maze: The Lost Temple (versi scene)

## Cara membuka
1. Ekstrak ZIP ke folder BARU.
2. Buka Godot 4.7 > Import > pilih `project.godot`.
3. Di panel FileSystem, klik dua kali `scenes/gameplay/gameplay.tscn`, lalu klik tab **2D**.
4. Tekan **F5** untuk bermain.

## Cara bermain
- Bergerak: W A S D / panah. Gerbang: E. Jeda atau tutup papan: Esc.
- Lihat teka-teki di atas layar, kumpulkan batu angka, susun di gerbang.
- Ada 3 level, masing-masing 3 gerbang. Level berikutnya terbuka setelah menang.
- Progres, koin, dan skin tersimpan otomatis.

## Daftar scene (untuk dijelaskan ke dosen)
| Scene | Isi |
|---|---|
| main_menu/main_menu.tscn | Gambar menu dan 3 tombol |
| ui/intro_game.tscn, ui/tutorial_game.tscn | Cerita dan cara bermain |
| ui/level_select.tscn, ui/shop.tscn | Pilih level dan toko skin |
| Player/player.tscn | CharacterBody2D, animasi, tabrakan, kamera, obor |
| gameplay/gameplay.tscn | Scene utama: World dan semua layar |
| gameplay/gate.tscn | Gerbang: gambar, GateBlocker, InteractionArea |
| gameplay/mummy.tscn, stone.tscn, coin.tscn | Mumi, batu angka, koin |
| gameplay/hud.tscn, gate_panel.tscn | Tampilan atas dan papan teka-teki |
| gameplay/pause_menu.tscn, victory_screen.tscn, game_over.tscn | Jeda, menang, kalah |

Di dalam gameplay.tscn:
- **World/Maze** (TileMapLayer): lantai dan dinding. Yang terlihat di editor hanya CONTOH;
  saat dimainkan labirin, posisi gerbang, dan pintu keluar diacak ulang.
- **World/Pickups**: kosong di editor. Batu dan koin dimunculkan saat game berjalan.
- **GatePanel, PauseMenu, VictoryScreen, GameOver**: disembunyikan. Klik ikon mata untuk menampilkannya.
- Sambungan sinyal bisa dilihat di tab **Signals** (misalnya pada node HUD atau GatePanel).

## Fungsi script
| File | Tugas |
|---|---|
| scripts/data.gd | Autoload: level, skin, koin, simpan/muat |
| scripts/puzzle.gd | Membuat soal, menghitung jawaban, tips |
| scripts/maze.gd | Labirin acak dan pencarian jalur |
| scenes/gameplay/gameplay.gd | Mengatur jalannya permainan |
| file .gd lain | Berada di samping scene-nya masing-masing |

## Mengubah sendiri
- Posisi tombol, teks, warna: pilih node-nya di scene, lalu ubah di Inspector
- Gaya tombol dan panel: assets/theme.tres
- Harga atau warna skin: `SKINS` di data.gd
- Pola soal tiap level: `LEVELS` di data.gd (pola baru juga perlu ditambahkan di `generate` pada puzzle.gd)
- Rentang angka soal: `generate` di puzzle.gd
- Kecepatan pemain: `SPEED` di scenes/Player/player.gd. Kecepatan mumi: `SPEED` di mummy.gd
- Jumlah batu pengecoh: `EXTRA_STONES` di gameplay.gd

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
- Hari 2: perbaikan terakhir, pelajari maze.gd dan gameplay.gd, coba di komputer yang dipakai presentasi.

## Yang belum ada
- Suara dan musik (belum ada file audio).
- Karakter mumi, batu, dan koin masih gambar sederhana buatan baru; bisa diganti kalau punya aset lebih bagus.
