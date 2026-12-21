extends Node2D
## Mumi penjaga kuil: mengejar pemain di seluruh map.

signal caught

var speed := 105.0           # lebih lambat dari pemain, jadi bisa dihindari
var map                     # LevelMap
var target: Node2D
var wait := 0.0
var frozen := false          # dibekukan oleh power-up es
var next_cell := Vector2i.ZERO
var t := 0.0

@onready var sprite: Sprite2D = $Sprite2D


# Muncul di petak terjauh dari pemain, lalu diam sebentar.
func respawn(seconds: float) -> void:
	var best := Vector2i.ZERO
	var best_distance := -1.0
	for c in map.cells:
		var d: float = map.center(c).distance_to(target.position)
		if d > best_distance:
			best_distance = d
			best = c
	position = map.center(best)
	next_cell = best
	wait = seconds


func _process(delta: float) -> void:
	if map == null:
		return
	t += delta
	if frozen:
		modulate = Color(0.55, 0.82, 1.0)
		return
	if wait > 0.0:
		wait -= delta
		modulate = Color(1, 1, 1, 0.45)
		sprite.position.y = -14.0 + sin(t * 3.0) * 3.0
		return
	modulate = Color.WHITE

	if position.distance_to(map.center(next_cell)) < 1.0:
		var path: Array = map.find_path(next_cell, map.cell_of(target.position))
		if not path.is_empty():
			next_cell = path[0]
	var before := position
	position = position.move_toward(map.center(next_cell), speed * delta)
	if absf(position.x - before.x) > 0.05:
		sprite.flip_h = position.x < before.x

	# berjalan terseok: memantul, miring, dan sedikit memipih
	sprite.position.y = -14.0 + sin(t * 11.0) * 3.0
	sprite.rotation = sin(t * 7.0) * 0.1
	sprite.scale = Vector2(1.0 + sin(t * 11.0) * 0.04, 1.0 - sin(t * 11.0) * 0.04)

	if position.distance_to(target.position) < 34.0:
		caught.emit()
