extends Control
## Menu utama.

const UI = preload("res://scripts/ui.gd")


func _ready() -> void:
	UI.background(self, "res://assets/ui/Math Maze_ The Lost Temple.png")
	UI.hotspot(self, Rect2(469, 367, 344, 54), func(): get_tree().change_scene_to_file("res://scenes/intro.tscn"))
	UI.hotspot(self, Rect2(478, 459, 328, 52), func(): get_tree().change_scene_to_file("res://scenes/howto.tscn"))
	UI.hotspot(self, Rect2(477, 547, 328, 52), func(): get_tree().quit())
