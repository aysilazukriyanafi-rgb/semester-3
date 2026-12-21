# Math Maze: The Lost Temple (v6: satu scene besar, 5 level, Mode Tantangan, skin kostum, toko, misi harian)

## Cara membuka
1. Ekstrak ZIP ke folder BARU.
2. Buka Godot 4.7 > Import > pilih `project.godot`. Tunggu proses import selesai (pertama kali agak lama).
3. Di panel FileSystem, klik dua kali `scenes/gameplay/gameplay.tscn`, lalu klik tab **2D**. Semua node terlihat di panel Scene.
4. Tekan **F5** untuk bermain.

## Cara bermain
- Bergerak: W A S D / panah. Gerbang: E. Jeda atau tutup papan: Esc. Suara hidup/mati: M.
- Lihat teka-teki di atas layar (contoh `? × ? + ? = 29`), kumpulkan batu angka, susun di gerbang. Tidak semua batu perlu dipakai.
- Tiap gerbang punya **batas waktu**. Waktu habis = nyawa -1, lalu waktu gerbang diulang dari 30 detik.
- Jawaban salah = nyawa -1. Kalau nyawa habis, game over.
- Koin beruntun dalam 2,5 detik membuat **combo** (pengali koin sampai x4).
- Selesaikan gerbang tanpa salah dan cepat untuk bonus koin.
- Progres, koin, skin, rekor Mode Tantangan, dan status suara tersimpan otomatis.

## Yang baru di v6 (paket 3)

### Tampilan labirin
- Lantai kini batu pasir polos berpetak rapi; dinding batu abu dengan tutup terang dan sisi depan bata, plus bayangan di lantai
  di bawah dinding. Di luar candi hanya semak hijau. Tidak ada lagi gambar latar yang dipotong-potong (itu penyebab tampilan berantakan).
- Gambar ubin ada di `assets/tiles/atlas.png` (5 ubin 64x64) dan dipakai oleh `assets/maze_tileset.tres`.
  Dinding punya tabrakan. Pemilihan ubin dilakukan di fungsi `_build_maze` dan `_near_floor` (gameplay.gd).

### Skin kostum (8 skin, tiap skin punya rarity)
Karakternya tetap anak penjelajah yang sama, tetapi tiap skin punya kostum sendiri (topi, rompi/baju, syal, jubah), bukan sekadar ganti warna.
| Skin | Rarity | Harga |
|---|---|---|
| Penjelajah | Biasa | 0 |
| Pahlawan Merah | Biasa | 30 |
| Ranger Hutan (topi daun) | Biasa | 60 |
| Penyihir Biru (topi kerucut) | Langka | 100 |
| Pendekar Api | Langka | 120 |
| Ninja Bayangan | Epik | 180 |
| Ksatria Es | Epik | 200 |
| Raja Emas (mahkota, berkilau) | Legendaris | 350 |

Gambar tiap skin ada di `assets/skins/<id>/` (9 gambar per skin: 4 arah jalan). Gambar ini dihasilkan dari gambar penjelajah asli dengan program
Python (di luar Godot) lalu disimpan sebagai PNG, jadi Godot hanya memuat gambar biasa. Mengganti gambar skin = menimpa file PNG dengan nama yang sama.

### Toko dan Misi (scene ui/shop.tscn)
- Tab **Skin**, **Topi** (8), **Punggung** (7: jubah, jetpack, sayap), **Jejak** (8: kilau, gelembung, salju, hati, api, bintang, pelangi), dan **Misi**.
- Aksesori digambar dengan kode (`scripts/cosmetics.gd`), bisa dipadukan dengan skin apa saja. Tombol "Putar karakter" memutar pratinjau.
- **Misi harian**: 3 misi per hari (kumpulkan koin, buka gerbang, selesaikan level, dst.), bonus 30 koin kalau semua selesai,
  serta hitungan hari beruntun. Misi diacak dari tanggal perangkat. Tidak ada kotak undian atau pembelian uang asli.

## Yang ada sejak v5

### Animasi dan efek (paket 1)
- Pemain bernapas dan bergoyang saat berjalan, debu muncul di kaki, berkedip merah saat terluka.
- Gerbang yang harus dituju bercahaya emas; pintu terangkat saat terbuka.
- Efek ledakan partikel saat ambil batu, koin, dan power-up; teks melayang (+koin, combo, nama power-up).
- Layar bergetar saat terluka; tepi layar memerah saat mumi dekat (peringatan bahaya).
- Obor berkedip, kunang-kunang di menu, tombol membesar saat disentuh mouse.
- Layar menang: konfeti, bintang muncul satu per satu. Game over: skor dan rekor.
- Suara: 19 efek suara dan 2 musik (tenang, dan tegang saat mumi mendekat). Semuanya dibuat dengan kode (sintesis),
  jadi anggap sebagai suara sementara. Ganti file di `assets/audio/` kalau punya suara yang lebih bagus (nama file harus sama).

