extends RefCounted
## Efek visual kecil: ledakan partikel, teks melayang, konfeti, getar layar.


static func burst(parent: Node, pos: Vector2, color: Color, amount := 14, speed := 120.0,
		life := 0.5, gravity := 0.0, size := 3.0) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.position = pos
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = amount
	p.lifetime = life
	p.direction = Vector2.UP
	p.spread = 180.0
	p.initial_velocity_min = speed * 0.5
	p.initial_velocity_max = speed
	p.gravity = Vector2(0, gravity)
	p.scale_amount_min = size * 0.6
	p.scale_amount_max = size
	p.color = color
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 1.0])
	fade.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
	p.color_ramp = fade
	parent.add_child(p)
	p.emitting = true
	p.get_tree().create_timer(life + 0.4).timeout.connect(p.queue_free)
	return p


static func float_text(parent: Node, pos: Vector2, text: String, color := Color.WHITE, size := 22) -> void:
	var l := Label.new()
	l.text = text
	l.size = Vector2(240, 34)
	# Teks yang masih tampil di dekat posisi ini didorong ke atas agar tidak menumpuk.
	var stack := 0
	for c in parent.get_children():
		if c is Label and c.has_meta("ft") and absf(c.position.x - (pos.x - 120.0)) < 200.0 \
				and absf(c.position.y - (pos.y - 30.0)) < 120.0:
			stack += 1
	l.set_meta("ft", true)
	l.position = pos - Vector2(120, 30 + 30 * mini(stack, 3))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 6)
	parent.add_child(l)
	var t := l.create_tween().set_parallel(true)
	t.tween_property(l, "position:y", l.position.y - 50.0, 0.9).set_ease(Tween.EASE_OUT)
	t.tween_property(l, "modulate:a", 0.0, 0.5).set_delay(0.5)
	t.chain().tween_callback(l.queue_free)


# Konfeti jatuh dari atas layar. Taruh di CanvasLayer.
static func confetti(parent: Node, width := 1280.0) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.position = Vector2(width / 2.0, -10)
	p.one_shot = true
	p.amount = 120
	p.lifetime = 3.0
	p.explosiveness = 0.35
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(width / 2.0, 6)
	p.direction = Vector2.DOWN
	p.spread = 25.0
	p.gravity = Vector2(0, 260)
	p.initial_velocity_min = 140.0
	p.initial_velocity_max = 320.0
	p.angular_velocity_min = -360.0
	p.angular_velocity_max = 360.0
	p.scale_amount_min = 5.0
	p.scale_amount_max = 9.0
	p.color = Color(1.0, 0.35, 0.35)
	p.hue_variation_min = -1.0
	p.hue_variation_max = 1.0
	parent.add_child(p)
	p.emitting = true
	p.get_tree().create_timer(4.0).timeout.connect(p.queue_free)
	return p


static func shake(camera: Camera2D, strength := 8.0, duration := 0.3) -> void:
	if camera == null:
		return
	if camera.has_meta("shake"):
		var old: Tween = camera.get_meta("shake")
		if old and old.is_valid():
			old.kill()
	var t := camera.create_tween()
	var steps := maxi(int(duration / 0.04), 1)
	for i in steps:
		var amount := strength * (1.0 - float(i) / steps)
		t.tween_property(camera, "offset", Vector2(randf_range(-1, 1), randf_range(-1, 1)) * amount, 0.04)
	t.tween_property(camera, "offset", Vector2.ZERO, 0.04)
	camera.set_meta("shake", t)


# Membesar sebentar lalu kembali (efek "pop").
static func pop(node: CanvasItem, size := 1.18, time := 0.2) -> void:
	if node is Control:
		node.pivot_offset = node.size / 2.0
	var t := node.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(node, "scale", Vector2(size, size), time * 0.5)
	t.tween_property(node, "scale", Vector2.ONE, time * 0.5)
