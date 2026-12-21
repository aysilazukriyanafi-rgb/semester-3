extends Node2D
## Pengatur permainan: labirin, batu, gerbang, mumi, duri, power-up, menang dan kalah.
## Semua node bisa dilihat di panel Scene pada gameplay.tscn.

const Puzzle = preload("res://scripts/puzzle.gd")
const Maze = preload("res://scripts/maze.gd")
const Fx = preload("res://scripts/fx.gd")
const STONE := preload("res://scenes/gameplay/stone.tscn")
const COIN := preload("res://scenes/gameplay/coin.tscn")
const POWERUP := preload("res://scenes/gameplay/powerup.tscn")
const TRAP := preload("res://scenes/gameplay/trap.tscn")
const FANTASY_PLANT := preload("res://assets/environment/fantasy_plant.png")
const FANTASY_CRYSTAL := preload("res://assets/environment/fantasy_crystal_shrine.png")
const FANTASY_BRAZIER := preload("res://assets/environment/fantasy_brazier.png")
const FANTASY_WATERFALL := preload("res://assets/environment/fantasy_waterfall.png")

# Atlas fantasy 8x4: dua baris lantai, satu baris dinding berkolisi,
# dan satu baris vegetasi tepi. Variasi dipilih stabil berdasarkan koordinat.
const TILE_FLOOR := Vector2i(0, 0)
const TILE_FLOOR_SHADOW := Vector2i(1, 0)
const TILE_WALL := Vector2i(0, 2)
const TILE_LEAF := Vector2i(0, 3)

const TILE := 64
const EXTRA_STONES := 3      # batu pengecoh di tiap bagian
const COINS_PER_SECTION := 5
const COMBO_WINDOW := 2.5    # detik antar koin agar combo berlanjut
const TIME_BONUS := 20.0     # tambahan waktu dari power-up jam
const POWER_TIME := {"speed": 6.0, "freeze": 6.0, "shield": 8.0}
const POWER_TEXT := {"speed": "Sepatu Kilat!", "freeze": "Mumi dan duri membeku!",
	"shield": "Perisai aktif!", "time": "+20 detik!"}
const GOLD := Color("#ffd23f")

@onready var maze_layer: TileMapLayer = $World/Maze
@onready var gates: Array = [$World/Gate1, $World/Gate2, $World/Gate3]
@onready var exit_area: Area2D = $World/Exit
@onready var pickup_root: Node2D = $World/Pickups
@onready var trap_root: Node2D = $World/Traps
@onready var fx: Node2D = $World/Fx
@onready var player: CharacterBody2D = $World/Player
@onready var camera: Camera2D = $World/Player/Camera2D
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
var traps: Array = []
var bag: Array = []
var gate_index := 0          # gerbang yang sedang dituju (0-2, 3 = semua terbuka)
var hearts := Data.MAX_HEARTS
var mistakes := 0
var gate_mistakes := 0       # kesalahan pada gerbang yang sedang dikerjakan
var streak := 0              # gerbang beruntun tanpa salah
var coins_got := 0
var score := 0
var elapsed := 0.0
var finished := false
var equations: Array = []
var god := false             # hanya untuk pengujian: kebal duri

var gate_time_total := 100.0
var gate_time_left := 100.0
var last_tick := 99
var combo_chain := 0
var combo_timer := 0.0
var last_mult := 1
var effects := {}            # nama power-up -> sisa detik
var danger := 0.0
var music_mode := "calm"
var music_hold := 0.0
var fantasy_decor_root: Node2D


func _ready() -> void:
	get_tree().paused = false
	# Atur tampilan awal, walaupun ikon mata di editor sempat diubah
	hud.show()
	for screen in [gate_panel, pause_menu, victory_screen, game_over_screen]:
		screen.hide()
	fantasy_decor_root = Node2D.new()
	fantasy_decor_root.name = "FantasyDecorations"
	fantasy_decor_root.z_index = 2
	$World.add_child(fantasy_decor_root)
	info = Data.level_info()
	if Data.challenge:
		hearts = Data.carry_hearts
		score = Data.challenge_score
	maze.generate()
	_build_maze()
	_setup_puzzles()
	_place_pickups()
	_place_traps()
	_setup_level_features()
	gate_time_total = float(info["time"])
	gate_time_left = gate_time_total
	gates[0].active = true
	_update_hud()
	Sfx.music("calm")
	if Data.challenge:
		hud.show_banner("RONDE %d" % Data.round_no, "Bertahan selama mungkin!")
	else:
		hud.show_banner("LEVEL %d" % (Data.current_level + 1), info["name"])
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
			var tile := Vector2i(posmod(x * 3 + y * 5, 8), 3)
			if maze.floor_cells.has(c):
				# Vary floor slabs and engraved details without changing walkable cells.
				var variant := posmod(x * 7 + y * 11 + x * y, 8)
				tile = Vector2i(variant, 0 if maze.floor_cells.has(c + Vector2i.UP) else 1)
			elif maze.floor_cells.has(c + Vector2i.DOWN):
				var wall_variant := posmod(x * 5 + y * 3, 8)
				tile = Vector2i(wall_variant, 2)
			maze_layer.set_cell(c, 0, tile)

	for i in 3:
		gates[i].position = center(maze.gates[i])
	exit_area.position = center(maze.exit)
	player.position = center(maze.start)
	_place_fantasy_decor()


