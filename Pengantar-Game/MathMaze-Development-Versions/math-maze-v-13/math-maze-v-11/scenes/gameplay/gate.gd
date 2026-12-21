extends Node2D
## Satu gerbang teka-teki berupa portal cahaya di depan lengkungan pada map.

@export_range(1, 3) var gate_number := 1

var active := false          # true = gerbang yang sedang dituju
var solved := false
var t := 0.0

@onready var interaction_area: Area2D = $InteractionArea
@onready var portal: Sprite2D = $Portal
@onready var torch: PointLight2D = $Torch
@onready var base_scale: Vector2 = portal.scale


func _process(delta: float) -> void:
	if solved:
		return
	t += delta
	if active:
		var glow := 1.08 + sin(t * 4.0) * 0.12
		portal.modulate = Color(glow, glow, glow, 1.0)
		portal.scale = base_scale * (1.0 + sin(t * 4.0) * 0.025)
	else:
		portal.modulate = Color(0.6, 0.6, 0.65, 0.75)
		portal.scale = base_scale


func player_near(player: Node2D) -> bool:
	return interaction_area.overlaps_body(player)


# Portal menyala terang, naik ke atas, lalu memudar.
func open() -> void:
	active = false
	solved = true
	var tween := create_tween().set_parallel()
	tween.tween_property(portal, "modulate", Color(2.2, 2.2, 2.2, 1.0), 0.2)
	tween.tween_property(portal, "scale", base_scale * Vector2(1.15, 1.3), 0.3)
	tween.chain().tween_property(portal, "position:y", portal.position.y - 70.0, 0.5).set_ease(Tween.EASE_IN)
	tween.tween_property(portal, "modulate:a", 0.0, 0.5)
	tween.chain().tween_callback(portal.hide)
