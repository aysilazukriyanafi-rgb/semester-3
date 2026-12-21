extends Node2D
## Pengatur satu level: labirin, batu, gerbang, mumi, HUD, menang/kalah.

const UI = preload("res://scripts/ui.gd")
const Puzzle = preload("res://scripts/puzzle.gd")
const Maze = preload("res://scripts/maze.gd")
const Player = preload("res://scripts/player.gd")
const Mummy = preload("res://scripts/mummy.gd")
const Pickup = preload("res://scripts/pickup.gd")
const GatePanel = preload("res://scripts/gate_panel.gd")

const TILE := 64
const EXTRA_STONES := 3      # batu pengecoh di tiap bagian
const COINS_PER_SECTION := 4

var info: Dictionary
var maze = Maze.new()
var puzzles: Array = []
var gate_nodes: Array = []
var pickups: Array = []
var bag: Array = []
var gate_index := 0          # gerbang yang sedang dituju (0-2, 3 = semua terbuka)
var hearts := 3
var mistakes := 0
var gate_mistakes := 0       # kesalahan pada gerbang yang sedang dikerjakan
var coins_got := 0
var elapsed := 0.0
var finished := false
var equations: Array[String] = []

var player: CharacterBody2D
var mummy: Node2D
var gate_panel: CanvasLayer
var overlay: CanvasLayer     # layar jeda / menang / kalah

var heart_icons: Array[TextureRect] = []
var coin_label: Label
var time_label: Label
var puzzle_label: Label
var bag_label: Label
var prompt_label: Label
var message_label: Label
var message_time := 0.0


func _ready() -> void:
	get_tree().paused = false
	# Level tetap berjalan saat jeda agar Esc terbaca; dunia di dalamnya berhenti.
	process_mode = Node.PROCESS_MODE_ALWAYS
	info = Data.LEVELS[Data.current_level]
	maze.generate()
	_build_world()
	_build_hud()
	_say("Cari batu angka untuk membuka Gerbang 1!", 4.0)


# ---------- Membangun dunia ----------

func center(c: Vector2i) -> Vector2:
	return Vector2(c) * TILE + Vector2(TILE, TILE) / 2.0


func _build_world() -> void:
	var world := Node2D.new()
	world.name = "World"
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(world)

	var ground := Node2D.new()
	ground.draw.connect(_draw_maze.bind(ground))
	world.add_child(ground)

	var walls := StaticBody2D.new()
	world.add_child(walls)
	for x in Maze.WIDTH:
		for y in Maze.HEIGHT:
			if not maze.floor_cells.has(Vector2i(x, y)):
				walls.add_child(_box_shape(center(Vector2i(x, y))))

	# Teka-teki dan gerbang
	for s in 3:
		var pattern: String = info["patterns"][s]
		var data: Dictionary = Puzzle.generate(pattern)
		data["pattern"] = pattern
		data["hinted"] = false
		puzzles.append(data)
		gate_nodes.append(_make_gate(world, s))

	# Pintu keluar
	var temple := Sprite2D.new()
	temple.texture = preload("res://assets/environment/gerbang.png")
	temple.scale = Vector2(0.27, 0.27)
	temple.position = center(maze.exit) + Vector2(0, -34)
	world.add_child(temple)

	# Batu angka dan koin
	for s in 3:
		var cells := _free_cells(s)
		var numbers: Array = puzzles[s]["solution"].duplicate()
		var highest: int = max(9, numbers.max())
		for i in EXTRA_STONES:
			numbers.append(randi_range(2, highest))
		for n in numbers:
			_add_pickup(world, cells.pop_back(), s, false, n)
		for i in COINS_PER_SECTION:
			_add_pickup(world, cells.pop_back(), s, true, 1)

	player = Player.new()
	player.position = center(maze.start)
	player.z_index = 3
	world.add_child(player)

	var camera := Camera2D.new()
	camera.zoom = Vector2(1.25, 1.25)
	camera.limit_left = 0
	camera.limit_right = Maze.WIDTH * TILE
	camera.limit_top = -90              # ruang untuk HUD
	camera.limit_bottom = Maze.HEIGHT * TILE
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 8.0
	player.add_child(camera)

	if info["mummy"]:
		mummy = Mummy.new()
		mummy.maze = maze
		mummy.target = player
		mummy.caught.connect(_on_caught)
		world.add_child(mummy)
		mummy.respawn(0, 5.0)

	if info["dark"]:
		var darkness := CanvasModulate.new()
		darkness.color = Color(0.07, 0.07, 0.13)
		world.add_child(darkness)
		player.add_child(_light(3.6, 1.35))
		for gate in gate_nodes:
			gate.add_child(_light(1.5, 0.9))
		var exit_light := _light(2.0, 1.0)
		exit_light.position = center(maze.exit)
		world.add_child(exit_light)


