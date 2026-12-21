extends CanvasLayer
## Menu jeda.

signal resume_pressed
signal restart_pressed
signal menu_pressed


func _on_resume_button_pressed() -> void:
	resume_pressed.emit()


func _on_restart_button_pressed() -> void:
	restart_pressed.emit()


func _on_menu_button_pressed() -> void:
	menu_pressed.emit()
