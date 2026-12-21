extends Node2D
## Benda yang bisa diambil: batu angka (stone.tscn) atau koin (coin.tscn).

@export var is_coin := false
var value := 0
var time := randf() * TAU


func _ready() -> void:
	if not is_coin:
		$Picture/Number.text = str(value)


# Gerakan naik turun
func _process(delta: float) -> void:
	time += delta * 3.0
	$Picture.position.y = sin(time) * 3.0
