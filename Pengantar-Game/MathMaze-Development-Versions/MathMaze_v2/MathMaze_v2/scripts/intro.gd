extends Control
## Cerita pembuka.

const UI = preload("res://scripts/ui.gd")


func _ready() -> void:
	UI.background(self, "res://assets/ui/Pixel Temple Mission Intro.png")
	UI.hotspot(self, Rect2(505, 512, 270, 48), func(): get_tree().change_scene_to_file("res://scenes/level_select.tscn"))
