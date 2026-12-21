extends Control
## Toko skin: tukar koin dengan warna pakaian.

const Fx = preload("res://scripts/fx.gd")
const CONTENT := "Center/Board/Content/"


func _ready() -> void:
	_refresh()


func _refresh() -> void:
	get_node(CONTENT + "CoinLabel").text = "Koinmu: %d" % Data.coins
	for i in Data.SKINS.size():
		var info: Dictionary = Data.SKINS[i]
		var card := get_node(CONTENT + "Cards/Skin%d" % (i + 1))
		card.get_node("Picture").material = Data.skin_material(i)
		card.get_node("NameLabel").text = info["name"]
		var button: Button = card.get_node("BuyButton")
		button.text = "%d koin" % info["price"]
		if Data.skin == i:
			button.text = "Dipakai"
		elif Data.owned.has(i):
			button.text = "Pakai"
		button.disabled = Data.skin == i or (not Data.owned.has(i) and Data.coins < info["price"])


func _on_buy_button_pressed(index: int) -> void:
	var was_owned: bool = Data.owned.has(index)
	if Data.buy_or_use_skin(index):
		if not was_owned:
			Sfx.play("powerup")
		_refresh()
		Fx.pop(get_node(CONTENT + "Cards/Skin%d/Picture" % (index + 1)), 1.15, 0.3)


func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/level_select.tscn")
