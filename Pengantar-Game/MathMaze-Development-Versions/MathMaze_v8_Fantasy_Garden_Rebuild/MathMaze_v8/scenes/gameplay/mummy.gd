extends Node2D
## Mumi penjaga kuil: mengejar pemain di bagian labirin yang sama.

signal caught

const TILE := 64

var speed := 105.0           # lebih lambat dari pemain, jadi bisa dihindari
var maze
var target: Node2D
var section := 0
var wait := 0.0
var frozen := false          # dibekukan oleh power-up es
var next_cell := Vector2i.ZERO
var t := 0.0

@onready var sprite: Sprite2D = $Sprite2D


# Muncul di petak terjauh dari pemain, lalu diam sebentar.
func respawn(new_section: int, seconds: float) -> void:
	section = new_section
	var best := Vector2i.ZERO
	var best_distance := -1.0
	for c in maze.section_cells(section):
		var d := center(c).distance_to(target.position)
		if d > best_distance:
			best_distance = d
			best = c
	position = center(best)
	next_cell = best
	wait = seconds


func center(c: Vector2i) -> Vector2:
	return Vector2(c) * TILE + Vector2(TILE, TILE) / 2.0


func _process(delta: float) -> void:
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

	var goal := Vector2i((target.position / TILE).floor())
	if position.distance_to(center(next_cell)) < 1.0:
		var here := next_cell
		if maze.in_section(goal, section):
			var path: Array = maze.find_path(here, goal, section)
			if not path.is_empty():
				next_cell = path[0]
	var before := position
	position = position.move_toward(center(next_cell), speed * delta)
	if absf(position.x - before.x) > 0.05:
		sprite.flip_h = position.x < before.x

	# berjalan terseok: memantul, miring, dan sedikit memipih
	sprite.position.y = -14.0 + sin(t * 11.0) * 3.0
	sprite.rotation = sin(t * 7.0) * 0.1
	sprite.scale = Vector2(1.0 + sin(t * 11.0) * 0.04, 1.0 - sin(t * 11.0) * 0.04)

	if position.distance_to(target.position) < 34.0:
		caught.emit()
