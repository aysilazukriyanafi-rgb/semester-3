extends RefCounted
## Aksesori dan jejak langkah. Semua digambar oleh kode (tanpa file gambar tambahan),
## jadi satu skrip ini dipakai oleh pemain di permainan, pratinjau di toko, dan ikon kartu.
##
## Koordinat gambar: titik (0, 0) = pusat sprite pemain, 1 satuan = 1 piksel layar.
## Topi ada di sekitar y = -37, bahu y = -12, kaki y = +37.

const OUT := Color("#2b1a10")
const FX_TEX := {
	"star": preload("res://assets/fx/star.png"), "heart": preload("res://assets/fx/heart.png"),
	"bubble": preload("res://assets/fx/bubble.png"), "spark": preload("res://assets/fx/spark.png"),
	"soft": preload("res://assets/fx/soft.png"), "flake": preload("res://assets/fx/flake.png"),
}
const HAT_TOP := Vector2(0.0, -37.0)


# ---------- alat gambar kecil ----------

static func _poly(ci: CanvasItem, pts: PackedVector2Array, fill: Color, width := 1.4) -> void:
	ci.draw_colored_polygon(pts, fill)
	var line := pts.duplicate()
	line.append(pts[0])
	ci.draw_polyline(line, OUT, width, true)


# Bentuk daun/bulu dari titik a ke titik b. bend menggeser bagian tengah ke samping.
static func _leaf(a: Vector2, b: Vector2, width: float, bend := 0.0) -> PackedVector2Array:
	var dir := (b - a)
	var normal := dir.orthogonal().normalized()
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for i in 9:
		var u := i / 8.0
		var w := sin(u * PI) * width * 0.5
		var mid := a + dir * u + normal * sin(u * PI) * bend
		left.append(mid + normal * w)
		right.append(mid - normal * w)
	right.reverse()
	left.append_array(right)
	return left


static func _line(ci: CanvasItem, a: Vector2, b: Vector2, color: Color, width: float) -> void:
	ci.draw_line(a, b, OUT, width + 2.0, true)
	ci.draw_line(a, b, color, width, true)


static func _ball(ci: CanvasItem, pos: Vector2, r: float, color: Color) -> void:
	ci.draw_circle(pos, r + 1.2, OUT)
	ci.draw_circle(pos, r, color)
	ci.draw_circle(pos + Vector2(-r * 0.3, -r * 0.3), r * 0.35, Color(1, 1, 1, 0.8))


# ---------- aksesori kepala ----------

