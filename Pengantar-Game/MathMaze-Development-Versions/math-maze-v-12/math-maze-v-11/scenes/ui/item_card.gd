extends PanelContainer
## Satu kartu di toko: gambar item, nama, kelangkaan, dan tombol beli/pakai.
## Kartu dibuat oleh kode (shop.gd) dari data di Data.SKINS.

signal action(index: int)

var index := 0

@onready var body: Sprite2D = $Box/IconBox/Body
@onready var name_label: Label = $Box/NameLabel
@onready var rarity_label: Label = $Box/RarityLabel
@onready var button: Button = $Box/ActionButton
@onready var icon_box: Control = $Box/IconBox


func _ready() -> void:
	button.pressed.connect(func(): action.emit(index))


func setup(p_index: int) -> void:
	index = p_index
	var info: Dictionary = Data.SKINS[index]
	name_label.text = info["name"]
	rarity_label.text = Data.RARITY[info["rarity"]]
	rarity_label.add_theme_color_override("font_color", Data.RARITY_COLOR[info["rarity"]])
	body.material = Data.skin_material(index)
	body.offset = Data.SKIN_OFFSET
	body.texture = Data.skin_texture(index, "down")
	body.position = Vector2(56, 48)
	body.scale = Vector2(0.25, 0.25) * 1.15
	refresh()


# Memperbarui tombol dan bingkai sesuai koin dan item yang dipakai.
func refresh() -> void:
	var info: Dictionary = Data.SKINS[index]
	var owned: bool = Data.owned.has(index)
	var worn: bool = Data.skin == index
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

