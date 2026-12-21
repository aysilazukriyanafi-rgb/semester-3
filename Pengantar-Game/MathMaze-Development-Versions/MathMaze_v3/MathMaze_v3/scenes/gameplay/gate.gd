extends Node2D
## Satu gerbang teka-teki.

@export_range(1, 3) var gate_number := 1

@onready var interaction_area: Area2D = $InteractionArea
@onready var torch: PointLight2D = $Torch


func _ready() -> void:
	$Number.text = str(gate_number)


func player_near(player: Node2D) -> bool:
	return interaction_area.overlaps_body(player)


func open() -> void:
	$GateBlocker.queue_free()
	$Door.hide()
	$Number.hide()
