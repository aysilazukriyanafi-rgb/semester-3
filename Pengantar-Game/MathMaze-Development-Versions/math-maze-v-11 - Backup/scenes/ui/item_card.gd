extends PanelContainer
## Satu kartu di toko: gambar item, nama, kelangkaan, dan tombol beli/pakai.
## Kartu dibuat oleh kode (shop.gd) dari data di Data.SKINS / HEADS / BACKS / TRAILS.

signal action(slot: String, index: int)

const Cosmetics = preload("res://scripts/cosmetics.gd")

var slot := "skin"
var index := 0
var t := 0.0
var face := "down"

@onready var body: Sprite2D = $Box/IconBox/Body
@onready var back_layer: Node2D = $Box/IconBox/BackLayer
@onready var head_layer: Node2D = $Box/IconBox/HeadLayer
@onready var trail_layer: Node2D = $Box/IconBox/TrailLayer
@onready var name_label: Label = $Box/NameLabel
@onready var rarity_label: Label = $Box/RarityLabel
@onready var button: Button = $Box/ActionButton
@onready var icon_box: Control = $Box/IconBox


func _ready() -> void:
	back_layer.draw.connect(_draw_back_layer)
	head_layer.draw.connect(func(): if slot == "head": Cosmetics.draw_head(head_layer, _id(), t, face, 0.0, Vector2(0.0, Data.SKINS[Data.skin]["top"])))
	trail_layer.draw.connect(func(): if slot == "trail": Cosmetics.draw_trail_sample(trail_layer, _id(), t, Vector2(66, 62), Vector2(-1, 0)))
	button.pressed.connect(func(): action.emit(slot, index))


func _id() -> String:
	return Data.items_of(slot)[index].get("id", "")


# Kartu skin menampilkan jubah bawaan skin itu; kartu punggung menampilkan aksesorinya.
func _draw_back_layer() -> void:
	if slot == "back":
		Cosmetics.draw_back(back_layer, _id(), t, face, 0.3)
	elif slot == "skin":
		Cosmetics.draw_skin_cape(back_layer, Data.skin_cape(index), t, face, 0.2)


func setup(p_slot: String, p_index: int) -> void:
	slot = p_slot
	index = p_index
	face = "down"
	var info: Dictionary = Data.items_of(slot)[index]
	name_label.text = info["name"]
	rarity_label.text = Data.RARITY[info["rarity"]]
	rarity_label.add_theme_color_override("font_color", Data.RARITY_COLOR[info["rarity"]])
	# gambar: badan dipasang sesuai jenis kartu
	var skin_index: int = index if slot == "skin" else Data.skin
	body.material = Data.skin_material(skin_index)
	body.offset = Data.SKIN_OFFSET
	var k := 1.15
	var center := Vector2(56, 48)
	var facing := "down"
	match slot:
		"head":
			k = 1.5
			center = Vector2(56, 100)
		"back":
			k = 0.95
			facing = Cosmetics.ICON_FACING.get(_id(), "down")
		"trail":
			k = 0.8
			center = Vector2(86, 50)
			facing = "right"
	face = facing
	body.texture = Data.skin_texture(skin_index, facing)
	body.position = center
	body.scale = Vector2(0.25, 0.25) * k
	for layer in [back_layer, head_layer]:
		layer.position = center
		layer.scale = Vector2(k, k)
	trail_layer.position = Vector2.ZERO
	refresh()


# Memperbarui tombol dan bingkai sesuai koin dan item yang dipakai.
func refresh() -> void:
	var info: Dictionary = Data.items_of(slot)[index]
	var owned: bool = Data.owned_of(slot).has(index)
	var worn: bool = Data.equipped(slot) == index
	button.text = "Dipakai" if worn else ("Pakai" if owned else "%d koin" % info["price"])
	button.disabled = worn or (not owned and Data.coins < info["price"])
	icon_box.modulate = Color.WHITE if (owned or Data.coins >= info["price"]) else Color(0.7, 0.7, 0.75)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.17, 0.11, 0.07, 0.95)
	style.border_color = Data.RARITY_COLOR[info["rarity"]]
	style.set_border_width_all(4 if worn else 2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(6)
	add_theme_stylebox_override("panel", style)


func _process(delta: float) -> void:
	t += delta
	if slot == "back" or slot == "head" or slot == "trail":
		back_layer.queue_redraw()
		head_layer.queue_redraw()
		trail_layer.queue_redraw()
