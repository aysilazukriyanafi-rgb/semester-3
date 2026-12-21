extends RefCounted
## Membuat labirin acak yang terbagi menjadi 3 bagian, dipisahkan gerbang.

const SECTION := 10          # lebar satu bagian (9 petak + 1 dinding)
const WIDTH := 35
const HEIGHT := 13

var floor_cells := {}        # Vector2i -> true
var gates: Array[Vector2i] = []
var start := Vector2i(1, 11)
var exit := Vector2i(33, 5)


func generate() -> void:
	floor_cells.clear()
	gates.clear()
	for s in 3:
		_carve(s)
		_add_loops(s, 6)
	# Satu pintu di dinding kanan tiap bagian
	for s in 3:
		var gate := Vector2i((s + 1) * SECTION, 1 + 2 * randi_range(0, 5))
		gates.append(gate)
		floor_cells[gate] = true
	# Ruang keluar di belakang gerbang ketiga
	exit = Vector2i(33, gates[2].y)
	for x in range(31, 34):
		floor_cells[Vector2i(x, gates[2].y)] = true


# Algoritma "recursive backtracker": semua petak pasti saling terhubung.
func _carve(s: int) -> void:
	var first := Vector2i(s * SECTION + 1, 1)
	var stack: Array[Vector2i] = [first]
	floor_cells[first] = true
	while not stack.is_empty():
		var cell: Vector2i = stack.back()
		var choices: Array[Vector2i] = []
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next: Vector2i = cell + d * 2
			if in_section(next, s) and not floor_cells.has(next):
				choices.append(next)
		if choices.is_empty():
			stack.pop_back()
			continue
		var chosen: Vector2i = choices.pick_random()
		floor_cells[(cell + chosen) / 2] = true
		floor_cells[chosen] = true
		stack.append(chosen)


# Membuka beberapa dinding tambahan supaya ada jalan memutar (untuk kabur).
func _add_loops(s: int, count: int) -> void:
	var walls: Array[Vector2i] = []
	for x in range(s * SECTION + 1, s * SECTION + 10):
		for y in range(1, HEIGHT - 1):
			var c := Vector2i(x, y)
			if not floor_cells.has(c) and (x - s * SECTION + y) % 2 == 1:
				walls.append(c)
	walls.shuffle()
	for i in min(count, walls.size()):
		floor_cells[walls[i]] = true


func in_section(c: Vector2i, s: int) -> bool:
	return c.x > s * SECTION and c.x < (s + 1) * SECTION and c.y > 0 and c.y < HEIGHT - 1


func section_cells(s: int) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for c in floor_cells:
		if in_section(c, s):
			cells.append(c)
	return cells


# Jalur terpendek (BFS), dipakai mumi untuk mengejar pemain.
func find_path(from: Vector2i, to: Vector2i, s: int) -> Array[Vector2i]:
	var came := {from: from}
	var queue: Array[Vector2i] = [from]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_front()
		if cell == to:
			break
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next: Vector2i = cell + d
			if floor_cells.has(next) and in_section(next, s) and not came.has(next):
				came[next] = cell
				queue.append(next)
	var path: Array[Vector2i] = []
	if not came.has(to):
		return path
	var step := to
	while step != from:
		path.push_front(step)
		step = came[step]
	return path
