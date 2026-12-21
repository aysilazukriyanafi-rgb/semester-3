# Math Maze: The Lost Temple — Rencana Revisi Visual

## Arah visual yang disepakati
- Identitas karakter tetap: anak penjelajah kuil dengan topi, ransel, dan perlengkapan arkeolog.
- Gaya visual: HD 2D ilustratif, bukan pixel art.
- Tema: petualangan kuil kuno Nusantara, batu candi, akar, lumut, ukiran, obor, dan cahaya emas.
- Sistem permainan yang sudah ada tetap dipertahankan selama revisi aset.

## Temuan dari proyek yang dikirim
1. `scenes/Player/player.gd` menambahkan rotasi dan perubahan skala ketika berjalan. Efek ini berpotensi membuat gerakan terlihat goyah jika frame sprite sendiri sudah memiliki gerak.
2. `gameplay.tscn` memakai dua frame untuk arah bawah, kiri, kanan, dan tiga frame untuk arah atas. Pose dan ritmenya belum seragam.
3. `assets/tiles/atlas.png` berukuran 256×64 dan hanya menyediakan empat tile 64×64: lantai, bayangan lantai, dinding, dan dedaunan. Ini terlalu sedikit untuk membentuk variasi sudut, tepi, sambungan, dan dekorasi yang rapi.
4. `scripts/maze.gd` membangkitkan labirin secara acak dan `gameplay.gd` memilih tile berdasarkan tetangga atas/bawah. Karena itu susunan jalur berubah-ubah, sedangkan variasi tile yang tersedia sangat terbatas.
5. `scripts/data.gd` dan `shaders/skin.gdshader` mewarnai ulang bagian pakaian. Sistem ini belum mengganti kostum atau aksesori secara nyata.

## Tahap aset karakter
Buat satu set karakter dasar dengan empat arah (bawah, kiri, kanan, atas), pose idle dan siklus jalan yang konsisten. Setiap frame harus:
- memakai kanvas dan titik pijak yang sama;
- menjaga ukuran kepala, badan, topi, dan ransel;
- menjaga posisi pusat tubuh agar sprite tidak meloncat saat frame berganti;
- mempunyai siluet dan pencahayaan yang konsisten;
- diekspor sebagai PNG transparan tanpa bayangan latar yang menyatu dengan gambar.

## Rancangan lima kostum
1. Penjelajah Kuil — kostum khaki, topi arkeolog, ransel dan kompas.
2. Penjaga Samudra — jaket biru, syal toska, ornamen laut.
3. Penjelajah Rimba — pakaian hijau, aksesori daun dan perlengkapan hutan.
4. Ksatria Anggrek — mantel ungu dan ornamen anggrek.
5. Pewaris Relik — kostum emas dengan detail ukiran candi.

Setiap kostum harus mempunyai empat arah dan animasi yang sama. Jangan memakai hue shader sebagai pengganti kostum final.

## Rancangan tileset lingkungan
Ganti atlas empat tile dengan tileset modular yang mempunyai:
- lantai utama dan variasi lantai;
- lantai bayangan/tepi;
- dinding lurus horizontal dan vertikal;
- empat sudut dinding dan empat ujung dinding;
- sambungan T dan persimpangan;
- ornamen dinding, lumut, akar, retakan, dan ubin khusus;
- dekorasi non-collision seperti pot, obor, prasasti, tanaman, dan puing.

Pisahkan tile collision dari dekorasi. Jalur yang bisa dilalui harus mudah dibedakan dari dinding. Untuk hasil yang lebih terarah, gunakan layout labirin yang ditentukan/diuji, bukan sepenuhnya acak.

## Revisi teknis yang sudah diterapkan pada paket ini
`scenes/Player/player.gd` diperbarui untuk:
- menghapus rotasi dan pembesaran/pengecilan sprite saat berjalan;
- memilih animasi berdasarkan arah dominan gerakan;
- mengembalikan karakter ke frame pertama ketika berhenti;
- menjaga efek debu hanya aktif saat bergerak;
- mempertahankan node Torch, Dust, Shield, efek terluka, dan shader skin lama agar proyek tetap kompatibel.

## Belum diubah
- Atlas tileset dan logika pembentukan labirin belum diganti.
- Aset sprite kostum final belum dipasang.
- Sistem toko masih menggunakan shader warna sampai semua sprite kostum tersedia.
- Animasi mumi, gerbang, power-up, dan UI belum disentuh.

## Urutan pengerjaan berikutnya
1. Uji script pemain baru di Godot.
2. Finalisasi sprite karakter dasar dengan PNG transparan dan frame konsisten.
3. Pasang sprite dasar ke `SpriteFrames` dan sesuaikan skala/titik pijak.
4. Buat empat kostum lain dengan template animasi yang sama.
5. Bangun atlas lingkungan modular dan perbaiki generator/layout labirin.
6. Poles animasi mumi, gerbang, obor, pickup, dan HUD.
