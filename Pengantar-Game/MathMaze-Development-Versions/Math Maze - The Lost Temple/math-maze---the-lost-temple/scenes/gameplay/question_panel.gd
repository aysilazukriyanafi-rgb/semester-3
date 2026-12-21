
extends Control

@onready var answer_a: Button = $AnswerA
@onready var answer_b: Button = $AnswerB
@onready var answer_c: Button = $AnswerC
@onready var answer_d: Button = $AnswerD
@onready var feedback_label: Label = $FeedbackLabel

@export_enum("A", "B", "C", "D") var correct_answer: String = "B"
@export var gate_blocker_path: NodePath

var health_container: Node = null
var game_notification: Node = null


func _ready() -> void:
	answer_a.pressed.connect(_on_answer_a_pressed)
	answer_b.pressed.connect(_on_answer_b_pressed)
	answer_c.pressed.connect(_on_answer_c_pressed)
	answer_d.pressed.connect(_on_answer_d_pressed)

	health_container = get_tree().current_scene.find_child(
		"HealthContainer", true, false
	)

	game_notification = get_tree().current_scene.find_child(
		"GameNotification", true, false
	)

	if health_container == null:
		push_error("HealthContainer tidak ditemukan!")

	if game_notification == null:
		push_error("GameNotification tidak ditemukan!")

	feedback_label.text = ""


func _on_answer_a_pressed() -> void:
	check_answer("A")


func _on_answer_b_pressed() -> void:
	check_answer("B")


func _on_answer_c_pressed() -> void:
	check_answer("C")


func _on_answer_d_pressed() -> void:
	check_answer("D")


func check_answer(answer: String) -> void:
	if is_game_over():
		hide()
		return

	if answer == correct_answer:
		feedback_label.text = ""

		open_gate()

		if game_notification != null:
			game_notification.show_notification(
				"✦ GERBANG TERBUKA ✦",
                "Jawabanmu benar! Lanjutkan perjalanan."
			)

		print("Jawaban benar!")
		hide()

	else:
		feedback_label.text = ""
		print("Jawaban salah!")

		if health_container != null:
			health_container.kurangi_nyawa()

		if is_game_over():
			hide()

			if game_notification != null:
				game_notification.show_notification(
					"GAME OVER",
                    "Nyawamu habis! Permainan berakhir."
				)


func open_gate() -> void:
	var gate_blocker = get_node_or_null(gate_blocker_path)

	if gate_blocker != null:
		gate_blocker.queue_free()
		print("Gerbang berhasil dibuka!")
	else:
		push_error("GateBlocker tidak ditemukan!")


func is_game_over() -> bool:
	if health_container != null:
		return health_container.is_game_over()

	return false
