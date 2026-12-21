extends CharacterBody2D
## Karakter pemain.

const SPEED := 200.0
const FRAMES := {
	"down": ["walk_down", "walk_down2"],
	"left": ["walk_left", "walk_left2"],
	"right": ["walk_right", "walk_right1"],
	"up": ["walk_up1", "walk_up2", "walk_up3"],
}

var sprite: AnimatedSprite2D


static func make_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	for dir in FRAMES:
		frames.add_animation(dir)
		frames.set_animation_speed(dir, 7.0)
		for file in FRAMES[dir]:
			frames.add_frame(dir, load("res://assets/characters/frames/%s.png" % file))
	return frames


func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 19.0
	shape.shape = circle
	add_child(shape)

	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = make_frames()
	sprite.animation = "down"
	sprite.scale = Vector2(0.25, 0.25)
	sprite.position = Vector2(0, -20)
	sprite.material = Data.skin_material(Data.skin)
	add_child(sprite)


func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = direction * SPEED
	move_and_slide()

	if direction == Vector2.ZERO:
		sprite.stop()
		return
	var dir_name: String
	if absf(direction.x) > absf(direction.y):
		dir_name = "left" if direction.x < 0 else "right"
	else:
		dir_name = "up" if direction.y < 0 else "down"
	if sprite.animation != dir_name or not sprite.is_playing():
		sprite.play(dir_name)