# id: "feather", "ears", ... facing: "down", "up", "left", "right". Gambar relatif ke puncak topi.
static func draw_head(ci: CanvasItem, id: String, t: float, facing: String, moving := 0.0, origin := HAT_TOP) -> void:
	if id == "none":
		return
	var side := facing == "left" or facing == "right"
	var squash := 0.72 if side else 1.0
	var shift := -2.0 if facing == "left" else (2.0 if facing == "right" else 0.0)
	ci.draw_set_transform(origin + Vector2(shift, 0.0), 0.0, Vector2(squash, 1.0))
	match id:
		"feather":
			var pts := _leaf(Vector2(5, 5), Vector2(15, -20 + sin(t * 3.0) * 0.8), 8.0, 3.0)
			_poly(ci, pts, Color("#e53935"))
			ci.draw_line(Vector2(5, 5), Vector2(15, -19), Color("#ffcdd2"), 1.1, true)
			ci.draw_line(Vector2(8.5, -3), Vector2(13, -6), Color("#ffcdd2"), 0.8, true)
			ci.draw_line(Vector2(11, -10), Vector2(14, -12), Color("#ffcdd2"), 0.8, true)
		"ears":
			for sx in [-1.0, 1.0]:
				var tw := sin(t * 3.0 + sx) * 0.7
				var outer := PackedVector2Array([Vector2(sx * 3, 4), Vector2(sx * 12, 3), Vector2(sx * 10, -12 + tw)])
				_poly(ci, outer, Color("#455a64"))
				var inner := PackedVector2Array([Vector2(sx * 5.5, 2), Vector2(sx * 10, 1.5), Vector2(sx * 9, -6 + tw)])
				ci.draw_colored_polygon(inner, Color("#f8bbd0"))
		"horns":
			for sx in [-1.0, 1.0]:
				_poly(ci, _leaf(Vector2(sx * 5, 4), Vector2(sx * 12, -12), 5.5, sx * -3.0), Color("#d32f2f"))
				ci.draw_circle(Vector2(sx * 12, -12), 1.0, Color("#ffcdd2"))
		"antenna":
			for sx in [-1.0, 1.0]:
				var tip := Vector2(sx * (9.0 + sin(t * 3.0 + sx) * 1.8), -15.0 + cos(t * 4.0 + sx) * 1.2)
				var mid := Vector2(sx * 4.0, -5.0)
				_line(ci, Vector2(sx * 3.5, 4.0), mid, Color("#66bb6a"), 1.5)
				_line(ci, mid, tip, Color("#66bb6a"), 1.5)
				var glow := 0.25 + 0.2 * sin(t * 5.0 + sx)
				ci.draw_circle(tip, 6.5, Color(0.7, 1.0, 0.3, glow))
				_ball(ci, tip, 3.0, Color("#b2ff59"))
		"halo":
			var bob := sin(t * 2.5) * 1.6
			var ring := PackedVector2Array()
			for i in 33:
				var a := i / 32.0 * TAU
				ring.append(Vector2(cos(a) * 12.0, sin(a) * 3.6 - 8.0 + bob))
			ci.draw_polyline(ring, Color(1.0, 0.9, 0.3, 0.28), 8.0, true)
			ci.draw_polyline(ring, OUT, 4.4, true)
			ci.draw_polyline(ring, Color("#ffe566"), 2.6, true)
		"crown":
			var crown := PackedVector2Array([Vector2(-10, 4), Vector2(10, 4), Vector2(11.5, -10), Vector2(5.5, -3.5),
				Vector2(0, -12), Vector2(-5.5, -3.5), Vector2(-11.5, -10)])
			_poly(ci, crown, Color("#ffd23f"))
			ci.draw_rect(Rect2(-9.6, 1.0, 19.2, 2.6), Color("#e09f00"))
			for tip in [Vector2(0, -12), Vector2(-11.5, -10), Vector2(11.5, -10)]:
				ci.draw_circle(tip, 1.7, Color("#fffde7"))
				ci.draw_arc(tip, 1.7, 0.0, TAU, 10, OUT, 0.9, true)
			ci.draw_circle(Vector2(0, -2.2), 2.0, Color("#e53935"))
			ci.draw_circle(Vector2(-6, 0.2), 1.3, Color("#29b6f6"))
			ci.draw_circle(Vector2(6, 0.2), 1.3, Color("#66bb6a"))
		"flame":
			# api menari di belakang pita mahkota
			var glow := 0.22 + 0.08 * sin(t * 7.0)
			ci.draw_circle(Vector2(0, -6), 19.0, Color(1.0, 0.5, 0.1, glow * 0.6))
			ci.draw_circle(Vector2(0, -6), 13.0, Color(1.0, 0.6, 0.1, glow * 0.8))
			for i in 5:
				var x := -8.0 + i * 4.0
				var h := 10.0 + (4.0 if i == 2 else 0.0) + sin(t * 9.0 + i * 1.7) * 2.6
				var sway := sin(t * 7.0 + i) * 1.8
				var f := PackedVector2Array([Vector2(x - 3.4, 3), Vector2(x - 2.8, -h * 0.4), Vector2(x + sway, -h),
					Vector2(x + 2.8, -h * 0.4), Vector2(x + 3.4, 3)])
				ci.draw_colored_polygon(f, Color("#ff5722"))
				var g := PackedVector2Array([Vector2(x - 1.8, 3), Vector2(x - 1.3, -h * 0.25), Vector2(x + sway * 0.6, -h * 0.62),
					Vector2(x + 1.3, -h * 0.25), Vector2(x + 1.8, 3)])
				ci.draw_colored_polygon(g, Color("#ffd600"))
			ci.draw_rect(Rect2(-10, 1.5, 20, 3.4), OUT)
			ci.draw_rect(Rect2(-9.2, 2.0, 18.4, 2.2), Color("#ff8f00"))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ---------- aksesori punggung ----------

