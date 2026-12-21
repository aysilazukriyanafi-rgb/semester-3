extends CanvasLayer
## Layar kalah.

signal restart_pressed
signal menu_pressed


func _on_restart_button_pressed() -> void:
	restart_pressed.emit()


func _on_menu_button_pressed() -> void:
	menu_pressed.emit()