### Tantangan (paket 2)
| Level | Nama | Soal | Gelap | Mumi | Jebakan duri | Waktu per gerbang |
|---|---|---|---|---|---|---|
| 1 | Halaman Candi | `_+_`, `_-_`, `_+_-_` | tidak | tidak | 0 | 120 dtk |
| 2 | Lorong Gelap | `_*_`, `_/_`, `_*_/_` | ya | tidak | 1 | 110 dtk |
| 3 | Ruang Mumi | `_*_+_`, `_-_/_`, `(_+_)*_` | tidak | ya | 1 | 100 dtk |
| 4 | Lorong Duri | 4 angka (`_+_*_-_` dst.) | tidak | ya, lebih cepat | 3 | 130 dtk |
| 5 | Penjaga Kuil | 4-5 angka dan kurung | ya | ya, paling cepat | 2 | 150 dtk |

- **Duri**: naik turun bergantian. Berkedip merah sekitar 0,7 detik sebelum naik. Kena duri = nyawa -1 (lalu kebal sebentar).
- **Power-up** (muncul di labirin): Sepatu Kilat (lari lebih cepat 6 dtk), Es (mumi dan duri membeku 6 dtk),
  Perisai (kebal duri dan mumi 8 dtk), Jam (+20 detik).
- **Mode Tantangan** (terbuka setelah Level 3): ronde demi ronde tanpa akhir, soal makin sulit, mumi makin cepat,
  duri makin banyak, waktu makin pendek. Mulai dengan 2 nyawa, +1 nyawa tiap selesai ronde (maks 3).
  Rekor ronde dan skor tertinggi disimpan.

## Daftar scene (untuk dijelaskan ke dosen)
| Scene | Isi |
|---|---|
| main_menu/main_menu.tscn | Gambar menu dan 3 tombol |
| ui/intro_game.tscn, ui/tutorial_game.tscn | Cerita dan cara bermain |
| ui/level_select.tscn, ui/shop.tscn, ui/item_card.tscn | Pilih level / Mode Tantangan, toko (skin, topi, punggung, jejak) dan misi harian; kartu barang |
| gameplay/gameplay.tscn | **Satu scene besar berisi 141 node**: seluruh permainan |
| gameplay/stone.tscn, coin.tscn, powerup.tscn, trap.tscn | Scene kecil yang dimunculkan oleh kode berkali-kali di labirin |

Isi gameplay.tscn (semua langsung terlihat di panel Scene):
- **World**: `Maze` (TileMapLayer), `Gate1`-`Gate3`, `Exit`, `Pickups`, `Traps`, `Fx`, `Mummy`,
  `Player` (AnimatedSprite2D, CollisionShape2D, Camera2D, Torch, Dust, Shield), `Darkness`.
- **HUD**: TopBar (Hearts, CoinLabel, TimeLabel, PuzzleLabel, BagLabel, PauseButton), GateTimer (Bar, Text),
  PowerBar (Speed, Freeze, Shield), ComboLabel, Banner, ModeLabel, PromptLabel, MessageLabel,
  DangerVignette (tepi merah), DamageFlash.
- **GatePanel**: papan teka-teki (Equation, Stones 1-9, Feedback, tombol-tombol).
- **PauseMenu, VictoryScreen, GameOver**: disembunyikan; klik ikon mata untuk melihatnya.
- Labirin di editor hanya CONTOH; saat dimainkan labirin, gerbang, pintu keluar, jebakan, dan power-up diacak ulang.
  `Pickups` dan `Traps` kosong di editor karena isinya muncul saat game berjalan.
- Sambungan sinyal bisa dilihat di tab **Signals**.

