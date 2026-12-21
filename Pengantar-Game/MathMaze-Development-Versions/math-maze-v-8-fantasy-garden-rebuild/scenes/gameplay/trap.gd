extends Node2D
## Jebakan duri: bergantian bersembunyi, berkedip merah (peringatan), lalu keluar.

signal popped

const DOWN_TIME := 2.0
const WARN_TIME := 0.7
const UP_TIME := 1.1

var phase := 0.0
var frozen := false
var was_up := false


func _ready() -> void:
	phase = randf() * (DOWN_TIME + UP_TIME)


func is_up() -> bool:
	return phase >= DOWN_TIME and not frozen


func is_warning() -> bool:
	return phase >= DOWN_TIME - WARN_TIME and phase < DOWN_TIME and not frozen


func _process(delta: float) -> void:
	if not frozen:
		phase = fmod(phase + delta, DOWN_TIME + UP_TIME)
	var up := is_up()
	if up and not was_up:
		popped.emit()
	was_up = up
	queue_redraw()


func _draw() -> void:
	var ice := frozen
	var plate := Color("#3b2f26") if not ice else Color("#476d86")
	draw_rect(Rect2(-25, -4, 50, 30), plate)
	draw_rect(Rect2(-25, -4, 50, 30), Color("#1b130d") if not ice else Color("#bfe9ff"), false, 2.0)
	var height := 0.0
	if is_up():
		height = clampf((phase - DOWN_TIME) / 0.07, 0.0, 1.0)
	elif is_warning():
		height = 0.16 + 0.07 * sin(phase * 50.0)
		draw_rect(Rect2(-25, -4, 50, 30), Color(1, 0.2, 0.1, 0.35 + 0.25 * sin(phase * 40.0)))
	for i in 3:
		var x := -16.0 + i * 16.0
		var tip := 20.0 - 40.0 * height
		var spike := PackedVector2Array([Vector2(x - 6, 20), Vector2(x + 6, 20), Vector2(x, tip)])
		draw_colored_polygon(spike, Color("#d9e1e8") if not ice else Color("#e8f8ff"))
		draw_polyline(PackedVector2Array([Vector2(x - 6, 20), Vector2(x, tip), Vector2(x + 6, 20)]), Color("#2b2b33"), 1.5)
