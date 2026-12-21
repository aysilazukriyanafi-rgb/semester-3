extends Node
## Data global (autoload "Data"): koin, skin, level, mode tantangan, dan penyimpanan otomatis.

const SAVE_PATH := "user://math_maze.cfg"
# Versi katalog Skin. Dipakai untuk memperbaiki data kepemilikan lama yang tersimpan
# berdasarkan indeks sebelum daftar Skin diubah.
const SKIN_SAVE_VERSION := 2
const SAVED := ["coins", "owned", "skin", "unlocked", "stars", "best_time", "best_round", "best_score", "muted",
	"mission_date", "missions", "bonus_claimed", "streak_days", "last_day"]
const MAX_HEARTS := 3
const CHALLENGE_HEARTS := 2

# Kelangkaan: makin langka makin mahal dan makin keren.
const RARITY := ["Biasa", "Langka", "Epik", "Legendaris"]
const RARITY_COLOR := [Color("#cfd8dc"), Color("#4fc3f7"), Color("#ba68c8"), Color("#ffb300")]

# Skin adalah kostum karakter. Gambar animasi ada di assets/skins/<id>/.
# fx = "shimmer" memberi kilau emas yang berjalan.
const SKINS := [
	{"id": "default", "top": -37.2, "name": "Penjelajah", "price": 0, "rarity": 0, "fx": ""},
	{"id": "fire", "top": -37.2, "name": "Pahlawan Merah", "price": 50, "rarity": 0, "fx": ""},
	{"id": "forest", "top": -37.2, "name": "Ranger Hutan", "price": 90, "rarity": 0, "fx": ""},
	{"id": "ice", "top": -48.0, "name": "Penyihir Biru", "price": 100, "rarity": 1, "fx": ""},
	{"id": "ninja", "top": -37.2, "name": "Mumi", "price": 250, "rarity": 2, "fx": ""},
]
# Offset gambar skin agar posisi badan tetap sesuai.
const SKIN_OFFSET := Vector2(0, -32)
const FRAME_FILES := {
	"down": ["walk_down", "walk_down2"], "left": ["walk_left", "walk_left2"],
	"right": ["walk_right", "walk_right1"], "up": ["walk_up1", "walk_up2", "walk_up3"],
}

# Jenis misi harian. kind = peristiwa yang dilaporkan lewat Data.report().
const MISSION_POOL := [
	{"id": "coins", "kind": "coin", "text": "Kumpulkan %d koin", "target": 25, "reward": 20},
	{"id": "stones", "kind": "stone", "text": "Ambil %d batu angka", "target": 15, "reward": 15},
	{"id": "gates", "kind": "gate", "text": "Buka %d gerbang", "target": 6, "reward": 25},
	{"id": "perfect", "kind": "gate_perfect", "text": "Buka %d gerbang tanpa salah", "target": 3, "reward": 25},
	{"id": "powerups", "kind": "powerup", "text": "Ambil %d power-up", "target": 3, "reward": 20},
	{"id": "combo", "kind": "combo3", "text": "Capai combo x3 (%d kali)", "target": 1, "reward": 25},
	{"id": "levels", "kind": "level", "text": "Selesaikan %d level", "target": 2, "reward": 30},
	{"id": "stars3", "kind": "stars3", "text": "Raih bintang penuh (%d level)", "target": 1, "reward": 30},
	{"id": "notrap", "kind": "level_notrap", "text": "Selesaikan %d level berduri tanpa kena duri", "target": 1, "reward": 35},
	{"id": "round2", "kind": "round2", "text": "Capai Ronde 2 di Mode Tantangan", "target": 1, "reward": 40, "needs_challenge": true},
]
const MISSIONS_PER_DAY := 3
const MISSION_BONUS := 30      # hadiah tambahan kalau ketiga misi sudah diambil