func _draw_maze(ground: Node2D) -> void:
	var floor_tex := preload("res://assets/tiles/floor.png")
	var wall_tex := preload("res://assets/tiles/wall.png")
	var leaf_tex := preload("res://assets/tiles/leaf.png")
	ground.draw_rect(Rect2(0, -110, Maze.WIDTH * TILE, 110), Color("#12240f"))
	for x in Maze.WIDTH:
		for y in Maze.HEIGHT:
			var c := Vector2i(x, y)
			var pos := Vector2(c) * TILE
			if maze.floor_cells.has(c):
				ground.draw_texture(floor_tex, pos)
				if not maze.floor_cells.has(c + Vector2i.UP):
					ground.draw_rect(Rect2(pos, Vector2(TILE, 9)), Color(0, 0, 0, 0.22))
			elif maze.floor_cells.has(c + Vector2i.DOWN):
				ground.draw_texture(wall_tex, pos)
			else:
				ground.draw_texture(leaf_tex, pos)
				ground.draw_rect(Rect2(pos, Vector2(TILE, TILE)), Color(0, 0, 0, 0.2))


func _box_shape(pos: Vector2) -> CollisionShape2D:
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(TILE, TILE)
	shape.shape = rect
	shape.position = pos
	return shape


func _make_gate(world: Node2D, s: int) -> Node2D:
	var gate := Node2D.new()
	gate.position = center(maze.gates[s])
	world.add_child(gate)

	var body := StaticBody2D.new()
	body.name = "Body"
	body.add_child(_box_shape(Vector2.ZERO))
	gate.add_child(body)

	var door := ColorRect.new()
	door.name = "Door"
	door.color = Color("#5a3b1e")
	door.position = Vector2(-27, -30)
	door.size = Vector2(54, 62)
	gate.add_child(door)

	var arch := Sprite2D.new()
	arch.texture = preload("res://assets/environment/gerbang_kecil2.png")
	arch.scale = Vector2(0.3, 0.27)
	arch.position = Vector2(0, -16)
	gate.add_child(arch)

	var number := UI.label(str(s + 1), 30, UI.GOLD)
	number.name = "Number"
	number.position = Vector2(-27, -18)
	number.size = Vector2(54, 40)
	gate.add_child(number)
	return gate


func _light(scale_value: float, energy: float) -> PointLight2D:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	gradient.colors = PackedColorArray([Color(1, 0.86, 0.6, 1), Color(1, 0.72, 0.4, 0.6), Color(0, 0, 0, 0)])
	var tex := GradientTexture2D.new()
	tex.gradient = gradient
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 128
	tex.height = 128
	var light := PointLight2D.new()
	light.texture = tex
	light.texture_scale = scale_value
	light.energy = energy
	return light


# Petak lantai acak yang masih kosong dan tidak terlalu dekat pemain.
func _free_cells(s: int) -> Array[Vector2i]:
	var used := {}
	for p in pickups:
		used[Vector2i((p.position / TILE).floor())] = true
	var cells: Array[Vector2i] = []
	for c in maze.section_cells(s):
		var near_start: bool = c.distance_to(maze.start) < 3.0
		var near_player: bool = player != null and center(c).distance_to(player.position) < 200.0
		if not used.has(c) and not near_start and not near_player:
			cells.append(c)
	cells.shuffle()
	return cells


func _add_pickup(world: Node, c: Vector2i, s: int, is_coin: bool, value: int) -> void:
	var p := Pickup.new()
	p.is_coin = is_coin
	p.value = value
	p.position = center(c)
	p.z_index = 1
	p.set_meta("section", s)
	world.add_child(p)
	pickups.append(p)


# ---------- HUD ----------

