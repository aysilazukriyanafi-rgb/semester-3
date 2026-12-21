extends Node2D
## Satu gerbang teka-teki.

@export_range(1, 3) var gate_number := 1

var active := false          # true = gerbang yang sedang dituju (diberi lingkaran emas)
var t := 0.0

@onready var interaction_area: Area2D = $InteractionArea
@onready var torch: PointLight2D = $Torch


func _ready() -> void:
	$Number.text = str(gate_number)


func _process(delta: float) -> void:
	t += delta
	if active:
		queue_redraw()


func _draw() -> void:
	if not active:
		return
	var r := 46.0 + sin(t * 4.0) * 3.0
	draw_arc(Vector2(0, 2), r, 0.0, TAU, 40, Color(1.0, 0.85, 0.35, 0.8), 3.0)
	draw_arc(Vector2(0, 2), r + 6.0, 0.0, TAU, 40, Color(1.0, 0.85, 0.35, 0.3), 2.0)


func player_near(player: Node2D) -> bool:
	return interaction_area.overlaps_body(player)


# Pintu terangkat ke atas, lalu hilang.
func open() -> void:
	active = false
	queue_redraw()
	$GateBlocker.queue_free()
	$Number.hide()
	var door: ColorRect = $Door
	var tween := create_tween()
	tween.tween_property(door, "size:y", 0.0, 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tween.tween_callback(door.hide)