func _place_fantasy_decor() -> void:
	if fantasy_decor_root == null:
		return
	for child in fantasy_decor_root.get_children():
		child.queue_free()
	var candidates: Array[Vector2i] = []
	for x in Maze.WIDTH:
		for y in Maze.HEIGHT:
			var c := Vector2i(x, y)
			if maze.floor_cells.has(c) or not maze.floor_cells.has(c + Vector2i.DOWN):
				continue
			var near_gate := false
			for gate_cell in maze.gates:
				if c.distance_to(gate_cell) < 2.0:
					near_gate = true
			if c.distance_to(maze.start) < 3.0 or c.distance_to(maze.exit) < 2.0 or near_gate:
				continue
			candidates.append(c)
	candidates.shuffle()
	var textures: Array[Texture2D] = [FANTASY_PLANT, FANTASY_CRYSTAL, FANTASY_BRAZIER, FANTASY_WATERFALL]
	var count := mini(24, candidates.size())
	for i in count:
		var prop := Sprite2D.new()
		prop.texture = textures[i % textures.size()]
		prop.position = center(candidates[i])
		prop.scale = Vector2(0.92, 0.92)
		prop.z_index = 1
		fantasy_decor_root.add_child(prop)


func _setup_puzzles() -> void:
	for s in 3:
		var pattern: String = info["patterns"][s]
		var data: Dictionary = Puzzle.generate(pattern)
		data["pattern"] = pattern
		data["hinted"] = false
		puzzles.append(data)


func _place_pickups() -> void:
	var kinds := ["speed", "shield", "time"]
	if info["mummy"] or info["traps"] > 0:
		kinds.append("freeze")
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
		for i in info["powerups"]:
			_add_pickup(POWERUP, cells.pop_back(), s, 0, kinds.pick_random())


# Duri dipasang jauh dari gerbang dan titik awal bagian supaya tidak langsung mengurung pemain.
func _place_traps() -> void:
	for s in 3:
		var gate_pos := Vector2(maze.gates[s])
		var entry := Vector2(maze.start) if s == 0 else Vector2(maze.gates[s - 1] + Vector2i.RIGHT)
		var cells := _free_cells(s).filter(func(c: Vector2i) -> bool:
			return Vector2(c).distance_to(gate_pos) > 2.5 and Vector2(c).distance_to(entry) > 3.0)
		for i in mini(info["traps"], cells.size()):
			var trap := TRAP.instantiate()
			trap.position = center(cells[i])
			trap.popped.connect(_on_trap_popped.bind(trap))
			trap_root.add_child(trap)
			traps.append(trap)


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
		mummy.speed = info["mummy_speed"]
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


func _add_pickup(scene: PackedScene, c: Vector2i, s: int, value: int, power := "") -> void:
	var p := scene.instantiate()
	p.value = value
	p.power = power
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
	hud.mode_label.visible = Data.challenge
	hud.mode_label.text = "Ronde %d   Skor %d" % [Data.round_no, score]


# ---------- Jalannya permainan ----------

func _process(delta: float) -> void:
	if get_tree().paused or finished:
		return
	elapsed += delta
	hud.time_label.text = _time_text(elapsed)
	_tick_gate_timer(delta)
	_tick_effects(delta)
	_tick_combo(delta)
	_collect()
	_check_traps()
	_update_danger(delta)
	if info["dark"]:
		player.torch.energy = 1.35 + sin(elapsed * 9.0) * 0.07 + randf_range(-0.04, 0.04)

	hud.prompt_label.text = ""
	if gate_index < 3 and gates[gate_index].player_near(player):
		hud.prompt_label.text = "Tekan E untuk menyusun batu"
		if Input.is_action_just_pressed("interact"):
			_open_gate_panel()

	if gate_index == 3 and exit_area.overlaps_body(player):
		_win()


func _time_text(seconds: float) -> String:
	return "%02d:%02d" % [int(seconds) / 60, int(seconds) % 60]


# ---------- Timer gerbang ----------

