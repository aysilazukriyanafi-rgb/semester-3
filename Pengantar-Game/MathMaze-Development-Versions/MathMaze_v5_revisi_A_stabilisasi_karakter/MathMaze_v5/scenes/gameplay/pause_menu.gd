extends CanvasLayer
## Menu jeda.

signal resume_pressed
signal restart_pressed
signal menu_pressed

@onready var mute_button: Button = $Center/Board/Content/MuteButton


func _ready() -> void:
	visibility_changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	mute_button.text = "Suara: Mati (M)" if Sfx.muted else "Suara: Hidup (M)"


func _on_resume_button_pressed() -> void:
	resume_pressed.emit()


func _on_restart_button_pressed() -> void:
	restart_pressed.emit()


func _on_menu_button_pressed() -> void:
	menu_pressed.emit()


func _on_mute_button_pressed() -> void:
	Sfx.toggle_mute()
	_refresh()
