extends CharacterBody2D
## Kontrol karakter: gerak stabil, animasi empat arah, debu langkah, perisai, dan efek terluka.
## Catatan visual: animasi sprite menjadi sumber gerakan utama. Hindari rotasi/skala
## tambahan pada AnimatedSprite2D karena dapat membuat karakter tampak bergoyang.

const BASE_SPEED := 200.0

@export_range(1.0, 20.0, 0.5) var walk_animation_speed := 7.0

var speed_scale := 1.0
var shielded := false
var hurt_time := 0.0
var facing := "down"

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var torch: PointLight2D = $Torch
@onready var dust: CPUParticles2D = $Dust
@onready var shield: Node2D = $Shield


func _ready() -> void:
	# Pertahankan sistem skin lama sementara aset kostum baru disiapkan.
	anim.material = Data.skin_material(Data.skin)
	anim.rotation = 0.0
	shield.draw.connect(_draw_shield)
	shield.hide()
	_set_idle_pose()


func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = direction * BASE_SPEED * speed_scale
	move_and_slide()

	if direction.length_squared() < 0.001:
		dust.emitting = false
		_set_idle_pose()
		return

	dust.emitting = true
	_update_facing(direction)
	_play_walk_animation()


func _process(delta: float) -> void:
	if hurt_time > 0.0:
		hurt_time -= delta
		anim.visible = int(hurt_time * 14.0) % 2 == 0
	else:
		anim.visible = true

	shield.visible = shielded
	if shielded:
		shield.queue_redraw()


func _update_facing(direction: Vector2) -> void:
	# Prioritaskan sumbu yang gerakannya paling besar agar arah diagonal konsisten.
	if absf(direction.x) > absf(direction.y):
		facing = "left" if direction.x < 0.0 else "right"
	else:
		facing = "up" if direction.y < 0.0 else "down"


func _play_walk_animation() -> void:
	if anim.animation != facing or not anim.is_playing():
		anim.play(facing)
	anim.speed_scale = walk_animation_speed * speed_scale


func _set_idle_pose() -> void:
	# Gunakan frame pertama sebagai pose diam agar tidak berhenti di tengah langkah.
	if anim.animation != facing:
		anim.animation = facing
	anim.stop()
	anim.frame = 0
	anim.speed_scale = 1.0
	anim.rotation = 0.0


func flash_red() -> void:
	anim.modulate = Color(1.0, 0.45, 0.45)
	var tween := create_tween()
	tween.tween_property(anim, "modulate", Color.WHITE, 0.35)


func _draw_shield() -> void:
	var pulse := 1.0 + sin(Time.get_ticks_msec() / 1000.0 * 8.0) * 0.06
	shield.draw_circle(Vector2(0, -22), 32.0 * pulse, Color(0.4, 0.8, 1.0, 0.16))
	shield.draw_arc(Vector2(0, -22), 32.0 * pulse, 0.0, TAU, 40, Color(0.55, 0.92, 1.0, 0.9), 2.5)
