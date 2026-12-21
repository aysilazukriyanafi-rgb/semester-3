extends Node2D
## Pengatur permainan: labirin, batu, gerbang, mumi, menang dan kalah.
## Semua node bisa dilihat di panel Scene pada gameplay.tscn.

const Puzzle = preload("res://scripts/puzzle.gd")
const Maze = preload("res://scripts/maze.gd")
const STONE := preload("res://scenes/gameplay/stone.tscn")
const COIN := preload("res://scenes/gameplay/coin.tscn")

# Posisi kotak tekstur di dalam assets/tiles/atlas.png
const TILE_FLOOR := Vector2i(0, 0)
const TILE_FLOOR_SHADOW := Vector2i(1, 0)
const TILE_WALL := Vector2i(2, 0)
const TILE_LEAF := Vector2i(3, 0)

const TILE := 64
const EXTRA_STONES := 3      # batu pengecoh di tiap bagian
const COINS_PER_SECTION := 4

@onready var maze_layer: TileMapLayer = $World/Maze
@onready var gates: Array = [$World/Gate1, $World/Gate2, $World/Gate3]
@onready var exit_area: Area2D = $World/Exit
@onready var pickup_root: Node2D = $World/Pickups
@onready var player: CharacterBody2D = $World/Player
@onready var mummy: Node2D = $World/Mummy
@onready var darkness: CanvasModulate = $World/Darkness
@onready var hud: CanvasLayer = $HUD
@onready var gate_panel: CanvasLayer = $GatePanel
@onready var pause_menu: CanvasLayer = $PauseMenu
@onready var victory_screen: CanvasLayer = $VictoryScreen
@onready var game_over_screen: CanvasLayer = $GameOver

var info: Dictionary
var maze = Maze.new()
var puzzles: Array = []
var pickups: Array = []
var bag: Array = []
var gate_index := 0          # gerbang yang sedang dituju (0-2, 3 = semua terbuka)
var hearts := 3
var mistakes := 0
var gate_mistakes := 0       # kesalahan pada gerbang yang sedang dikerjakan
var coins_got := 0
var elapsed := 0.0
var finished := false
var equations: Array = []


func _ready() -> void:
	get_tree().paused = false
	# Atur tampilan awal, walaupun ikon mata di editor sempat diubah
	hud.show()
	for screen in [gate_panel, pause_menu, victory_screen, game_over_screen]:
		screen.hide()
	info = Data.LEVELS[Data.current_level]
	maze.generate()
	_build_maze()
	_setup_puzzles()
	_place_pickups()
	_setup_level_features()
	_update_hud()
	hud.say("Cari batu angka untuk membuka Gerbang 1!", 4.0)


# ---------- Menyiapkan level ----------

func center(c: Vector2i) -> Vector2:
	return Vector2(c) * TILE + Vector2(TILE, TILE) / 2.0


# Mengisi TileMapLayer sesuai labirin acak. Dinding sudah punya tabrakan.
func _build_maze() -> void:
	maze_layer.clear()
	for x in Maze.WIDTH:
		for y in Maze.HEIGHT:
			var c := Vector2i(x, y)
			var tile := TILE_LEAF
			if maze.floor_cells.has(c):
				tile = TILE_FLOOR if maze.floor_cells.has(c + Vector2i.UP) else TILE_FLOOR_SHADOW
			elif maze.floor_cells.has(c + Vector2i.DOWN):
				tile = TILE_WALL
			maze_layer.set_cell(c, 0, tile)

	for i in 3:
		gates[i].position = center(maze.gates[i])
	exit_area.position = center(maze.exit)
	player.position = center(maze.start)


func _setup_puzzles() -> void:
	for s in 3:
		var pattern: String = info["patterns"][s]
		var data: Dictionary = Puzzle.generate(pattern)
		data["pattern"] = pattern
		data["hinted"] = false
		puzzles.append(data)


func _place_pickups() -> void:
	for s in 3:
		var cells := _free_cells(s)
		var numbers: Array = puzzles[s]["solution"].duplicate()
		var highest: int = max(9, numbers.max())
		for i in EXTRA_STONES:
			numbers.append(randi_range(2, highest))
		for n in numbers:
			_add_pickup(STONE, cells.pop_back(), s, n)
		for i in COINS_PER_SECTION:
			_add_pickup(COIN, cells.pop_back(), s, 1)


func _setup_level_features() -> void:
	var dark: bool = info["dark"]
	darkness.visible = dark
	player.torch.visible = dark
	exit_area.get_node("Torch").visible = dark
	for gate in gates:
		gate.torch.visible = dark

	if info["mummy"]:
		mummy.maze = maze
		mummy.target = player
		mummy.respawn(0, 5.0)
	else:
		mummy.queue_free()
		mummy = null


