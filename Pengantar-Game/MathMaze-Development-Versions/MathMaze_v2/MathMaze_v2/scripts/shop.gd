extends Control
## Toko skin: tukar koin dengan warna pakaian.

const UI = preload("res://scripts/ui.gd")
const Player = preload("res://scripts/player.gd")


func _ready() -> void:
	UI.background(self, "res://assets/ui/Math Maze_ The Lost Temple.png", 0.65)
	var v := UI.centered(self, 1080)
	v.add_child(UI.label("TOKO SKIN", 36, UI.GOLD))
	v.add_child(UI.label("Koinmu: %d" % Data.coins, 24))
	var row := UI.hbox(14)
	v.add_child(row)
	for i in Data.SKINS.size():
		var info: Dictionary = Data.SKINS[i]
		var card := UI.vbox(8)
		card.custom_minimum_size.x = 196
		row.add_child(card)
		var picture := TextureRect.new()
		picture.texture = load("res://assets/characters/frames/walk_down.png")
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.custom_minimum_size = Vector2(180, 220)
		picture.material = Data.skin_material(i)
		card.add_child(picture)
		card.add_child(UI.label(info["name"], 22, UI.GOLD))
		var text := "%d koin" % info["price"]
		if Data.skin == i:
			text = "Dipakai"
		elif Data.owned.has(i):
			text = "Pakai"
		var b := UI.button(text, _choose.bind(i), 180)
		b.disabled = Data.skin == i or (not Data.owned.has(i) and Data.coins < info["price"])
		card.add_child(b)
	var back := UI.button("Kembali", func(): get_tree().change_scene_to_file("res://scenes/level_select.tscn"))
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(back)


func _choose(index: int) -> void:
	if Data.buy_or_use_skin(index):
		get_tree().reload_current_scene()
