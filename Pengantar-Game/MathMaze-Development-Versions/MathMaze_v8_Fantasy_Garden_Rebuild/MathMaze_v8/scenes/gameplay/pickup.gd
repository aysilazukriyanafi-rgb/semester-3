extends Node2D
## Benda yang bisa diambil: batu angka, koin, atau power-up.
## Batu dan koin memakai scene sendiri (stone.tscn, coin.tscn, powerup.tscn).

@export var is_coin := false
var value := 0
var power := ""              # speed, freeze, shield, atau time
var time := randf() * TAU


func _ready() -> void:
	if power != "":
		$Picture.texture = load("res://assets/environment/pu_%s.png" % power)
	elif not is_coin:
		$Picture/Number.text = str(value)


# Gerakan naik turun
func _process(delta: float) -> void:
	time += delta * 3.0
	$Picture.position.y = sin(time) * 3.0
	if power != "":
		queue_redraw()


func _draw() -> void:
	if power == "":
		return
	var pulse := 28.0 + sin(time * 1.5) * 3.0
	draw_arc(Vector2.ZERO, pulse, 0.0, TAU, 36, Color(1, 1, 1, 0.55), 2.5)
	draw_arc(Vector2.ZERO, pulse + 4.0, 0.0, TAU, 36, Color(1, 0.95, 0.5, 0.25), 2.0)