## Fungsi script
| File | Tugas |
|---|---|
| scripts/data.gd | Autoload: data 5 level, Mode Tantangan, skin, aksesori, misi harian, koin, simpan/muat |
| scripts/cosmetics.gd | Menggambar topi, punggung, jubah, dan jejak dengan kode |
| scripts/sfx.gd | Autoload: efek suara, musik, mute, suara klik tombol otomatis |
| scripts/puzzle.gd | Membuat soal (pola tetap dan pola acak untuk Level 4-5 dan Tantangan), menghitung jawaban, tips |
| scripts/maze.gd | Labirin acak dan pencarian jalur |
| scripts/fx.gd | Efek visual: partikel, teks melayang, konfeti, getar layar |
| scenes/gameplay/gameplay.gd | Mengatur jalannya permainan: timer, combo, jebakan, power-up, mode tantangan |
| scenes/gameplay/gate.gd, hud.gd, gate_panel.gd, pause_menu.gd, victory_screen.gd, game_over.gd, mummy.gd, pickup.gd, trap.gd | Script untuk node di dalam gameplay.tscn |
| scenes/Player/player.gd | Script node Player |
| scenes/ui/stars.gd | Script baris bintang |

## Mengubah sendiri
- Posisi tombol, teks, warna: pilih node-nya di scene, lalu ubah di Inspector.
- Gaya tombol dan panel: assets/theme.tres.
- Kesulitan tiap level (waktu, jumlah duri, kecepatan mumi, gelap/terang): `LEVELS` di data.gd.
- Kesulitan Mode Tantangan: fungsi `level_info` di data.gd. Nyawa awal: `CHALLENGE_HEARTS`.
- Harga dan rarity skin/aksesori/jejak: `SKINS`, `HEADS`, `BACKS`, `TRAILS` di data.gd. Misi harian: `MISSION_POOL`, `MISSIONS_PER_DAY`, `MISSION_BONUS`.
- Waktu duri naik/turun: `DOWN_TIME`, `WARN_TIME`, `UP_TIME` di trap.gd.
- Lama power-up: `POWER_TIME` di gameplay.gd. Jumlah batu pengecoh: `EXTRA_STONES`. Jendela combo: `COMBO_WINDOW`.
- Kecepatan pemain: `BASE_SPEED` di scenes/Player/player.gd.

## Kemungkinan pertanyaan dosen
**Apa unsur edukasinya?** Pemain menyusun sendiri persamaan, bukan menebak pilihan ganda.
Yang dilatih: operasi hitung, urutan operasi (kali/bagi dulu), dan kurung. Level 4-5 melatih ekspresi dengan banyak angka.
Waktu per gerbang melatih berhitung cepat. Saat salah, hasil hitungan dan tips ditampilkan.

**Bagaimana labirinnya dibuat?** Algoritma *recursive backtracker*: berjalan ke petak acak yang belum
dikunjungi, mundur kalau buntu, sampai semua petak terhubung. Lalu beberapa dinding dibuka agar ada jalan memutar.

**Bagaimana mumi mengejar?** *Breadth-First Search* (BFS) mencari jalur terpendek dari mumi ke pemain.

**Apakah teka-teki selalu bisa diselesaikan?** Ya. Angka jawaban dibuat dulu, hasilnya dihitung,
lalu batu jawaban diletakkan di labirin bersama batu pengecoh. Susunan lain yang hasilnya benar juga diterima.
Untuk soal acak (Level 4-5), angka dipilih acak lalu soal dibuang kalau hasilnya negatif atau pembagiannya tidak habis.

**Bagaimana skin bekerja?** Tiap skin adalah satu set gambar jalan 4 arah (`assets/skins/<id>/`). Data.skin_frames membuat SpriteFrames dari gambar itu. Aksesori (topi, punggung, jejak) digambar kode di atasnya. Shader hanya dipakai untuk kilau Raja Emas.

## Rencana sisa waktu
- Mainkan semua level dan Mode Tantangan sendiri. Kalau terlalu sulit atau mudah, ubah angka di `LEVELS` (data.gd).
- Minta 1-2 adik atau teman kecil mencoba, lihat bagian mana yang membingungkan.
- Pelajari puzzle.gd, data.gd, lalu gameplay.gd. Coba di komputer yang dipakai presentasi.

## Batasan yang perlu diketahui
- Musik dan efek suara dibuat dengan kode, belum didengar langsung oleh pembuatnya; kalau ada yang terdengar mengganggu, hapus atau ganti file-nya.
- Gambar skin dibuat dari penjelajah asli lewat pengeditan program, jadi kualitasnya perkiraan, bukan gambar tangan seniman. Aksesori pada topi tinggi (Penyihir, Ksatria Es) bisa tampak aneh.
- Misi harian memakai tanggal perangkat; mengubah tanggal komputer mengubah misinya.
- Tingkat kesulitan sudah diuji oleh program otomatis, belum oleh anak-anak sungguhan.
- Ubin labirin dan karakter mumi, batu, koin, duri, dan ikon power-up adalah gambar sederhana buatan baru; bisa diganti.
