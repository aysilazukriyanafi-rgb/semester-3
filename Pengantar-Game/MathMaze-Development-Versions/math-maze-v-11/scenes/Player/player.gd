
extends CharacterBody2D
## Karakter pemain: gerak, animasi jalan, debu langkah, perisai, jejak, dan kedip saat terluka.

const Cosmetics = preload("res://scripts/cosmetics.gd")
const BASE_SPEED := 200.0
const BASE_SCALE := 0.25

var speed_scale := 1.0
var shielded := false
var hurt_time := 0.0
var t := 0.0
var facing := "down"
var moving := 0.0
var trail_on := false


@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var torch: PointLight2D = $Torch
@onready var dust: CPUParticles2D = $Dust
@onready var shield: Node2D = $Shield
@onready var trail: CPUParticles2D = $Trail


func _ready() -> void:
	anim.sprite_frames = Data.skin_frames(Data.skin)
	anim.offset = Data.SKIN_OFFSET
	anim.material = Data.skin_material(Data.skin)

	shield.draw.connect(_draw_shield)
	shield.hide()

	trail_on = Cosmetics.setup_trail(trail, Data.TRAILS[Data.trail]["id"])


func _physics_process(delta: float) -> void:
	t += delta
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = direction * BASE_SPEED * speed_scale
	move_and_slide()
	moving = move_toward(moving, 1.0 if direction != Vector2.ZERO else 0.0, delta * 6.0)

	if direction == Vector2.ZERO:
		anim.stop()
		anim.rotation = lerpf(anim.rotation, 0.0, 0.3)
		anim.scale = Vector2(BASE_SCALE, BASE_SCALE * (1.0 + sin(t * 2.5) * 0.012))
		return

	var rate := 16.0 * speed_scale
	anim.rotation = sin(t * rate) * 0.05
	anim.scale = Vector2(
		BASE_SCALE * (1.0 - sin(t * rate * 2.0) * 0.02),
		BASE_SCALE * (1.0 + sin(t * rate * 2.0) * 0.03)
	)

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


func flash_red() -> void:
	anim.modulate = Color(1.0, 0.35, 0.35)
	create_tween().tween_property(anim, "modulate", Color.WHITE, 0.4)


func _draw_shield() -> void:
	var pulse := 1.0 + sin(t * 8.0) * 0.06
	shield.draw_circle(Vector2(0, -22), 32.0 * pulse, Color(0.4, 0.8, 1.0, 0.16))
	shield.draw_arc(Vector2(0, -22), 32.0 * pulse, 0.0, TAU, 40, Color(0.55, 0.92, 1.0, 0.9), 2.5)
