
extends Area2D

var player_near: bool = false
var question_panel: Control

func _ready() -> void:
	question_panel = get_tree().current_scene.find_child(
		"QuestionPanel", true, false
	)

	if question_panel == null:
		push_error("QuestionPanel tidak ditemukan!")
	else:
		question_panel.hide()

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _process(_delta: float) -> void:
	if player_near and Input.is_action_just_pressed("interact"):
		if question_panel != null:
			question_panel.show()

func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		player_near = true

func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		player_near = false
