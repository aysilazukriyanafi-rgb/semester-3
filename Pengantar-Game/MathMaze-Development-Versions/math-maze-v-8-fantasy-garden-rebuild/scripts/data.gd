extends Node
## Data global (autoload "Data"): koin, skin, level, mode tantangan, dan penyimpanan otomatis.

const SAVE_PATH := "user://math_maze.cfg"
const SAVED := ["coins", "owned", "skin", "unlocked", "stars", "best_time", "best_round", "best_score", "muted"]
const MAX_HEARTS := 3
const CHALLENGE_HEARTS := 2
const CHALLENGE_UNLOCK := 4   # Mode Tantangan terbuka setelah Level 3 selesai

# hue/sat/bright dipakai oleh shader skin. hue < 0 berarti warna asli.
const SKINS := [
	{"name": "Penjelajah", "price": 0, "hue": -1.0, "sat": 0.0, "bright": 1.0},
	{"name": "Samudra", "price": 30, "hue": 0.58, "sat": 0.75, "bright": 1.0},
	{"name": "Hutan", "price": 50, "hue": 0.32, "sat": 0.70, "bright": 0.95},
	{"name": "Anggrek", "price": 80, "hue": 0.82, "sat": 0.60, "bright": 1.05},
	{"name": "Emas", "price": 120, "hue": 0.135, "sat": 0.90, "bright": 1.35},
]

# "_" adalah kotak yang harus diisi batu angka.
# time = batas waktu tiap gerbang (detik), traps = jumlah duri per bagian,
# powerups = jumlah power-up per bagian.
const LEVELS := [
	{"name": "Halaman Candi", "desc": "Tambah dan kurang",
		"patterns": ["_+_", "_-_", "_+_-_"], "dark": false,
		"mummy": false, "mummy_speed": 0.0, "traps": 0, "time": 120, "powerups": 1},
	{"name": "Lorong Gelap", "desc": "Kali dan bagi, hanya diterangi obor",
		"patterns": ["_*_", "_/_", "_*_/_"], "dark": true,
		"mummy": false, "mummy_speed": 0.0, "traps": 1, "time": 110, "powerups": 1},
	{"name": "Ruang Mumi", "desc": "Operasi campuran, awas dikejar mumi",
		"patterns": ["_*_+_", "_-_/_", "(_+_)*_"], "dark": false,
		"mummy": true, "mummy_speed": 105.0, "traps": 1, "time": 100, "powerups": 2},
	{"name": "Lorong Duri", "desc": "Empat angka dan banyak jebakan duri",
		"patterns": ["_+_*_-_", "_*_-_*_", "(_+_)*_-_"], "dark": false,
		"mummy": true, "mummy_speed": 115.0, "traps": 3, "time": 130, "powerups": 2},
	{"name": "Penjaga Kuil", "desc": "Kurung dan lima angka, gelap, mumi cepat",
		"patterns": ["(_-_)*_+_", "(_+_)*(_-_)", "_*_+_*_-_"], "dark": true,
		"mummy": true, "mummy_speed": 128.0, "traps": 2, "time": 150, "powerups": 2},
]

# Kumpulan pola untuk Mode Tantangan, makin tinggi ronde makin sulit.
const CHALLENGE_POOLS := [
	["_*_", "_/_", "_*_/_", "_*_+_", "_-_/_"],
	["_*_+_", "_-_/_", "(_+_)*_", "_+_*_-_", "_*_-_*_"],
	["(_+_)*_-_", "_+_*_-_", "(_-_)*_+_", "(_+_)*(_-_)", "_*_+_*_-_"],
]

var coins := 0
var owned: Array = [0]
var skin := 0
var unlocked := 1            # jumlah level yang sudah terbuka
var stars: Array = []
var best_time: Array = []
var best_round := 0          # ronde tantangan terbanyak yang diselesaikan
var best_score := 0
var muted := false

var current_level := 0       # level yang sedang dimainkan
var challenge := false       # true = Mode Tantangan
var round_no := 1
var carry_hearts := CHALLENGE_HEARTS
var challenge_score := 0


func _ready() -> void:
	load_game()


func _fit_arrays() -> void:
	while stars.size() < LEVELS.size():
		stars.append(0)
	while best_time.size() < LEVELS.size():
		best_time.append(0.0)
	unlocked = clampi(unlocked, 1, LEVELS.size())


func save_game() -> void:
	var cfg := ConfigFile.new()
	for key in SAVED:
		cfg.set_value("save", key, get(key))
	cfg.save(SAVE_PATH)


func load_game() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		for key in SAVED:
			set(key, cfg.get_value("save", key, get(key)))
	_fit_arrays()


func add_coins(amount: int) -> void:
	coins = max(coins + amount, 0)
	save_game()


func buy_or_use_skin(index: int) -> bool:
	if not owned.has(index):
		if coins < SKINS[index]["price"]:
			return false
		coins -= SKINS[index]["price"]
		owned.append(index)
	skin = index
	save_game()
	return true


func start_level(index: int) -> void:
	challenge = false
	current_level = index


func start_challenge() -> void:
	challenge = true
	round_no = 1
	carry_hearts = CHALLENGE_HEARTS
	challenge_score = 0


func finish_level(index: int, got_stars: int, time: float) -> void:
	stars[index] = max(stars[index], got_stars)
	if best_time[index] <= 0.0 or time < best_time[index]:
		best_time[index] = time
	unlocked = max(unlocked, min(index + 2, LEVELS.size()))
	save_game()


func record_challenge(rounds_done: int, score: int) -> void:
	best_round = max(best_round, rounds_done)
	best_score = max(best_score, score)
	save_game()


# Data level yang sedang dimainkan (level biasa atau ronde tantangan).
func level_info() -> Dictionary:
	if not challenge:
		return LEVELS[current_level]
	var r := round_no
	var tier := mini((r - 1) / 2, CHALLENGE_POOLS.size() - 1)
	var patterns: Array = []
	for i in 3:
		patterns.append(CHALLENGE_POOLS[tier].pick_random())
	return {
		"name": "Ronde %d" % r, "desc": "Mode Tantangan", "patterns": patterns,
		"dark": r % 3 == 0, "mummy": r >= 2, "mummy_speed": minf(100.0 + r * 7.0, 150.0),
		"traps": mini(r, 4), "time": maxi(150 - r * 8, 75), "powerups": 1 + r % 2,
	}


func skin_material(index: int) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/skin.gdshader")
	var s: Dictionary = SKINS[index]
	mat.set_shader_parameter("active", s["hue"] >= 0.0)
	mat.set_shader_parameter("hue", s["hue"])
	mat.set_shader_parameter("saturation", s["sat"])
	mat.set_shader_parameter("brightness", s["bright"])
	return mat
