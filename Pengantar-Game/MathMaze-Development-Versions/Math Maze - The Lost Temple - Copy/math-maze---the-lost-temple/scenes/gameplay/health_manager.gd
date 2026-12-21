
extends HBoxContainer

# ==============================
# PENGATURAN GAMBAR HATI
# ==============================

@export var heart_full: Texture2D
@export var heart_empty: Texture2D

# Scene menu utama
@export var main_menu_scene: PackedScene


# ==============================
# VARIABEL PERMAINAN
# ==============================

var nyawa: int = 3
var game_over: bool = false


# ==============================
# REFERENSI NODE
# ==============================

@onready var hearts: Array[TextureRect] = [
	$Heart1,
	$Heart2,
	$Heart3
]

@onready var game_over_panel: Control = $"../GameOverPanel"

@onready var main_lagi_button: Button = $"../GameOverPanel/Buttons/MainLagiButton"

@onready var kembali_menu_button: Button = $"../GameOverPanel/Buttons/KembaliMenuButton"


# ==============================
# SAAT PERMAINAN DIMULAI
# ==============================

func _ready() -> void:

	# Sembunyikan tampilan Game Over
	game_over_panel.hide()

	# Tampilkan jumlah hati awal
	update_hearts()

	# Hubungkan tombol Main Lagi
	main_lagi_button.pressed.connect(
		_on_main_lagi_pressed
	)

	# Hubungkan tombol Kembali ke Menu
	kembali_menu_button.pressed.connect(
		_on_kembali_menu_pressed
	)


# ==============================
# MENGURANGI NYAWA
# ==============================

func kurangi_nyawa() -> void:

	if game_over:
		return

	nyawa -= 1
	nyawa = max(nyawa, 0)

	update_hearts()

	print("Sisa nyawa: ", nyawa)

	if nyawa <= 0:
		tampilkan_game_over()


# ==============================
# MEMPERBARUI GAMBAR HATI
# ==============================

func update_hearts() -> void:

	for i in range(hearts.size()):

		if i < nyawa:
			hearts[i].texture = heart_full
		else:
			hearts[i].texture = heart_empty


# ==============================
# MENAMPILKAN GAME OVER
# ==============================

func tampilkan_game_over() -> void:

	game_over = true

	print("GAME OVER")

	game_over_panel.show()


# ==============================
# TOMBOL MAIN LAGI
# ==============================

func _on_main_lagi_pressed() -> void:

	get_tree().reload_current_scene()


# ==============================
# TOMBOL KEMBALI KE MENU
# ==============================

func _on_kembali_menu_pressed() -> void:

	if main_menu_scene != null:

		get_tree().change_scene_to_packed(
			main_menu_scene
		)

	else:

		push_error(
            "Main Menu Scene belum diatur di Inspector!"
		)


# ==============================
# CEK STATUS GAME OVER
# ==============================

func is_game_over() -> bool:

	return game_over
