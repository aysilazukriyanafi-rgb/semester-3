
extends Area2D

@export var question_panel_path: NodePath

var player_near: bool = false
var question_panel: Control = null
var solved: bool = false

@onready var interaction_prompt: Control = $"../InteractionPrompt"


func _ready() -> void:
	question_panel = get_node_or_null(question_panel_path) as Control

	interaction_prompt.hide()

	if question_panel == null:
		push_error("QuestionPanel tidak ditemukan!")

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _process(_delta: float) -> void:
	if question_panel != null:
		if question_panel.get("gate_opened") == true:
			solved = true
			interaction_prompt.hide()
			return

	if solved:
		return

	if player_near and Input.is_action_just_pressed("interact"):
		if question_panel != null and not question_panel.visible:
			question_panel.show()
			interaction_prompt.hide()


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and not solved:
		player_near = true

		if question_panel != null and not question_panel.visible:
			interaction_prompt.show()


func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		player_near = false
		interaction_prompt.hide()
