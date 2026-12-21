extends RefCounted
## Membaca map satu level (scenes/maps/levelN.tscn) lalu membuat grid jalan
## untuk menaruh benda dan untuk mumi. Tembok cukup diubah di scene map.

const SIZE := Vector2(2240, 1260)
const CELL := 16
const CLEARANCE := 13.0      # jarak minimal pusat petak ke tembok

var grid := AStarGrid2D.new()
var cells: Array[Vector2i] = []   # petak yang bisa dicapai dari titik awal


func build(map: Node2D) -> void:
	grid.region = Rect2i(Vector2i.ZERO, Vector2i((SIZE / CELL).ceil()))
	grid.cell_size = Vector2(CELL, CELL)
	grid.offset = Vector2(CELL, CELL) / 2.0
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	grid.update()
	grid.fill_solid_region(grid.region, false)

	var walls := _wall_polygons(map.get_node("Walls"))
	for x in grid.region.size.x:
		for y in grid.region.size.y:
			var c := Vector2i(x, y)
			if _blocked(center(c), walls):
				grid.set_point_solid(c)

	# Hanya petak yang tersambung dengan titik awal yang dipakai
	cells.clear()
	var first := nearest_free(map.get_node("Start").position)
	var seen := {first: true}
	var queue: Array[Vector2i] = [first]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_back()
		cells.append(cell)
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next: Vector2i = cell + d
			if grid.region.has_point(next) and not grid.is_point_solid(next) and not seen.has(next):
				seen[next] = true
				queue.append(next)


func _wall_polygons(body: Node2D) -> Array:
	var result: Array = []
	for node in body.get_children():
		if node is CollisionShape2D and node.disabled:
			continue
		var points := PackedVector2Array()
		if node is CollisionPolygon2D:
			points = node.polygon
		elif node is CollisionShape2D and node.shape is RectangleShape2D:
			var h: Vector2 = node.shape.size / 2.0
			points = PackedVector2Array([-h, Vector2(h.x, -h.y), h, Vector2(-h.x, h.y)])
		else:
			continue
		result.append(body.transform * node.transform * points)
	return result


func _blocked(point: Vector2, walls: Array) -> bool:
	for polygon: PackedVector2Array in walls:
		if Geometry2D.is_point_in_polygon(point, polygon):
			return true
		for i in polygon.size():
			var near := Geometry2D.get_closest_point_to_segment(point, polygon[i], polygon[(i + 1) % polygon.size()])
			if near.distance_to(point) < CLEARANCE:
				return true
	return false


func center(c: Vector2i) -> Vector2:
	return Vector2(c) * CELL + Vector2(CELL, CELL) / 2.0


func cell_of(point: Vector2) -> Vector2i:
	return Vector2i((point / CELL).floor()).clamp(Vector2i.ZERO, grid.region.size - Vector2i.ONE)


func nearest_free(point: Vector2) -> Vector2i:
	var best := Vector2i.ZERO
	var best_distance := INF
	for x in grid.region.size.x:
		for y in grid.region.size.y:
			var c := Vector2i(x, y)
			var d := center(c).distance_squared_to(point)
			if d < best_distance and not grid.is_point_solid(c):
				best = c
				best_distance = d
	return best


# Jalur terpendek tanpa petak awal, dipakai mumi untuk mengejar pemain.
func find_path(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	var path := grid.get_id_path(from, to)
	if not path.is_empty():
		path.pop_front()
	return path
