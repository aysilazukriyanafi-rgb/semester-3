extends Control
## Cerita pembuka.


func _on_next_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/level_select.tscn")
