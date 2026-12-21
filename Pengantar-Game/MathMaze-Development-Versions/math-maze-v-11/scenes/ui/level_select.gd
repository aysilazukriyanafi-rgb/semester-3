extends Control
## Pilih level atau Mode Tantangan.

const CONTENT := "Center/Board/Content/"


func _ready() -> void:
	Sfx.music("calm")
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

	var claimable := Data.claimable_count()
	var shop_button: Button = get_node(CONTENT + "Bottom/ShopButton")
	shop_button.text = "Toko & Misi (%d)" % claimable if claimable > 0 else "Toko & Misi"

	var open_challenge: bool = Data.unlocked >= Data.CHALLENGE_UNLOCK
	var challenge_button: Button = get_node(CONTENT + "Bottom/ChallengeButton")
	challenge_button.disabled = not open_challenge
	challenge_button.text = "Mode Tantangan" if open_challenge else "Tantangan (selesaikan Level 3)"
	var info: Label = get_node(CONTENT + "ChallengeInfo")
	if Data.best_score > 0:
		info.text = "Rekor Mode Tantangan: %d ronde  ·  skor %d" % [Data.best_round, Data.best_score]
	else:
		info.text = "Mode Tantangan: ronde demi ronde, soal makin sulit, nyawa terbatas"


func _on_play_button_pressed(index: int) -> void:
	Data.start_level(index)
	get_tree().change_scene_to_file("res://scenes/gameplay/gameplay.tscn")


func _on_challenge_button_pressed() -> void:
	Data.start_challenge()
	get_tree().change_scene_to_file("res://scenes/gameplay/gameplay.tscn")


func _on_shop_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/shop.tscn")


func _on_menu_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu/main_menu.tscn")
