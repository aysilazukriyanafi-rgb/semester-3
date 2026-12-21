extends Node2D
## Mumi penjaga kuil: mengejar pemain di bagian labirin yang sama.

signal caught

const SPEED := 105.0         # lebih lambat dari pemain, jadi bisa dihindari
const TILE := 64

var maze
var target: Node2D
var section := 0
var wait := 0.0
var next_cell := Vector2i.ZERO


func _ready() -> void:
	var sprite := Sprite2D.new()
	sprite.texture = preload("res://assets/characters/mummy.png")
	sprite.position = Vector2(0, -14)
	add_child(sprite)
	z_index = 2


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
	if wait > 0.0:
		wait -= delta
		modulate.a = 0.45
		return
	modulate.a = 1.0

	var goal := Vector2i((target.position / TILE).floor())
	if position.distance_to(center(next_cell)) < 1.0:
		var here := next_cell
		if maze.in_section(goal, section):
			var path: Array = maze.find_path(here, goal, section)
			if not path.is_empty():
				next_cell = path[0]
	position = position.move_toward(center(next_cell), SPEED * delta)

	if position.distance_to(target.position) < 34.0:
		caught.emit()
