extends Control
## Pilih level.

const UI = preload("res://scripts/ui.gd")


func _ready() -> void:
	UI.background(self, "res://assets/ui/Math Maze_ The Lost Temple.png", 0.65)
	var v := UI.centered(self, 960)
	v.add_child(UI.label("PILIH LEVEL", 36, UI.GOLD))
	v.add_child(UI.label("Koin: %d" % Data.coins, 22))
	var row := UI.hbox(18)
	v.add_child(row)
	for i in Data.LEVELS.size():
		var info: Dictionary = Data.LEVELS[i]
		var card := UI.vbox(10)
		card.custom_minimum_size.x = 290
		row.add_child(card)
		card.add_child(UI.label("Level %d" % (i + 1), 26, UI.GOLD))
		card.add_child(UI.label(info["name"], 22))
		var desc := UI.label(info["desc"], 17)
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.custom_minimum_size = Vector2(280, 52)
		card.add_child(desc)
		card.add_child(UI.star_row(Data.stars[i]))
		var best: float = Data.best_time[i]
		card.add_child(UI.label("Waktu terbaik: " + (UI.time_text(best) if best > 0 else "-"), 16))
		var b := UI.button("Main" if i < Data.unlocked else "Terkunci", _play.bind(i), 200)
		b.disabled = i >= Data.unlocked
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		card.add_child(b)
	var bottom := UI.hbox(18)
	v.add_child(bottom)
	bottom.add_child(UI.button("Toko Skin", func(): get_tree().change_scene_to_file("res://scenes/shop.tscn")))
	bottom.add_child(UI.button("Menu Utama", func(): get_tree().change_scene_to_file("res://scenes/menu.tscn")))


func _play(index: int) -> void:
	Data.current_level = index
	get_tree().change_scene_to_file("res://scenes/level.tscn")
