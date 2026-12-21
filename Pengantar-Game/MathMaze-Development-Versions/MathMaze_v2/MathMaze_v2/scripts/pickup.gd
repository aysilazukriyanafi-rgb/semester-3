extends Node2D
## Benda yang bisa diambil: batu angka atau koin.

var is_coin := false
var value := 0
var time := randf() * TAU


func _process(delta: float) -> void:
	time += delta * 3.0
	queue_redraw()


func _draw() -> void:
	var lift := Vector2(0, sin(time) * 3.0)
	if is_coin:
		draw_circle(lift, 12.0, Color("#8a5a00"))
		draw_circle(lift, 10.0, Color("#ffcc33"))
		draw_circle(lift, 5.0, Color("#ffe89a"))
		return
	draw_circle(lift, 23.0, Color("#2b1d12"))
	draw_circle(lift, 20.0, Color("#6f6a63"))
	draw_arc(lift, 17.0, 0.0, TAU, 32, Color("#5fe0d0"), 2.5)
	var font := ThemeDB.fallback_font
	var text := str(value)
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
	var pos := lift + Vector2(-width / 2.0, 8.0)
	draw_string_outline(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, 5, Color.BLACK)
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color.WHITE)
