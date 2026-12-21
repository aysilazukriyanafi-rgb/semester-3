
extends CanvasLayer

@onready var pause_button: Button = $PauseBackground/HBoxContainer/Pause

var timer_running: bool = true
var elapsed_time: float = 0.0

var pause_overlay: ColorRect


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	pause_button.process_mode = Node.PROCESS_MODE_ALWAYS

	pause_button.pressed.connect(pause_game)

	create_pause_menu()


func _process(delta: float) -> void:
	if timer_running and not get_tree().paused:
		elapsed_time += delta


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			if get_tree().paused:
				resume_game()
			else:
				pause_game()


func create_pause_menu() -> void:
	pause_overlay = ColorRect.new()
	pause_overlay.name = "PauseOverlay"
	pause_overlay.color = Color(0, 0, 0, 0.70)
	pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	pause_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	pause_overlay.hide()

	add_child(pause_overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.process_mode = Node.PROCESS_MODE_ALWAYS
	pause_overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(420, 350)
	panel.process_mode = Node.PROCESS_MODE_ALWAYS
	center.add_child(panel)

	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#302116")
	panel_style.border_color = Color("#D8AE62")
	panel_style.set_border_width_all(4)
	panel_style.set_corner_radius_all(18)
	panel_style.content_margin_left = 30
	panel_style.content_margin_right = 30
	panel_style.content_margin_top = 30
	panel_style.content_margin_bottom = 30

	panel.add_theme_stylebox_override("panel", panel_style)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 18)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "PERMAINAN DIJEDA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color("#E0B96E"))
	vbox.add_child(title)

	var resume_button := create_menu_button("Lanjutkan")
	vbox.add_child(resume_button)
	resume_button.pressed.connect(resume_game)

	var save_button := create_menu_button("Simpan Permainan")
	vbox.add_child(save_button)
	save_button.pressed.connect(save_game)

	var menu_button := create_menu_button("Menu Utama")
	vbox.add_child(menu_button)
	menu_button.pressed.connect(go_to_main_menu)


func create_menu_button(button_text: String) -> Button:
	var button := Button.new()
	button.text = button_text
	button.custom_minimum_size = Vector2(300, 55)
	button.process_mode = Node.PROCESS_MODE_ALWAYS

	button.add_theme_font_size_override("font_size", 22)
	button.add_theme_color_override("font_color", Color("#F5E8D2"))

	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#5B3D2A")
	normal.border_color = Color("#B88A52")
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(10)

	var hover := StyleBoxFlat.new()
	hover.bg_color = Color("#795438")
	hover.border_color = Color("#E0B96E")
	hover.set_border_width_all(3)
	hover.set_corner_radius_all(10)

	var pressed := StyleBoxFlat.new()
	pressed.bg_color = Color("#3D2A1D")
	pressed.border_color = Color("#D8AE62")
	pressed.set_border_width_all(3)
	pressed.set_corner_radius_all(10)

	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)

	return button


func pause_game() -> void:
	if get_tree().paused:
		return

	timer_running = false
	pause_overlay.show()
	get_tree().paused = true


func resume_game() -> void:
	pause_overlay.hide()
	get_tree().paused = false
	timer_running = true


func save_game() -> void:
	print("Sistem penyimpanan belum dibuat.")


func go_to_main_menu() -> void:
	get_tree().paused = false
	timer_running = false

	get_tree().change_scene_to_file(
		"res://scenes/main_menu/main_menu.tscn"
	)