# true = gambar di DEPAN badan (saat pemain menghadap atas, kita melihat punggungnya).
static func back_in_front(facing: String) -> bool:
	return facing == "up"


static func draw_back(ci: CanvasItem, id: String, t: float, facing: String, moving := 0.0) -> void:
	if id == "none":
		return
	var mode := "front"
	var bk := 1.0           # arah punggung pada tampak samping
	match facing:
		"up": mode = "back"
		"left":
			mode = "side"
			bk = 1.0
		"right":
			mode = "side"
			bk = -1.0
	match id:
		"cape_red":
			_cape(ci, t, mode, bk, moving, Color("#d32f2f"), Color("#8e1b1b"), Color("#ffca28"))
		"cape_blue":
			_cape(ci, t, mode, bk, moving, Color("#1e56b8"), Color("#12337a"), Color("#ffd54f"))
		"jetpack":
			_jetpack(ci, t, mode, bk, moving)
		"wings_angel":
			_wings(ci, t, mode, bk, moving, "angel")
		"wings_bat":
			_wings(ci, t, mode, bk, moving, "bat")
		"wings_rainbow":
			_wings(ci, t, mode, bk, moving, "rainbow")


# Jubah bawaan skin: warna utama, bayangan, tepi.
static func draw_skin_cape(ci: CanvasItem, cape: Array, t: float, facing: String, moving := 0.0) -> void:
	if cape.size() < 3:
		return
	var mode := "front"
	var bk := 1.0
	match facing:
		"up": mode = "back"
		"left":
			mode = "side"
		"right":
			mode = "side"
			bk = -1.0
	_cape(ci, t, mode, bk, moving, cape[0], cape[1], cape[2])


static func _cape(ci: CanvasItem, t: float, mode: String, bk: float, moving: float,
		main: Color, dark: Color, trim: Color) -> void:
	var w1 := sin(t * 3.0) * 1.2 + moving * sin(t * 11.0) * 2.4
	var w2 := sin(t * 3.0 + 1.5) * 1.2 + moving * sin(t * 11.0 + 1.5) * 2.4
	var w3 := sin(t * 3.0 + 3.0) * 1.2 + moving * sin(t * 11.0 + 3.0) * 2.4
	var pts: PackedVector2Array
	var hem: PackedVector2Array
	match mode:
		"front":
			pts = PackedVector2Array([Vector2(-12, -14), Vector2(12, -14), Vector2(25, 21 + w1), Vector2(0, 27 + w2), Vector2(-25, 21 + w3)])
			hem = PackedVector2Array([Vector2(25, 21 + w1), Vector2(0, 27 + w2), Vector2(-25, 21 + w3)])
		"back":
			pts = PackedVector2Array([Vector2(-13, -15), Vector2(13, -15), Vector2(17, 13 + w1), Vector2(0, 17 + w2), Vector2(-17, 13 + w3)])
			hem = PackedVector2Array([Vector2(17, 13 + w1), Vector2(0, 17 + w2), Vector2(-17, 13 + w3)])
		_:
			var fl := moving * (4.0 + 3.0 * sin(t * 10.0))
			pts = PackedVector2Array([Vector2(bk * 4, -15), Vector2(bk * 11, -12), Vector2(bk * (15 + fl), 8), Vector2(bk * (20 + fl * 1.5), 22 + w1), Vector2(bk * 6, 26 + w2)])
			hem = PackedVector2Array([Vector2(bk * (20 + fl * 1.5), 22 + w1), Vector2(bk * 6, 26 + w2)])
	_poly(ci, pts, main)
	# lipatan kain
	if mode == "front" or mode == "back":
		ci.draw_line(Vector2(-4, -12), Vector2(-9, 20 + w3 * 0.5), dark, 1.4, true)
		ci.draw_line(Vector2(4, -12), Vector2(9, 20 + w1 * 0.5), dark, 1.4, true)
	else:
		ci.draw_line(Vector2(bk * 7, -12), Vector2(bk * (11 + moving * 4), 24), dark, 1.4, true)
	ci.draw_polyline(hem, trim, 2.0, true)
	if mode == "back":
		ci.draw_rect(Rect2(-13, -17, 26, 4), dark)
		ci.draw_rect(Rect2(-13, -17, 26, 1.6), trim)


