extends Control
## Pilih level.

const CONTENT := "Center/Board/Content/"


func _ready() -> void:
	get_node(CONTENT + "CoinLabel").text = "Koin: %d" % Data.coins
	for i in Data.LEVELS.size():
		var card := get_node(CONTENT + "Cards/Level%d" % (i + 1))
		card.get_node("NameLabel").text = Data.LEVELS[i]["name"]
		card.get_node("DescLabel").text = Data.LEVELS[i]["desc"]
		card.get_node("Stars").set_count(Data.stars[i])
		var best: float = Data.best_time[i]
		var text := "%02d:%02d" % [int(best) / 60, int(best) % 60] if best > 0 else "-"
		card.get_node("BestLabel").text = "Waktu terbaik: " + text
		var button: Button = card.get_node("PlayButton")
		button.disabled = i >= Data.unlocked
		button.text = "Terkunci" if button.disabled else "Main"


func _on_play_button_pressed(index: int) -> void:
	Data.current_level = index
	get_tree().change_scene_to_file("res://scenes/gameplay/gameplay.tscn")


func _on_shop_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/shop.tscn")


func _on_menu_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu/main_menu.tscn")