# Petak lantai acak yang masih kosong dan tidak terlalu dekat pemain.
func _free_cells(s: int) -> Array[Vector2i]:
	var used := {}
	for p in pickups:
		used[Vector2i((p.position / TILE).floor())] = true
	var cells: Array[Vector2i] = []
	for c in maze.section_cells(s):
		var near_start: bool = c.distance_to(maze.start) < 3.0
		var near_player: bool = center(c).distance_to(player.position) < 200.0
		if not used.has(c) and not near_start and not near_player:
			cells.append(c)
	cells.shuffle()
	return cells


func _add_pickup(scene: PackedScene, c: Vector2i, s: int, value: int) -> void:
	var p := scene.instantiate()
	p.value = value
	p.position = center(c)
	p.set_meta("section", s)
	pickup_root.add_child(p)
	pickups.append(p)


func _update_hud() -> void:
	hud.set_hearts(hearts)
	hud.coin_label.text = "Koin: %d" % Data.coins
	if gate_index < 3:
		var p: Dictionary = puzzles[gate_index]
		hud.puzzle_label.text = "Gerbang %d:   %s = %d" % [gate_index + 1, Puzzle.to_text(p["pattern"]), p["target"]]
		hud.bag_label.text = "Tas: " + (",  ".join(bag.map(func(n): return str(n))) if not bag.is_empty() else "(kosong)")
	else:
		hud.puzzle_label.text = "Semua gerbang terbuka!"
		hud.bag_label.text = "Masuki kuil di ujung kanan."


# ---------- Jalannya permainan ----------

func _process(delta: float) -> void:
	if get_tree().paused or finished:
		return
	elapsed += delta
	hud.time_label.text = _time_text(elapsed)
	_collect()

	hud.prompt_label.text = ""
	if gate_index < 3 and gates[gate_index].player_near(player):
		hud.prompt_label.text = "Tekan E untuk menyusun batu"
		if Input.is_action_just_pressed("interact"):
			_open_gate_panel()

	if gate_index == 3 and exit_area.overlaps_body(player):
		_win()


func _time_text(seconds: float) -> String:
	return "%02d:%02d" % [int(seconds) / 60, int(seconds) % 60]


func _collect() -> void:
	for p in pickups.duplicate():
		if player.position.distance_to(p.position) > 34.0:
			continue
		if p.is_coin:
			coins_got += 1
			Data.add_coins(1)
		else:
			bag.append(p.value)
			hud.say("Dapat batu angka %d" % p.value, 1.5)
		pickups.erase(p)
		p.queue_free()
		_update_hud()


func _on_mummy_caught() -> void:
	if not bag.is_empty():
		var lost: int = bag.pop_back()
		var cells := _free_cells(gate_index)
		if cells.is_empty():
			cells = maze.section_cells(gate_index)
		_add_pickup(STONE, cells[0], gate_index, lost)
		hud.say("Tertangkap mumi! Batu %d terlempar ke tempat lain." % lost)
	else:
		Data.add_coins(-3)
		hud.say("Tertangkap mumi! Kamu kehilangan 3 koin.")
	mummy.respawn(mummy.section, 3.0)
	_update_hud()


# ---------- Gerbang ----------

func _open_gate_panel() -> void:
	get_tree().paused = true
	hud.prompt_label.text = ""
	gate_panel.open(gate_index + 1, puzzles[gate_index], bag)


func _on_gate_panel_closed() -> void:
	if not finished:
		get_tree().paused = false
		_update_hud()


func _on_wrong_answer() -> void:
	hearts -= 1
	mistakes += 1
	gate_mistakes += 1
	_update_hud()
	if hearts <= 0:
		_lose()


func _on_gate_solved(equation: String) -> void:
	equations.append(equation)
	gates[gate_index].open()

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
	hud.say("Benar!  %s   (+%d koin)" % [equation, reward], 4.0)
	_update_hud()


# ---------- Jeda, menang, kalah ----------

func _pause() -> void:
	if get_tree().paused or finished:
		return
	get_tree().paused = true
	pause_menu.show()


func _resume() -> void:
	pause_menu.hide()
	get_tree().paused = false


func _restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _to_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu/main_menu.tscn")


func _to_levels() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/level_select.tscn")


func _next_level() -> void:
	Data.current_level += 1
	_restart()


func _win() -> void:
	finished = true
	var stars := 1
	if mistakes == 0 and not puzzles.any(func(p): return p["hinted"]):
		stars = 3
	elif mistakes <= 1:
		stars = 2
	Data.finish_level(Data.current_level, stars, elapsed)
	get_tree().paused = true
	var summary := "Waktu %s   ·   Salah %d   ·   Koin +%d" % [_time_text(elapsed), mistakes, coins_got]
	victory_screen.open(stars, summary, equations, Data.current_level == Data.LEVELS.size() - 1)


func _lose() -> void:
	finished = true
	get_tree().paused = true
	gate_panel.close()
	game_over_screen.show()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not finished:
		if pause_menu.visible:
			_resume()
		else:
			_pause()
