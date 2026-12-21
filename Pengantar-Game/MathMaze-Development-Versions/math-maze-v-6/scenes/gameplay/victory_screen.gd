extends CanvasLayer
## Layar menang (level biasa) atau ronde selesai (Mode Tantangan).

signal next_pressed
signal restart_pressed
signal levels_pressed

const Fx = preload("res://scripts/fx.gd")
const CONTENT := "Center/Board/Content/"


func open(stars: int, summary: String, equations: Array, last: bool, challenge := false, round_no := 1) -> void:
	var title: Label = get_node(CONTENT + "Title")
	var stars_node: Control = get_node(CONTENT + "Stars")
	var next_button: Button = get_node(CONTENT + "NextButton")
	if challenge:
		title.text = "RONDE %d SELESAI!" % round_no
		next_button.text = "Ronde Berikutnya"
		next_button.visible = true
	else:
		title.text = "RELIK DITEMUKAN!" if last else "LEVEL SELESAI!"
		next_button.text = "Level Berikutnya"
		next_button.visible = not last
	stars_node.visible = not challenge
	get_node(CONTENT + "RestartButton").visible = not challenge
	get_node(CONTENT + "Summary").text = summary
	get_node(CONTENT + "Equations").text = "\n".join(equations)
	show()
	Sfx.play("win")
	Fx.confetti(self)
	var board: Control = $Center/Board
	board.pivot_offset = board.get_combined_minimum_size() / 2.0
	board.scale = Vector2(0.7, 0.7)
	create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(board, "scale", Vector2.ONE, 0.4)
	if not challenge:
		stars_node.animate(stars)


func _on_next_button_pressed() -> void:
	next_pressed.emit()


func _on_restart_button_pressed() -> void:
	restart_pressed.emit()


func _on_levels_button_pressed() -> void:
	levels_pressed.emit()