func _tick_gate_timer(delta: float) -> void:
	if gate_index >= 3:
		hud.set_gate_time(0.0, gate_time_total)
		return
	gate_time_left -= delta
	hud.set_gate_time(gate_time_left, gate_time_total)
	var whole := ceili(gate_time_left)
	if gate_time_left <= 5.0 and whole != last_tick and whole > 0:
		Sfx.play("tick", 1.0 + (5 - whole) * 0.08)
	last_tick = whole
	if gate_time_left <= 0.0:
		_time_up()


# Waktu habis: kehilangan 1 nyawa, lalu diberi tambahan 30 detik.
func _time_up() -> void:
	mistakes += 1
	gate_mistakes += 1
	streak = 0
	Sfx.play("timeup")
	hud.say("Waktu habis! -1 nyawa, ayo lebih cepat!", 3.0)
	gate_time_left = 30.0
	gate_time_total = maxf(gate_time_total, 30.0)
	_hurt("")


# ---------- Koin dan combo ----------

func _tick_combo(delta: float) -> void:
	if combo_chain > 0:
		combo_timer -= delta
		if combo_timer <= 0.0:
			combo_chain = 0
			last_mult = 1


func _coin_collected(p: Node2D) -> void:
	combo_chain += 1
	combo_timer = COMBO_WINDOW
	var mult := clampi(1 + combo_chain / 3, 1, 4)
	coins_got += mult
	Data.add_coins(mult)
	Sfx.play("coin", 1.0 + minf(combo_chain * 0.06, 0.6))
	Fx.burst(fx, p.position, GOLD, 10, 90.0, 0.4)
	Fx.float_text(fx, p.position, "+%d" % mult, GOLD)
	if mult > last_mult:
		hud.show_combo(mult)
		Sfx.play("combo")
	last_mult = mult


func _collect() -> void:
	for p in pickups.duplicate():
		if player.position.distance_to(p.position) > 34.0:
			continue
		if p.power != "":
			_apply_power(p.power)
		elif p.is_coin:
			_coin_collected(p)
		else:
			bag.append(p.value)
			Sfx.play("stone")
			Fx.burst(fx, p.position, Color("#7ff0e0"), 12, 100.0, 0.45)
			Fx.float_text(fx, p.position, str(p.value), Color.WHITE, 26)
			hud.say("Dapat batu angka %d" % p.value, 1.5)
		pickups.erase(p)
		p.queue_free()
		_update_hud()


# ---------- Power-up ----------

func _apply_power(kind: String) -> void:
	Sfx.play("freeze" if kind == "freeze" else "powerup")
	Fx.float_text(fx, player.position + Vector2(0, -40), POWER_TEXT[kind], Color("#9be7ff"), 22)
	Fx.burst(fx, player.position, Color("#9be7ff"), 16, 110.0, 0.5)
	match kind:
		"time":
			gate_time_left += TIME_BONUS
			gate_time_total = maxf(gate_time_total, gate_time_left)
		"speed":
			effects["speed"] = POWER_TIME["speed"]
			player.speed_scale = 1.5
		"freeze":
			effects["freeze"] = POWER_TIME["freeze"]
			_set_frozen(true)
		"shield":
			effects["shield"] = POWER_TIME["shield"]
			player.shielded = true
	hud.set_powers(effects)


func _set_frozen(value: bool) -> void:
	if mummy != null:
		mummy.frozen = value
	for trap in traps:
		trap.frozen = value


func _tick_effects(delta: float) -> void:
	if effects.is_empty():
		return
	for key in effects.keys():
		effects[key] -= delta
		if effects[key] <= 0.0:
			effects.erase(key)
			match key:
				"speed": player.speed_scale = 1.0
				"freeze": _set_frozen(false)
				"shield": player.shielded = false
	hud.set_powers(effects)


# ---------- Bahaya: duri dan mumi ----------

func _on_trap_popped(trap: Node2D) -> void:
	if player.position.distance_to(trap.position) < 380.0:
		Sfx.play("trap_up", 1.0, -6.0)


func _check_traps() -> void:
	if god or player.hurt_time > 0.0:
		return
	for trap in traps:
		if trap.is_up() and trap.position.distance_to(player.position) < 30.0:
			if effects.has("shield"):
				player.hurt_time = 0.6
				Fx.float_text(fx, player.position + Vector2(0, -40), "Terlindungi!", Color("#9be7ff"))
				Sfx.play("powerup", 0.7)
			else:
				player.hurt_time = 1.4
				Fx.burst(fx, player.position, Color("#d9e1e8"), 14, 120.0, 0.4)
				_hurt("Aduh, kena duri! -1 nyawa")
			return


# Kehilangan satu nyawa dengan efek getar dan kilat merah.
func _hurt(message: String) -> void:
	hearts -= 1
	Sfx.play("hurt")
	Fx.shake(camera, 9.0, 0.35)
	hud.flash_damage()
	player.flash_red()
	if message != "":
		hud.say(message, 2.5)
	_update_hud()
	if hearts <= 0:
		_lose()