func _build_hud() -> void:
	var hud := CanvasLayer.new()
	add_child(hud)

	var bar := UI.panel(10)
	bar.position = Vector2(10, 8)
	bar.size = Vector2(1260, 92)
	hud.add_child(bar)
	var row := UI.hbox(22)
	bar.add_child(row)

	var heart_row := UI.hbox(4)
	row.add_child(heart_row)
	for i in 3:
		var icon := TextureRect.new()
		icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		heart_row.add_child(icon)
		heart_icons.append(icon)

	var left := UI.vbox(2)
	left.custom_minimum_size.x = 120
	row.add_child(left)
	coin_label = UI.label("", 20, UI.GOLD)
	time_label = UI.label("", 18)
	left.add_child(coin_label)
	left.add_child(time_label)

	var middle := UI.vbox(2)
	middle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(middle)
	puzzle_label = UI.label("", 28, UI.GOLD)
	bag_label = UI.label("", 20)
	middle.add_child(puzzle_label)
	middle.add_child(bag_label)

	var pause := UI.button("Jeda (Esc)", _pause, 150, 18)
	pause.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(pause)

	prompt_label = UI.label("", 24)
	prompt_label.position = Vector2(0, 625)
	prompt_label.size = Vector2(1280, 34)
	message_label = UI.label("", 26, UI.GOLD)
	message_label.position = Vector2(0, 665)
	message_label.size = Vector2(1280, 36)
	for l in [prompt_label, message_label]:
		l.add_theme_color_override("font_outline_color", Color.BLACK)
		l.add_theme_constant_override("outline_size", 8)
		hud.add_child(l)
	_update_hud()


func _update_hud() -> void:
	for i in 3:
		heart_icons[i].texture = load("res://assets/ui/heart_%s1.png" % ("full" if i < hearts else "empty"))
	coin_label.text = "Koin: %d" % Data.coins
	if gate_index < 3:
		var p: Dictionary = puzzles[gate_index]
		puzzle_label.text = "Gerbang %d:   %s = %d" % [gate_index + 1, Puzzle.to_text(p["pattern"]), p["target"]]
		bag_label.text = "Tas: " + (",  ".join(bag.map(func(n): return str(n))) if not bag.is_empty() else "(kosong)")
	else:
		puzzle_label.text = "Semua gerbang terbuka!"
		bag_label.text = "Masuki kuil di ujung kanan."


func _say(text: String, seconds := 3.0) -> void:
	message_label.text = text
	message_time = seconds


# ---------- Jalannya permainan ----------

func _process(delta: float) -> void:
	if get_tree().paused or finished:
		return
	elapsed += delta
	time_label.text = UI.time_text(elapsed)
	if message_time > 0.0:
		message_time -= delta
		if message_time <= 0.0:
			message_label.text = ""

	_collect()

	prompt_label.text = ""
	if gate_index < 3 and player.position.distance_to(gate_nodes[gate_index].position) < 86.0:
		prompt_label.text = "Tekan E untuk menyusun batu"
		if Input.is_action_just_pressed("interact"):
			_open_gate_panel()

	if gate_index == 3 and player.position.distance_to(center(maze.exit)) < 40.0:
		_win()


func _collect() -> void:
	for p in pickups.duplicate():
		if player.position.distance_to(p.position) > 34.0:
			continue
		if p.is_coin:
			coins_got += 1
			Data.add_coins(1)
		else:
			bag.append(p.value)
			_say("Dapat batu angka %d" % p.value, 1.5)
		pickups.erase(p)
		p.queue_free()
		_update_hud()


func _on_caught() -> void:
	if not bag.is_empty():
		var lost: int = bag.pop_back()
		var cells := _free_cells(gate_index)
		if cells.is_empty():
			cells = maze.section_cells(gate_index)
		_add_pickup(get_node("World"), cells[0], gate_index, false, lost)
		_say("Tertangkap mumi! Batu %d terlempar ke tempat lain." % lost)
	else:
		Data.add_coins(-3)
		_say("Tertangkap mumi! Kamu kehilangan 3 koin.")
	mummy.respawn(mummy.section, 3.0)
	_update_hud()


