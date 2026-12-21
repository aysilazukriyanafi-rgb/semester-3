extends RefCounted
## Fungsi bantu untuk membuat tampilan dengan gaya kuil yang seragam.

const GOLD := Color("#E8C170")
const CREAM := Color("#F5E8D2")


static func box(bg: Color, border: Color, width := 3, radius := 12, margin := 10) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(width)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(margin)
	return s


static func panel(margin := 24) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(Color("#302116f2"), Color("#D8AE62"), 4, 18, margin))
	return p


static func label(text: String, size := 22, color := CREAM) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


static func button(text: String, action: Callable, width := 260.0, size := 22) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(width, 48)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_color_override("font_color", CREAM)
	b.add_theme_stylebox_override("normal", box(Color("#5B3D2A"), Color("#B88A52"), 2, 10))
	b.add_theme_stylebox_override("hover", box(Color("#7d5739"), GOLD, 3, 10))
	b.add_theme_stylebox_override("pressed", box(Color("#3D2A1D"), GOLD, 3, 10))
	b.add_theme_stylebox_override("disabled", box(Color("#3a322c"), Color("#6b5d4d"), 2, 10))
	b.pressed.connect(action)
	return b


# Tombol transparan di atas tombol yang sudah tergambar pada gambar latar.
static func hotspot(parent: Node, rect: Rect2, action: Callable) -> Button:
	var b := Button.new()
	b.position = rect.position
	b.size = rect.size
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("pressed", box(Color(0, 0, 0, 0.2), GOLD))
	b.add_theme_stylebox_override("hover", box(Color(1, 1, 1, 0.12), GOLD))
	b.pressed.connect(action)
	parent.add_child(b)
	return b


static func background(parent: Node, path: String, dim := 0.0) -> void:
	var t := TextureRect.new()
	t.texture = load(path)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.size = Vector2(1280, 720)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(t)
	if dim > 0.0:
		var c := ColorRect.new()
		c.color = Color(0, 0, 0, dim)
		c.size = Vector2(1280, 720)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parent.add_child(c)


static func vbox(separation := 12) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", separation)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	return v


static func hbox(separation := 12) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", separation)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	return h


# Kotak di tengah layar. Mengembalikan wadah isi.
static func centered(parent: Node, width := 600.0) -> VBoxContainer:
	var center := CenterContainer.new()
	center.size = Vector2(1280, 720)
	parent.add_child(center)
	var p := panel()
	p.custom_minimum_size.x = width
	center.add_child(p)
	var v := vbox()
	p.add_child(v)
	return v


# Baris bintang (digambar sendiri supaya tidak tergantung font).
static func star_row(count: int, radius := 16.0) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(radius * 7.5, radius * 2.2)
	c.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func() -> void:
		for i in 3:
			var points := PackedVector2Array()
			var mid := Vector2(radius * (1.25 + i * 2.5), radius * 1.1)
			for k in 10:
				var r := radius if k % 2 == 0 else radius * 0.45
				points.append(mid + Vector2.from_angle(-PI / 2 + k * PI / 5) * r)
			c.draw_colored_polygon(points, Color("#ffd23f") if i < count else Color("#6b5d4d"))
	)
	return c


static func time_text(seconds: float) -> String:
	return "%02d:%02d" % [int(seconds) / 60, int(seconds) % 60]