func _on_mummy_caught() -> void:
	if effects.has("shield"):
		mummy.respawn(mummy.section, 2.0)
		Fx.float_text(fx, player.position + Vector2(0, -40), "Terlindungi!", Color("#9be7ff"))
		Sfx.play("powerup", 0.7)
		return
	Sfx.play("caught")
	Fx.shake(camera, 10.0, 0.4)
	hud.flash_damage()
	player.flash_red()
	Fx.burst(fx, player.position, Color("#e2d6b4"), 18, 130.0, 0.5)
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


# Layar memerah saat mumi dekat, musik berubah tegang.
func _update_danger(delta: float) -> void:
	var target := 0.0
	if mummy != null and mummy.wait <= 0.0 and not mummy.frozen:
		target = clampf(1.0 - (mummy.position.distance_to(player.position) - 60.0) / 280.0, 0.0, 1.0)
	danger = lerpf(danger, target, minf(delta * 6.0, 1.0))
	hud.set_danger(danger * 0.75)
	music_hold -= delta
	if danger > 0.3 and music_mode != "tense":
		music_mode = "tense"
		music_hold = 3.0
		Sfx.music("tense")
	elif danger < 0.05 and music_mode == "tense" and music_hold <= 0.0:
		music_mode = "calm"
		Sfx.music("calm")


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
	streak = 0
	Sfx.play("wrong")
	hud.flash_damage()
	_update_hud()
	if hearts <= 0:
		_lose()


func _on_gate_solved(equation: String) -> void:
	equations.append(equation)
	var gate: Node2D = gates[gate_index]
	gate.open()
	Sfx.play("correct")
	Sfx.play("gate_open")
	Fx.shake(camera, 6.0, 0.5)
	Fx.burst(fx, gate.position, Color("#d9c7a0"), 26, 140.0, 0.7, 120.0, 4.5)
	Fx.burst(fx, gate.position, GOLD, 16, 100.0, 0.6)

	streak += 1
	var reward := 5
	var note := ""
	if gate_mistakes == 0:
		reward = mini(10 + 5 * (streak - 1), 30)
		if streak > 1:
			note = "  beruntun x%d" % streak
	var fast := gate_time_left > gate_time_total * 0.5 and gate_mistakes == 0
	if fast:
		reward += 5
		note += "  Cepat! +5"
	score += 100 + int(maxf(gate_time_left, 0.0)) * 2 - gate_mistakes * 20
	gate_mistakes = 0
	coins_got += reward
	Data.add_coins(reward)

	# Batu yang tersisa di bagian ini tidak dipakai lagi
	for p in pickups.duplicate():
		if p.get_meta("section") == gate_index and not p.is_coin and p.power == "":
			pickups.erase(p)
			p.queue_free()
	bag.clear()
	gate_index += 1
	if gate_index < 3:
		gates[gate_index].active = true
		gate_time_total = float(info["time"])
		gate_time_left = gate_time_total
	if mummy != null:
		if gate_index < 3:
			mummy.respawn(gate_index, 6.0)
		else:
			mummy.queue_free()
			mummy = null
	hud.say("Benar!  %s   (+%d koin)%s" % [equation, reward, note], 4.0)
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
	if Data.challenge:
		Data.round_no += 1
	else:
		Data.current_level += 1
	_restart()


func _win() -> void:
	finished = true
	Sfx.music("calm")
	var last: bool = not Data.challenge and Data.current_level == Data.LEVELS.size() - 1
	var stars := 1
	var summary := ""
	if Data.challenge:
		score += 200 + hearts * 50
		Data.challenge_score = score
		Data.carry_hearts = mini(hearts + 1, Data.MAX_HEARTS)
		Data.record_challenge(Data.round_no, score)
		summary = "Skor %d   ·   Waktu %s   ·   Nyawa %d" % [score, _time_text(elapsed), hearts]
	else:
		if mistakes == 0 and not puzzles.any(func(p): return p["hinted"]):
			stars = 3
		elif mistakes <= 1:
			stars = 2
		Data.finish_level(Data.current_level, stars, elapsed)
		summary = "Waktu %s   ·   Salah %d   ·   Koin +%d" % [_time_text(elapsed), mistakes, coins_got]
	get_tree().paused = true
	victory_screen.open(stars, summary, equations, last, Data.challenge, Data.round_no)


func _lose() -> void:
	finished = true
	get_tree().paused = true
	gate_panel.close()
	if Data.challenge:
		Data.record_challenge(Data.round_no - 1, score)
	game_over_screen.open(Data.challenge, score, Data.round_no - 1, Data.best_score, Data.best_round)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not finished:
		if pause_menu.visible:
			_resume()
		else:
			_pause()