static func _jetpack(ci: CanvasItem, t: float, mode: String, bk: float, moving: float) -> void:
	var tanks: Array = []
	match mode:
		"front": tanks = [Vector2(-15.5, -4), Vector2(15.5, -4)]
		"back": tanks = [Vector2(-8, -3), Vector2(8, -3)]
		_: tanks = [Vector2(bk * 11, -3), Vector2(bk * 15.5, -1)]
	for i in tanks.size():
		var c: Vector2 = tanks[i]
		var shade := 0.82 if (mode == "side" and i == 1) else 1.0
		# api roket
		var flick := sin(t * 28.0 + i * 2.0)
		var len := 7.0 + moving * 9.0 + flick * 1.8
		var by := c.y + 14.0
		ci.draw_circle(Vector2(c.x, by + 4), 7.0, Color(1.0, 0.55, 0.1, 0.22 + moving * 0.15))
		ci.draw_colored_polygon(PackedVector2Array([Vector2(c.x - 3.2, by), Vector2(c.x + 3.2, by), Vector2(c.x, by + len)]), Color("#ff6d00"))
		ci.draw_colored_polygon(PackedVector2Array([Vector2(c.x - 1.7, by), Vector2(c.x + 1.7, by), Vector2(c.x, by + len * 0.6)]), Color("#ffee58"))
		# tabung
		ci.draw_rect(Rect2(c.x - 4.6, c.y - 13, 9.2, 27), OUT)
		ci.draw_rect(Rect2(c.x - 3.6, c.y - 12, 7.2, 25), Color("#cfd8dc") * Color(shade, shade, shade, 1))
		ci.draw_rect(Rect2(c.x - 3.6, c.y - 4, 7.2, 3.4), Color("#e53935"))
		ci.draw_rect(Rect2(c.x - 3.6, c.y - 12, 2.0, 25), Color(1, 1, 1, 0.5))
		ci.draw_rect(Rect2(c.x - 3.0, c.y + 13, 6.0, 2.6), Color("#37474f"))


static func _wings(ci: CanvasItem, t: float, mode: String, bk: float, moving: float, kind: String) -> void:
	var flap := sin(t * (3.0 + moving * 7.0)) * (0.16 + moving * 0.1)
	if mode == "side":
		_wing(ci, bk, Vector2(bk * 4.0, -12.0), flap - 0.15, 0.78, kind, true)
		_wing(ci, bk, Vector2(bk * 6.0, -11.0), flap + 0.05, 0.9, kind, false)
	else:
		for s in [-1.0, 1.0]:
			_wing(ci, s, Vector2(s * 6.0, -11.0), flap, 1.0, kind, false)


