
extends Control
## Toko: skin dan misi harian.

const Fx = preload("res://scripts/fx.gd")
const CARD := preload("res://scenes/ui/item_card.tscn")
const CONTENT := "Center/Board/Content/"

const PAGES := {
	"skin": "SkinPage",
	"mission": "MissionPage"
}

const TABS := {
	"skin": "SkinTab",
	"mission": "MissionTab"
}

const FACES := ["down", "left", "up", "right"]

var cards := {
	"skin": []
}

var current := "skin"
var face_index := 0
var preview_time := 0.0

@onready var coin_label: Label = get_node(
	CONTENT + "CoinLabel"
)

@onready var body: Sprite2D = get_node(
	CONTENT + "Body/Preview/Stage/Character/Body"
)

@onready var character: Node2D = get_node(
	CONTENT + "Body/Preview/Stage/Character"
)

@onready var look_label: Label = get_node(
	CONTENT + "Body/Preview/LookLabel"
)


func _ready() -> void:
	# Pastikan karakter preview terlihat.
	character.visible = true
	body.visible = true

	# Membuat kartu khusus skin.
	for slot in cards:
		var grid: GridContainer = get_node(
			CONTENT + "Body/Right/Pages/%s" % PAGES[slot]
		)

		for i in Data.items_of(slot).size():
			var card = CARD.instantiate()
			grid.add_child(card)
			card.setup(slot, i)
			card.action.connect(_on_card_action)
			cards[slot].append(card)

	_show_page("skin")
	_refresh()


func _process(delta: float) -> void:
	# Animasi mengambang karakter preview.
	preview_time += delta
	character.position.y = (
		150.0 + sin(preview_time * 2.4) * 3.0
	)


# ---------- Navigasi halaman ----------

func _show_page(page: String) -> void:
	if not PAGES.has(page):
		return

	current = page

	for key in PAGES:
		var page_node = get_node(
			CONTENT + "Body/Right/Pages/%s" % PAGES[key]
		)

		page_node.visible = key == page

		var tab: Button = get_node(
			CONTENT + "Body/Right/TabBar/%s" % TABS[key]
		)

		tab.set_pressed_no_signal(key == page)

	if page == "mission":
		_refresh_missions()


func _on_tab_pressed(page: String) -> void:
	_show_page(page)


# ---------- Skin ----------

func _on_card_action(slot: String, index: int) -> void:
	# Toko hanya mengizinkan kategori skin.
	if slot != "skin":
		return

	var was_owned: bool = Data.owned_of(slot).has(index)

	if Data.buy_or_use(slot, index):
		Sfx.play("powerup" if not was_owned else "click")

		if not was_owned:
			Fx.confetti(self, 1280.0)

		_refresh()
		Fx.pop(character, 1.08, 0.3)


func _on_turn_button_pressed() -> void:
	face_index = (face_index + 1) % FACES.size()
	_refresh_preview()


func _refresh_preview() -> void:
	# Memastikan referensi karakter tersedia.
	if not is_instance_valid(body):
		return

	if not is_instance_valid(character):
		return

	body.texture = Data.skin_texture(
		Data.skin,
		FACES[face_index]
	)

	body.offset = Data.SKIN_OFFSET
	body.material = Data.skin_material(Data.skin)

	look_label.text = Data.SKINS[Data.skin]["name"]

	character.visible = true
	body.visible = true


func _refresh() -> void:
	coin_label.text = "Koinmu: %d" % Data.coins

	# Memperbarui kartu skin.
	for slot in cards:
		for card in cards[slot]:
			card.refresh()

	_refresh_preview()

	# Memperbarui jumlah misi yang bisa diklaim.
	var claimable := Data.claimable_count()

	var mission_tab: Button = get_node(
		CONTENT + "Body/Right/TabBar/MissionTab"
	)

	mission_tab.text = (
		"Misi (%d)" % claimable
		if claimable > 0
		else "Misi"
	)

	if current == "mission":
		_refresh_missions()


# ---------- Misi harian ----------

func _refresh_missions() -> void:
	var page := get_node(
		CONTENT + "Body/Right/Pages/MissionPage"
	)

	for i in Data.MISSIONS_PER_DAY:
		var row: Control = page.get_node(
			"Mission%d" % (i + 1)
		)

		row.visible = i < Data.missions.size()

		if not row.visible:
			continue

		var def := Data.mission_def(
			Data.missions[i]["id"]
		)

		var done := Data.mission_done(i)
		var claimed: bool = Data.missions[i]["claimed"]

		row.get_node("Row/Text").text = Data.mission_text(i)

		var bar: ProgressBar = row.get_node("Row/Bar")
		bar.max_value = def["target"]
		bar.value = Data.missions[i]["progress"]

		row.get_node("Row/Count").text = "%d/%d" % [
			Data.missions[i]["progress"],
			def["target"]
		]

		row.get_node("Row/Reward").text = (
			"+%d koin" % def["reward"]
		)

		var claim_button: Button = row.get_node(
			"Row/ClaimButton"
		)

		claim_button.text = "Diambil" if claimed else "Ambil"
		claim_button.disabled = claimed or not done

	var bonus: Button = page.get_node(
		"Bonus/ClaimButton"
	)

	bonus.text = "Diambil" if Data.bonus_claimed else "Ambil"
	bonus.disabled = (
		Data.bonus_claimed or not Data.all_claimed()
	)

	page.get_node("Bonus/Text").text = (
		"Bonus ketiga misi selesai: +%d koin"
		% Data.MISSION_BONUS
	)

	page.get_node("Footer").text = (
		"Hari beruntun: %d  |  Misi baru muncul besok"
		% Data.streak_days
	)


func _on_claim_pressed(index: int) -> void:
	var reward := Data.claim_mission(index)

	if reward > 0:
		Sfx.play("star")
		Fx.confetti(self, 1280.0)
		_refresh()


func _on_bonus_claim_pressed() -> void:
	if Data.claim_bonus() > 0:
		Sfx.play("win")
		Fx.confetti(self, 1280.0)
		_refresh()


# ---------- Kembali ----------

func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file(
		"res://scenes/ui/level_select.tscn"
	)
