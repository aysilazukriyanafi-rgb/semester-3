extends CharacterBody2D
## Karakter pemain: gerak, animasi jalan, debu langkah, perisai, aksesori, jejak, dan kedip saat terluka.

const Cosmetics = preload("res://scripts/cosmetics.gd")
const BASE_SPEED := 200.0
const BASE_SCALE := 0.25

var speed_scale := 1.0       # naik saat memakai sepatu kilat
var shielded := false
var hurt_time := 0.0         # sisa waktu kebal setelah terluka
var t := 0.0
var facing := "down"         # arah terakhir: down, up, left, right
var moving := 0.0            # 0..1, dihaluskan; dipakai animasi jubah, sayap, dan api jetpack
var head_id := "none"
var back_id := "none"
var trail_on := false
var cape_colors: Array = []   # jubah bawaan skin (kosong = tanpa jubah)
var hat_top := Cosmetics.HAT_TOP

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var torch: PointLight2D = $Torch
@onready var dust: CPUParticles2D = $Dust
@onready var shield: Node2D = $Shield
@onready var head_item: Node2D = $HeadItem
@onready var back_item: Node2D = $BackItem
@onready var trail: CPUParticles2D = $Trail


func _ready() -> void:
	anim.sprite_frames = Data.skin_frames(Data.skin)
	anim.offset = Data.SKIN_OFFSET
	anim.material = Data.skin_material(Data.skin)
	cape_colors = Data.skin_cape(Data.skin)
	hat_top = Vector2(0.0, Data.SKINS[Data.skin]["top"])
	shield.draw.connect(_draw_shield)
	shield.hide()
	head_id = Data.HEADS[Data.head]["id"]
	back_id = Data.BACKS[Data.back]["id"]
	trail_on = Cosmetics.setup_trail(trail, Data.TRAILS[Data.trail]["id"])
	head_item.draw.connect(func(): Cosmetics.draw_head(head_item, head_id, t, facing, moving, hat_top))
	back_item.draw.connect(_draw_back)


func _physics_process(delta: float) -> void:
	t += delta
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = direction * BASE_SPEED * speed_scale
	move_and_slide()
	dust.emitting = direction != Vector2.ZERO
	trail.emitting = trail_on and direction != Vector2.ZERO
	moving = move_toward(moving, 1.0 if direction != Vector2.ZERO else 0.0, delta * 6.0)

	if direction == Vector2.ZERO:
		anim.stop()
		anim.rotation = lerpf(anim.rotation, 0.0, 0.3)
		# bernapas pelan saat diam
		anim.scale = Vector2(BASE_SCALE, BASE_SCALE * (1.0 + sin(t * 2.5) * 0.012))
		return

	# badan sedikit bergoyang dan memantul saat berjalan
	var rate := 16.0 * speed_scale
	anim.rotation = sin(t * rate) * 0.05
	anim.scale = Vector2(BASE_SCALE * (1.0 - sin(t * rate * 2.0) * 0.02), BASE_SCALE * (1.0 + sin(t * rate * 2.0) * 0.03))
	var dir_name: String
	if absf(direction.x) > absf(direction.y):
		dir_name = "left" if direction.x < 0 else "right"
	else:
		dir_name = "up" if direction.y < 0 else "down"
	facing = dir_name
	if anim.animation != dir_name or not anim.is_playing():
		anim.play(dir_name)
	anim.speed_scale = speed_scale


func _process(delta: float) -> void:
	if hurt_time > 0.0:
		hurt_time -= delta
		anim.visible = int(hurt_time * 14.0) % 2 == 0
	else:
		anim.visible = true
	shield.visible = shielded
	if shielded:
		shield.queue_redraw()
	_update_items()


# Aksesori punggung menggantikan jubah bawaan skin.
func _draw_back() -> void:
	if back_id != "none":
		Cosmetics.draw_back(back_item, back_id, t, facing, moving)
	else:
		Cosmetics.draw_skin_cape(back_item, cape_colors, t, facing, moving)


# Aksesori mengikuti goyangan dan napas badan.
func _update_items() -> void:
	for item in [head_item, back_item]:
		item.visible = anim.visible
		item.rotation = anim.rotation
		item.scale = anim.scale / BASE_SCALE
	if head_id != "none":
		head_item.queue_redraw()
	if back_id != "none" or not cape_colors.is_empty():
		back_item.z_index = 1 if Cosmetics.back_in_front(facing) else -1
		back_item.queue_redraw()


# Berkedip merah sebentar.
func flash_red() -> void:
	anim.modulate = Color(1.0, 0.35, 0.35)
	create_tween().tween_property(anim, "modulate", Color.WHITE, 0.4)


func _draw_shield() -> void:
	var pulse := 1.0 + sin(t * 8.0) * 0.06
	shield.draw_circle(Vector2(0, -22), 32.0 * pulse, Color(0.4, 0.8, 1.0, 0.16))
	shield.draw_arc(Vector2(0, -22), 32.0 * pulse, 0.0, TAU, 40, Color(0.55, 0.92, 1.0, 0.9), 2.5)
