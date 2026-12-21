extends Control
## Toko: skin, topi, aksesori punggung, jejak langkah, dan misi harian.

const Fx = preload("res://scripts/fx.gd")
const Cosmetics = preload("res://scripts/cosmetics.gd")
const CARD := preload("res://scenes/ui/item_card.tscn")
const CONTENT := "Center/Board/Content/"
const PAGES := {"skin": "SkinPage", "head": "HeadPage", "back": "BackPage", "trail": "TrailPage", "mission": "MissionPage"}
const TABS := {"skin": "SkinTab", "head": "HeadTab", "back": "BackTab", "trail": "TrailTab", "mission": "MissionTab"}
const FACES := ["down", "left", "up", "right"]

var cards := {"skin": [], "head": [], "back": [], "trail": []}
var current := "skin"
var face_index := 0
var t := 0.0

@onready var coin_label: Label = get_node(CONTENT + "CoinLabel")
@onready var body: Sprite2D = get_node(CONTENT + "Body/Preview/Stage/Character/Body")
@onready var back_item: Node2D = get_node(CONTENT + "Body/Preview/Stage/Character/BackItem")
@onready var head_item: Node2D = get_node(CONTENT + "Body/Preview/Stage/Character/HeadItem")
@onready var character: Node2D = get_node(CONTENT + "Body/Preview/Stage/Character")
@onready var orbit: Node2D = get_node(CONTENT + "Body/Preview/Stage/Orbit")
@onready var trail: CPUParticles2D = get_node(CONTENT + "Body/Preview/Stage/Orbit/Trail")
@onready var look_label: Label = get_node(CONTENT + "Body/Preview/LookLabel")


func _ready() -> void:
	for slot in cards:
		var grid: GridContainer = get_node(CONTENT + "Body/Right/Pages/%s" % PAGES[slot])
		for i in Data.items_of(slot).size():
			var card = CARD.instantiate()
			grid.add_child(card)
			card.setup(slot, i)
			card.action.connect(_on_card_action)
			cards[slot].append(card)
	head_item.draw.connect(func(): Cosmetics.draw_head(head_item, Data.HEADS[Data.head]["id"], t, FACES[face_index], 0.4, Vector2(0.0, Data.SKINS[Data.skin]["top"])))
	back_item.draw.connect(_draw_back)
	_show_page("skin")
	_refresh()


# Aksesori punggung menggantikan jubah bawaan skin.
func _draw_back() -> void:
	var id: String = Data.BACKS[Data.back]["id"]
	if id != "none":
		Cosmetics.draw_back(back_item, id, t, FACES[face_index], 0.4)
	else:
		Cosmetics.draw_skin_cape(back_item, Data.skin_cape(Data.skin), t, FACES[face_index], 0.4)


func _process(delta: float) -> void:
	t += delta
	character.position.y = 150.0 + sin(t * 2.4) * 3.0
	head_item.queue_redraw()
	back_item.queue_redraw()
	# pemancar jejak berputar di kaki karakter supaya jejaknya terlihat
	orbit.position = Vector2(120.0 + cos(t * 2.6) * 62.0, 238.0 + sin(t * 2.6) * 9.0)


func _show_page(page: String) -> void:
	current = page
	for key in PAGES:
		get_node(CONTENT + "Body/Right/Pages/%s" % PAGES[key]).visible = key == page
		(get_node(CONTENT + "Body/Right/TabBar/%s" % TABS[key]) as Button).set_pressed_no_signal(key == page)
	if page == "mission":
		_refresh_missions()


func _on_tab_pressed(page: String) -> void:
	_show_page(page)


func _on_card_action(slot: String, index: int) -> void:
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
	body.texture = Data.skin_texture(Data.skin, FACES[face_index])
	body.offset = Data.SKIN_OFFSET
	body.material = Data.skin_material(Data.skin)
	back_item.z_index = 3 if Cosmetics.back_in_front(FACES[face_index]) else 0
	var on := Cosmetics.setup_trail(trail, Data.TRAILS[Data.trail]["id"])
	trail.emitting = on
	trail.scale_amount_min *= 1.4
	trail.scale_amount_max *= 1.4
	trail.initial_velocity_min *= 1.5
	trail.initial_velocity_max *= 1.5
	look_label.text = "%s\n%s  |  %s  |  %s" % [Data.SKINS[Data.skin]["name"], Data.HEADS[Data.head]["name"],
		Data.BACKS[Data.back]["name"], Data.TRAILS[Data.trail]["name"]]


func _refresh() -> void:
	coin_label.text = "Koinmu: %d" % Data.coins
	for slot in cards:
		for c in cards[slot]:
			c.refresh()
	_refresh_preview()
	var claimable := Data.claimable_count()
	(get_node(CONTENT + "Body/Right/TabBar/MissionTab") as Button).text = "Misi (%d)" % claimable if claimable > 0 else "Misi"
	if current == "mission":
		_refresh_missions()


# ---------- Misi harian ----------

func _refresh_missions() -> void:
	var page := get_node(CONTENT + "Body/Right/Pages/MissionPage")
	for i in Data.MISSIONS_PER_DAY:
		var row: Control = page.get_node("Mission%d" % (i + 1))
		row.visible = i < Data.missions.size()
		if not row.visible:
			continue
		var def := Data.mission_def(Data.missions[i]["id"])
		var done := Data.mission_done(i)
		var claimed: bool = Data.missions[i]["claimed"]
		row.get_node("Row/Text").text = Data.mission_text(i)
		var bar: ProgressBar = row.get_node("Row/Bar")
		bar.max_value = def["target"]
		bar.value = Data.missions[i]["progress"]
		row.get_node("Row/Count").text = "%d/%d" % [Data.missions[i]["progress"], def["target"]]
		row.get_node("Row/Reward").text = "+%d koin" % def["reward"]
		var b: Button = row.get_node("Row/ClaimButton")
		b.text = "Diambil" if claimed else "Ambil"
		b.disabled = claimed or not done
	var bonus: Button = page.get_node("Bonus/ClaimButton")
	bonus.text = "Diambil" if Data.bonus_claimed else "Ambil"
	bonus.disabled = Data.bonus_claimed or not Data.all_claimed()
	page.get_node("Bonus/Text").text = "Bonus ketiga misi selesai: +%d koin" % Data.MISSION_BONUS
	page.get_node("Footer").text = "Hari beruntun: %d  |  Misi baru muncul besok" % Data.streak_days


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


func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/level_select.tscn")
