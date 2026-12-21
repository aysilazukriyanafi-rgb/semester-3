extends CharacterBody2D
## Karakter pemain: gerak, animasi jalan, debu langkah, perisai, dan kedip saat terluka.

const BASE_SPEED := 200.0
const BASE_SCALE := 0.25

var speed_scale := 1.0       # naik saat memakai sepatu kilat
var shielded := false
var hurt_time := 0.0         # sisa waktu kebal setelah terluka
var t := 0.0

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var torch: PointLight2D = $Torch
@onready var dust: CPUParticles2D = $Dust
@onready var shield: Node2D = $Shield


func _ready() -> void:
	anim.material = Data.skin_material(Data.skin)
	shield.draw.connect(_draw_shield)
	shield.hide()


func _physics_process(delta: float) -> void:
	t += delta
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = direction * BASE_SPEED * speed_scale
	move_and_slide()
	dust.emitting = direction != Vector2.ZERO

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


# Berkedip merah sebentar.
func flash_red() -> void:
	anim.modulate = Color(1.0, 0.35, 0.35)
	create_tween().tween_property(anim, "modulate", Color.WHITE, 0.4)


func _draw_shield() -> void:
	var pulse := 1.0 + sin(t * 8.0) * 0.06
	shield.draw_circle(Vector2(0, -22), 32.0 * pulse, Color(0.4, 0.8, 1.0, 0.16))
	shield.draw_arc(Vector2(0, -22), 32.0 * pulse, 0.0, TAU, 40, Color(0.55, 0.92, 1.0, 0.9), 2.5)
