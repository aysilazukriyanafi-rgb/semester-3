extends CanvasLayer
## Layar kalah. Pada Mode Tantangan, skor ditampilkan di kotak tengah.

signal restart_pressed
signal menu_pressed


func open(challenge: bool, score: int, rounds_done: int, best_score: int, best_round: int) -> void:
	$ScoreBack.visible = challenge
	$ScoreText.visible = challenge
	if challenge:
		$ScoreText.text = "Selesai %d ronde   ·   Skor %d\nRekor: %d ronde   ·   Skor %d" % [rounds_done, score, best_round, best_score]
	show()
	Sfx.music("")
	Sfx.play("lose")
	for child in get_children():
		child.modulate.a = 0.0
		create_tween().tween_property(child, "modulate:a", 1.0, 0.6)


func _on_restart_button_pressed() -> void:
	restart_pressed.emit()


func _on_menu_button_pressed() -> void:
	menu_pressed.emit()
