extends CanvasLayer
## Layar menang.

signal next_pressed
signal restart_pressed
signal levels_pressed

const CONTENT := "Center/Board/Content/"


func open(stars: int, summary: String, equations: Array, last: bool) -> void:
	get_node(CONTENT + "Title").text = "RELIK DITEMUKAN!" if last else "LEVEL SELESAI!"
	get_node(CONTENT + "Stars").set_count(stars)
	get_node(CONTENT + "Summary").text = summary
	get_node(CONTENT + "Equations").text = "\n".join(equations)
	get_node(CONTENT + "NextButton").visible = not last
	show()


func _on_next_button_pressed() -> void:
	next_pressed.emit()


func _on_restart_button_pressed() -> void:
	restart_pressed.emit()


func _on_levels_button_pressed() -> void:
	levels_pressed.emit()