func _open_gate_panel() -> void:
	get_tree().paused = true
	prompt_label.text = ""
	gate_panel = GatePanel.new()
	add_child(gate_panel)
	gate_panel.setup(gate_index + 1, puzzles[gate_index], bag)
	gate_panel.solved.connect(_on_gate_solved)
	gate_panel.wrong.connect(_on_wrong_answer)
	gate_panel.tree_exited.connect(_on_panel_closed)


func _on_panel_closed() -> void:
	gate_panel = null
	if is_inside_tree() and overlay == null:
		get_tree().paused = false
		_update_hud()


func _on_wrong_answer() -> void:
	hearts -= 1
	mistakes += 1
	gate_mistakes += 1
	_update_hud()
	if hearts <= 0:
		_lose()
		gate_panel.queue_free()


func _on_gate_solved(equation: String) -> void:
	equations.append(equation)
	var gate: Node2D = gate_nodes[gate_index]
	gate.get_node("Body").queue_free()
	gate.get_node("Door").hide()
	gate.get_node("Number").hide()

	var reward := 10 if gate_mistakes == 0 else 5
	gate_mistakes = 0
	coins_got += reward
	Data.add_coins(reward)

	# Batu yang tersisa di bagian ini tidak dipakai lagi
	for p in pickups.duplicate():
		if p.get_meta("section") == gate_index and not p.is_coin:
			pickups.erase(p)
			p.queue_free()
	bag.clear()
	gate_index += 1
	if mummy != null:
		if gate_index < 3:
			mummy.respawn(gate_index, 6.0)
		else:
			mummy.queue_free()
			mummy = null
	_say("Benar!  %s   (+%d koin)" % [equation, reward], 4.0)
	_update_hud()


# ---------- Jeda, menang, kalah ----------

func _new_overlay() -> CanvasLayer:
	get_tree().paused = true
	overlay = CanvasLayer.new()
	overlay.layer = 10
	add_child(overlay)
	return overlay


func _shade() -> void:
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.7)
	shade.size = Vector2(1280, 720)
	overlay.add_child(shade)


func _pause() -> void:
	if overlay != null or gate_panel != null or finished:
		return
	_new_overlay()
	_shade()
	var v := UI.centered(overlay, 420)
	v.add_child(UI.label("PERMAINAN DIJEDA", 30, UI.GOLD))
	v.add_child(UI.button("Lanjutkan", _resume))
	v.add_child(UI.button("Ulangi Level", _restart))
	v.add_child(UI.button("Menu Utama", _to_menu))


func _resume() -> void:
	overlay.queue_free()
	overlay = null
	get_tree().paused = false


func _restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _to_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/menu.tscn")


func _to_levels() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/level_select.tscn")


func _next_level() -> void:
	Data.current_level += 1
	_restart()


func _win() -> void:
	finished = true
	var got := 1
	if mistakes == 0 and not puzzles.any(func(p): return p["hinted"]):
		got = 3
	elif mistakes <= 1:
		got = 2
	Data.finish_level(Data.current_level, got, elapsed)

	_new_overlay()
	_shade()
	var v := UI.centered(overlay, 640)
	var last: bool = Data.current_level == Data.LEVELS.size() - 1
	v.add_child(UI.label("RELIK DITEMUKAN!" if last else "LEVEL SELESAI!", 36, UI.GOLD))
	v.add_child(UI.star_row(got, 24))
	v.add_child(UI.label("Waktu %s   ·   Salah %d   ·   Koin +%d" % [UI.time_text(elapsed), mistakes, coins_got], 22))
	v.add_child(UI.label("Yang sudah kamu pecahkan:", 18, UI.GOLD))
	for e in equations:
		v.add_child(UI.label(e, 24))
	if not last:
		v.add_child(UI.button("Level Berikutnya", _next_level))
	v.add_child(UI.button("Main Lagi", _restart))
	v.add_child(UI.button("Pilih Level / Toko", _to_levels))


func _lose() -> void:
	finished = true
	_new_overlay()
	UI.background(overlay, "res://assets/ui/game_over_screen.png")
	UI.hotspot(overlay, Rect2(452, 436, 376, 64), _restart)
	UI.hotspot(overlay, Rect2(452, 530, 376, 62), _to_menu)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not finished:
		if overlay != null:
			_resume()
		elif gate_panel == null:
			_pause()