static func _wing(ci: CanvasItem, side: float, root: Vector2, flap: float, scale: float, kind: String, far: bool) -> void:
	var dim := Color(0.8, 0.8, 0.85, 1.0) if far else Color.WHITE
	if kind == "bat":
		var top := -0.95 + flap
		var tips: Array = []
		var lens := [38.0, 34.0, 27.0, 17.0]
		var angs := [top, top + 0.55, top + 1.05, top + 1.5]
		for i in 4:
			var a: float = angs[i]
			tips.append(root + Vector2(cos(a) * side, sin(a)) * (lens[i] * scale))
		var pts := PackedVector2Array([root, tips[0]])
		for i in 3:
			var mid: Vector2 = (tips[i] + tips[i + 1]) * 0.5
			pts.append(root + (mid - root) * 0.72)
			pts.append(tips[i + 1])
		_poly(ci, pts, Color("#6a1b9a") * dim)
		for i in 3:
			ci.draw_line(root, tips[i], Color("#3b0a57"), 1.3, true)
		return
	var n := 7 if kind == "rainbow" else 5
	var cols := [Color("#ff5252"), Color("#ff9800"), Color("#ffeb3b"), Color("#66bb6a"), Color("#29b6f6"), Color("#5c6bc0"), Color("#ab47bc")]
	var lens2 := [32.0, 36.0, 34.0, 30.0, 25.0, 19.0, 13.0]
	for k in n:
		var i := n - 1 - k                      # gambar dari bulu bawah ke atas
		var a := -0.85 + i * (1.75 / (n - 1)) + flap
		var tip: Vector2 = root + Vector2(cos(a) * side, sin(a)) * (float(lens2[i]) * scale)
		var fill: Color = (cols[i] if kind == "rainbow" else Color("#fafafa")) * dim
		var outline_fill := PackedVector2Array(_leaf(root, tip, 8.0 * scale, side * 1.2))
		ci.draw_colored_polygon(outline_fill, fill)
		var line := outline_fill.duplicate()
		line.append(outline_fill[0])
		ci.draw_polyline(line, Color("#90a4ae") if kind == "angel" else OUT, 1.2, true)


# ---------- jejak langkah ----------

static func _ramp(offsets: Array, colors: Array) -> Gradient:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array(offsets)
	g.colors = PackedColorArray(colors)
	return g


# Mengatur partikel jejak sesuai id. Mengembalikan false untuk "none" (partikel dimatikan).
static func setup_trail(p: CPUParticles2D, id: String) -> bool:
	if not is_instance_valid(p):
		return false

	p.emitting = false
	p.visible = id != "none"
	if id == "none":
		return false
	p.local_coords = false
	p.one_shot = false
	p.explosiveness = 0.0
	p.randomness = 0.3
	p.direction = Vector2.UP
	p.spread = 180.0
	p.color = Color.WHITE
	p.hue_variation_min = 0.0
	p.hue_variation_max = 0.0
	p.angular_velocity_min = 0.0
	p.angular_velocity_max = 0.0
	p.initial_velocity_min = 4.0
	p.initial_velocity_max = 18.0
	p.gravity = Vector2.ZERO
	p.material = null
	match id:
		"spark":
			p.texture = FX_TEX["spark"]
			p.amount = 22
			p.lifetime = 0.7
			p.gravity = Vector2(0, -10)
			p.scale_amount_min = 0.3
			p.scale_amount_max = 0.6
			p.color_ramp = _ramp([0.0, 1.0], [Color("#fff9c4"), Color(1.0, 0.85, 0.3, 0.0)])
		"bubble":
			p.texture = FX_TEX["bubble"]
			p.amount = 9
			p.lifetime = 1.2
			p.gravity = Vector2(0, -28)
			p.initial_velocity_max = 12.0
			p.scale_amount_min = 0.3
			p.scale_amount_max = 0.55
			p.color_ramp = _ramp([0.0, 1.0], [Color(0.75, 0.95, 1.0, 0.95), Color(0.75, 0.95, 1.0, 0.0)])
		"snow":
			p.texture = FX_TEX["flake"]
			p.amount = 16
			p.lifetime = 1.1
			p.gravity = Vector2(0, 16)
			p.angular_velocity_min = -120.0
			p.angular_velocity_max = 120.0
			p.scale_amount_min = 0.25
			p.scale_amount_max = 0.42
			p.color_ramp = _ramp([0.0, 1.0], [Color(0.9, 0.97, 1.0, 1.0), Color(0.7, 0.85, 1.0, 0.0)])
		"heart":
			p.texture = FX_TEX["heart"]
			p.amount = 8
			p.lifetime = 1.0
			p.gravity = Vector2(0, -26)
			p.initial_velocity_max = 12.0
			p.scale_amount_min = 0.3
			p.scale_amount_max = 0.5
			p.color_ramp = _ramp([0.0, 1.0], [Color("#ff5c93"), Color(1.0, 0.4, 0.6, 0.0)])
		"fire":
			p.texture = FX_TEX["soft"]
			p.amount = 34
			p.lifetime = 0.5
			p.gravity = Vector2(0, -80)
			p.initial_velocity_min = 6.0
			p.initial_velocity_max = 22.0
			p.scale_amount_min = 0.45
			p.scale_amount_max = 0.85
			p.color_ramp = _ramp([0.0, 0.45, 1.0], [Color("#fff59d"), Color("#ff9800"), Color(0.85, 0.2, 0.05, 0.0)])
			var add := CanvasItemMaterial.new()
			add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
			p.material = add
		"star":
			p.texture = FX_TEX["star"]
			p.amount = 14
			p.lifetime = 0.9
			p.initial_velocity_max = 36.0
			p.angular_velocity_min = -220.0
			p.angular_velocity_max = 220.0
			p.scale_amount_min = 0.3
			p.scale_amount_max = 0.55
			p.color = Color("#ff5252")
			p.hue_variation_min = -1.0
			p.hue_variation_max = 1.0
			p.color_ramp = _ramp([0.0, 0.7, 1.0], [Color.WHITE, Color.WHITE, Color(1, 1, 1, 0.0)])
		"rainbow":
			p.texture = FX_TEX["soft"]
			p.amount = 44
			p.lifetime = 0.6
			p.initial_velocity_min = 0.0
			p.initial_velocity_max = 2.0
			p.scale_amount_min = 0.5
			p.scale_amount_max = 0.6
			p.color_ramp = _ramp([0.0, 0.17, 0.34, 0.5, 0.67, 0.83, 1.0], [
				Color("#ff3d3d"), Color("#ff9800"), Color("#ffee33"), Color("#4cd964"),
				Color("#29b6f6"), Color("#7e57ff"), Color(0.7, 0.3, 1.0, 0.0)])
	return true


