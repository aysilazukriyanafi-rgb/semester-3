extends Node
## Data global (autoload "Data"): koin, skin, level, dan penyimpanan otomatis.

const SAVE_PATH := "user://math_maze.cfg"

# hue/sat/bright dipakai oleh shader skin. hue < 0 berarti warna asli.
const SKINS := [
	{"name": "Penjelajah", "price": 0, "hue": -1.0, "sat": 0.0, "bright": 1.0},
	{"name": "Samudra", "price": 30, "hue": 0.58, "sat": 0.75, "bright": 1.0},
	{"name": "Hutan", "price": 50, "hue": 0.32, "sat": 0.70, "bright": 0.95},
	{"name": "Anggrek", "price": 80, "hue": 0.82, "sat": 0.60, "bright": 1.05},
	{"name": "Emas", "price": 120, "hue": 0.135, "sat": 0.90, "bright": 1.35},
]

# "_" adalah kotak yang harus diisi batu angka.
const LEVELS := [
	{"name": "Halaman Candi", "desc": "Tambah dan kurang",
		"patterns": ["_+_", "_-_", "_+_-_"], "dark": false, "mummy": false},
	{"name": "Lorong Gelap", "desc": "Kali dan bagi, hanya diterangi obor",
		"patterns": ["_*_", "_/_", "_*_/_"], "dark": true, "mummy": false},
	{"name": "Ruang Mumi", "desc": "Operasi campuran, awas dikejar mumi",
		"patterns": ["_*_+_", "_-_/_", "(_+_)*_"], "dark": false, "mummy": true},
]

var coins := 0
var owned: Array = [0]
var skin := 0
var unlocked := 1            # jumlah level yang sudah terbuka
var stars := [0, 0, 0]
var best_time := [0.0, 0.0, 0.0]
var current_level := 0       # level yang sedang dimainkan


func _ready() -> void:
	load_game()


func save_game() -> void:
	var cfg := ConfigFile.new()
	for key in ["coins", "owned", "skin", "unlocked", "stars", "best_time"]:
		cfg.set_value("save", key, get(key))
	cfg.save(SAVE_PATH)


func load_game() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	for key in ["coins", "owned", "skin", "unlocked", "stars", "best_time"]:
		set(key, cfg.get_value("save", key, get(key)))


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


func finish_level(index: int, got_stars: int, time: float) -> void:
	stars[index] = max(stars[index], got_stars)
	if best_time[index] <= 0.0 or time < best_time[index]:
		best_time[index] = time
	unlocked = max(unlocked, min(index + 2, LEVELS.size()))
	save_game()


func skin_material(index: int) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/skin.gdshader")
	var s: Dictionary = SKINS[index]
	mat.set_shader_parameter("active", s["hue"] >= 0.0)
	mat.set_shader_parameter("hue", s["hue"])
	mat.set_shader_parameter("saturation", s["sat"])
	mat.set_shader_parameter("brightness", s["bright"])
	return mat