# "_" adalah kotak yang harus diisi batu angka.
# time = batas waktu tiap gerbang (detik), traps dan powerups dikalikan 3
# untuk seluruh map. Map level ada di scenes/maps/.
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
	{"name": "Taman Terlarang", "desc": "Operasi berantai di taman berduri",
		"patterns": ["_+_*_", "_*_-_*_", "(_-_)*_"], "dark": false,
		"mummy": true, "mummy_speed": 115.0, "traps": 2, "time": 100, "powerups": 2},
	{"name": "Kuil Emas", "desc": "Tantangan terakhir dengan tanda kurung",
		"patterns": ["(_+_)*_-_", "(_-_)*_+_", "(_+_)*(_-_)"], "dark": false,
		"mummy": true, "mummy_speed": 125.0, "traps": 2, "time": 90, "powerups": 2},
]

# Kumpulan pola untuk Mode Tantangan, makin tinggi ronde makin sulit.
const CHALLENGE_POOLS := [
	["_*_", "_/_", "_*_/_", "_*_+_", "_-_/_"],
	["_*_+_", "_-_/_", "(_+_)*_", "_+_*_-_", "_*_-_*_"],
	["(_+_)*_-_", "_+_*_-_", "(_-_)*_+_", "(_+_)*(_-_)", "_*_+_*_-_"],
]

var coins := 0
var owned: Array = [0]          # skin yang sudah dimiliki
var skin := 0
var mission_date := ""
var missions: Array = []        # [{"id", "progress", "claimed"}]
var bonus_claimed := false
var streak_days := 0            # hari beruntun bermain
var last_day := ""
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

signal mission_completed(text: String)


func _ready() -> void:
	load_game()


func _fit_arrays() -> void:
	while stars.size() < LEVELS.size():
		stars.append(0)
	while best_time.size() < LEVELS.size():
		best_time.append(0.0)

	# Simpanan lama: level yang sudah tamat tetap membuka level berikutnya.
	for i in LEVELS.size():
		if stars[i] > 0:
			unlocked = maxi(unlocked, i + 2)
	unlocked = clampi(unlocked, 1, LEVELS.size())
	skin = clampi(skin, 0, SKINS.size() - 1)
	# Bersihkan indeks kepemilikan Skin yang tidak valid dan pastikan Skin gratis dimiliki.
	var clean_owned: Array = []
	for value in owned:
		if value is int and value >= 0 and value < SKINS.size() and not clean_owned.has(value):
			clean_owned.append(value)
	if not clean_owned.has(0):
		clean_owned.append(0)
	owned = clean_owned


func save_game() -> void:
	var cfg := ConfigFile.new()
	for key in SAVED:
		cfg.set_value("save", key, get(key))
	cfg.set_value("save", "skin_save_version", SKIN_SAVE_VERSION)
	var error := cfg.save(SAVE_PATH)
	if error != OK:
		push_error("Gagal menyimpan data Math Maze: %s" % error_string(error))


func load_game() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		for key in SAVED:
			set(key, cfg.get_value("save", key, get(key)))

		var old_skin_version := int(cfg.get_value("save", "skin_save_version", 0))
		if old_skin_version < SKIN_SAVE_VERSION:
			# Indeks kepemilikan lama tidak aman setelah urutan katalog Skin berubah.
			# Pulihkan kepemilikan ke Skin gratis saja; saldo koin dan progres lain tidak disentuh.
			owned = [0]
			skin = 0

	_fit_arrays()
	roll_missions()
	# Simpan versi baru setelah migrasi agar tidak diulang pada peluncuran berikutnya.
	save_game()


func add_coins(amount: int) -> void:
	coins = max(coins + amount, 0)
	save_game()


# Beli skin jika belum dimiliki, atau langsung pakai jika sudah dimiliki.
# Mengembalikan false jika indeks tidak valid atau koin tidak cukup.
func buy_or_use_skin(index: int) -> bool:
	if index < 0 or index >= SKINS.size():
		return false
	if not owned.has(index):
		var price := int(SKINS[index]["price"])
		if coins < price:
			return false
		coins -= price
		owned.append(index)
	skin = index
	save_game()
	return true


# ---------- Misi harian ----------

func today() -> String:
	return Time.get_date_string_from_system()


func _day_number(date: String) -> int:
	var d := Time.get_unix_time_from_datetime_string(date + "T00:00:00")
	return int(d / 86400)