# ---------- ikon di toko ----------

# Arah badan yang dipakai di ikon kartu punggung supaya aksesorinya paling jelas terlihat.
const ICON_FACING := {"jetpack": "left", "cape_red": "down", "cape_blue": "down"}

const TRAIL_TEXTURE := {"spark": "spark", "bubble": "bubble", "snow": "flake", "heart": "heart",
	"fire": "soft", "star": "star", "rainbow": "soft"}
const TRAIL_COLOR := {"spark": Color("#ffe680"), "bubble": Color(0.75, 0.95, 1.0), "snow": Color(0.9, 0.97, 1.0),
	"heart": Color("#ff5c93"), "fire": Color("#ff9800")}
const RAINBOW := [Color("#ff3d3d"), Color("#ff9800"), Color("#ffee33"), Color("#4cd964"), Color("#29b6f6"), Color("#7e57ff")]


# Contoh jejak berupa deretan gambar mengecil, dipakai di kartu toko.
static func draw_trail_sample(ci: CanvasItem, id: String, t: float, from: Vector2, dir: Vector2) -> void:
	if id == "none":
		return
	var tex: Texture2D = FX_TEX[TRAIL_TEXTURE[id]]
	var n := 6
	for i in n:
		var u := i / float(n - 1)
		var pos := from + dir * (i * 11.0) + Vector2(0, sin(t * 3.0 + i * 0.9) * 3.0 - u * 6.0)
		var size := lerpf(20.0, 9.0, u) * (1.4 if id == "fire" else 1.0)
		var color: Color = TRAIL_COLOR.get(id, Color.WHITE)
		match id:
			"star": color = Color.from_hsv(fposmod(i * 0.15 + t * 0.2, 1.0), 0.7, 1.0)
			"rainbow": color = RAINBOW[i % RAINBOW.size()]
			"fire": color = Color("#fff59d").lerp(Color("#e64a19"), u)
		color.a = 1.0 - u * (0.45 if (id == "rainbow" or id == "fire") else 0.75)
		ci.draw_texture_rect(tex, Rect2(pos - Vector2(size, size) * 0.5, Vector2(size, size)), false, color)
