extends Control
## Cara bermain.

const UI = preload("res://scripts/ui.gd")

const STEPS := [
	["Bergerak", "Tombol W A S D atau panah."],
	["Baca teka-teki gerbang", "Lihat di bagian atas layar, misalnya  ? × ? + ? = 29."],
	["Kumpulkan batu angka", "Sentuh batu di labirin. Tidak semua batu perlu dipakai."],
	["Buka gerbang", "Dekati gerbang, tekan E, lalu susun batu ke dalam kotak."],
	["Jaga nyawa", "Susunan yang salah mengurangi 1 hati."],
	["Koin dan skin", "Ambil koin, lalu tukar dengan warna baju baru."],
	["Awas mumi", "Di level 3, tertangkap mumi membuat batumu terjatuh."],
]


func _ready() -> void:
	UI.background(self, "res://assets/ui/Pixel Temple Mission Intro.png", 0.55)
	var v := UI.centered(self, 860)
	v.add_child(UI.label("CARA BERMAIN", 36, UI.GOLD))
	for i in STEPS.size():
		var line := UI.label("%d. %s: %s" % [i + 1, STEPS[i][0], STEPS[i][1]], 21)
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		v.add_child(line)
	v.add_child(UI.button("Menu Utama", func(): get_tree().change_scene_to_file("res://scenes/menu.tscn")))
