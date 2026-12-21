extends CharacterBody2D
## Karakter pemain. Animasi diatur di node AnimatedSprite2D.

const SPEED := 200.0

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var torch: PointLight2D = $Torch


func _ready() -> void:
	anim.material = Data.skin_material(Data.skin)


func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = direction * SPEED
	move_and_slide()

	if direction == Vector2.ZERO:
		anim.stop()
		return
	var dir_name: String
	if absf(direction.x) > absf(direction.y):
		dir_name = "left" if direction.x < 0 else "right"
	else:
		dir_name = "up" if direction.y < 0 else "down"
	if anim.animation != dir_name or not anim.is_playing():
		anim.play(dir_name)