# Membuat misi baru kalau harinya sudah berganti. Misi sama untuk semua pemain di hari yang sama.
func roll_missions(force := false) -> void:
	var day := today()
	if not force and mission_date == day and missions.size() == MISSIONS_PER_DAY:
		return
	if last_day != "":
		streak_days = streak_days + 1 if _day_number(day) - _day_number(last_day) == 1 else (streak_days if last_day == day else 1)
	else:
		streak_days = 1
	last_day = day
	mission_date = day
	bonus_claimed = false
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(day)
	var pool: Array = []
	for m in MISSION_POOL:
		if m.get("needs_challenge", false) and not challenge_open():
			continue
		pool.append(m["id"])
	missions = []
	while missions.size() < MISSIONS_PER_DAY and not pool.is_empty():
		var pick: String = pool.pop_at(rng.randi() % pool.size())
		missions.append({"id": pick, "progress": 0, "claimed": false})
	save_game()


func mission_def(id: String) -> Dictionary:
	for m in MISSION_POOL:
		if m["id"] == id:
			return m
	return {}


func mission_text(index: int) -> String:
	var def := mission_def(missions[index]["id"])
	var text: String = def["text"]
	return text % def["target"] if text.contains("%d") else text


func mission_done(index: int) -> bool:
	return missions[index]["progress"] >= mission_def(missions[index]["id"])["target"]


func claimable_count() -> int:
	var n := 0
	for i in missions.size():
		if mission_done(i) and not missions[i]["claimed"]:
			n += 1
	if all_claimed() and not bonus_claimed:
		n += 1
	return n


func all_claimed() -> bool:
	for m in missions:
		if not m["claimed"]:
			return false
	return not missions.is_empty()


func claim_mission(index: int) -> int:
	if index >= missions.size() or missions[index]["claimed"] or not mission_done(index):
		return 0
	missions[index]["claimed"] = true
	var reward: int = mission_def(missions[index]["id"])["reward"]
	coins += reward
	save_game()
	return reward


func claim_bonus() -> int:
	if bonus_claimed or not all_claimed():
		return 0
	bonus_claimed = true
	coins += MISSION_BONUS
	save_game()
	return MISSION_BONUS


# Dipanggil oleh gameplay saat sesuatu terjadi. Menambah progres misi yang cocok.
func report(kind: String, amount := 1) -> void:
	roll_missions()
	var changed := false
	for i in missions.size():
		var def := mission_def(missions[i]["id"])
		if def["kind"] != kind or mission_done(i):
			continue
		missions[i]["progress"] = mini(missions[i]["progress"] + amount, def["target"])
		changed = true
		if mission_done(i):
			mission_completed.emit(mission_text(i))
	if changed:
		save_game()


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
# Mode Tantangan terbuka setelah level terakhir selesai.
func challenge_open() -> bool:
	return stars.size() >= LEVELS.size() and stars[LEVELS.size() - 1] > 0


# Nomor map (1-5). Mode Tantangan memakai semua map bergantian.
func map_number() -> int:
	if challenge:
		return (round_no - 1) % LEVELS.size() + 1
	return current_level + 1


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


var _frames_cache := {}


# Frame jalan (4 arah) untuk skin tertentu.
func skin_frames(index: int) -> SpriteFrames:
	if _frames_cache.has(index):
		return _frames_cache[index]
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	for dir_name in FRAME_FILES:
		frames.add_animation(dir_name)
		frames.set_animation_speed(dir_name, 7.0)
		frames.set_animation_loop(dir_name, true)
		for file in FRAME_FILES[dir_name]:
			frames.add_frame(dir_name, load("res://assets/skins/%s/%s.png" % [SKINS[index]["id"], file]))
	_frames_cache[index] = frames
	return frames


# Satu gambar diam skin untuk arah tertentu ("down", "left", "right", "up").
func skin_texture(index: int, face: String) -> Texture2D:
	return skin_frames(index).get_frame_texture(face, 0)


# Hanya skin berkilau yang butuh shader; yang lain null.
func skin_material(index: int) -> ShaderMaterial:
	if SKINS[index]["fx"] != "shimmer":
		return null
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/skin.gdshader")
	mat.set_shader_parameter("shimmer", true)
	return mat
