
extends Control

@export_range(1, 3) var gate_number: int = 1
@export var gate_blocker_path: NodePath
@export var time_per_question: float = 45.0

@onready var gate_title: Label = $ModernBoard/BoardMargin/BoardContent/GateTitle
@onready var question_counter: Label = $ModernBoard/BoardMargin/BoardContent/CountdownRow/QuestionCounter
@onready var countdown_label: Label = $ModernBoard/BoardMargin/BoardContent/CountdownRow/CountdownLabel
@onready var time_progress: ProgressBar = $ModernBoard/BoardMargin/BoardContent/TimeProgress
@onready var question_title: Label = $ModernBoard/BoardMargin/BoardContent/QuestionTitle
@onready var question_text: Label = $ModernBoard/BoardMargin/BoardContent/QuestionText

@onready var answer_a: Button = $ModernBoard/BoardMargin/BoardContent/AnswerGrid/AnswerA
@onready var answer_b: Button = $ModernBoard/BoardMargin/BoardContent/AnswerGrid/AnswerB
@onready var answer_c: Button = $ModernBoard/BoardMargin/BoardContent/AnswerGrid/AnswerC
@onready var answer_d: Button = $ModernBoard/BoardMargin/BoardContent/AnswerGrid/AnswerD

var health_container: Node = null
var game_notification: Node = null
var game_progress: Node = null

var questions: Array = []
var current_question: int = 0
var time_left: float = 0.0

var challenge_started: bool = false
var challenge_finished: bool = false
var gate_opened: bool = false
var answering: bool = false


func _ready() -> void:
	health_container = get_tree().current_scene.find_child(
		"HealthContainer", true, false
	)

	game_notification = get_tree().current_scene.find_child(
		"GameNotification", true, false
	)

	game_progress = get_tree().current_scene.find_child(
		"GameProgress", true, false
	)

	answer_a.pressed.connect(_on_answer_pressed.bind("A"))
	answer_b.pressed.connect(_on_answer_pressed.bind("B"))
	answer_c.pressed.connect(_on_answer_pressed.bind("C"))
	answer_d.pressed.connect(_on_answer_pressed.bind("D"))

	visibility_changed.connect(_on_visibility_changed)

	if health_container == null:
		push_error("HealthContainer tidak ditemukan!")

	if game_notification == null:
		push_error("GameNotification tidak ditemukan!")

	if game_progress == null:
		push_error("GameProgress tidak ditemukan!")

	prepare_questions()
	hide()


func prepare_questions() -> void:
	questions.clear()

	if gate_number == 1:
		questions = [
			{
				"question": "245 + 178 - 96 = ?",
				"answers": ["327", "317", "337", "347"],
				"correct": "A"
			},
			{
				"question": "320 ÷ 8 + 45 = ?",
				"answers": ["75", "80", "85", "90"],
				"correct": "C"
			},
			{
				"question": "125 × 4 - 275 = ?",
				"answers": ["225", "200", "250", "175"],
				"correct": "A"
			}
		]

	elif gate_number == 2:
		questions = [
			{
				"question": "36 × 24 ÷ 6 = ?",
				"answers": ["124", "134", "144", "154"],
				"correct": "C"
			},
			{
				"question": "(480 ÷ 12) × 15 - 125 = ?",
				"answers": ["475", "425", "450", "500"],
				"correct": "A"
			},
			{
				"question": "225 × 8 ÷ 9 + 175 = ?",
				"answers": ["375", "400", "350", "425"],
				"correct": "A"
			}
		]

	elif gate_number == 3:
		questions = [
			{
				"question": "960 ÷ 12 + 27 × 16 = ?",
				"answers": ["502", "512", "522", "532"],
				"correct": "B"
			},
			{
				"question": "(1.250 - 350) ÷ 15 + 48 × 9 = ?",
				"answers": ["482", "488", "490", "492"],
				"correct": "D"
			},
			{
				"question": "1.440 ÷ 18 + 35 × 12 - 250 = ?",
				"answers": ["250", "260", "270", "280"],
				"correct": "A"
			}
		]

	questions.shuffle()


func _on_visibility_changed() -> void:
	if visible and not challenge_started and not challenge_finished:
		start_challenge()


func start_challenge() -> void:
	challenge_started = true
	challenge_finished = false
	gate_opened = false
	answering = false
	current_question = 0

	prepare_questions()
	show_question()


func show_question() -> void:
	if current_question >= questions.size():
		finish_challenge()
		return

	var data: Dictionary = questions[current_question]

	gate_title.text = "✦ GERBANG %d ✦" % gate_number
	question_title.text = "Operasi Hitung Campuran"
	question_counter.text = "Soal %d / 3" % (current_question + 1)
	question_text.text = data["question"]

	answer_a.text = "A. " + data["answers"][0]
	answer_b.text = "B. " + data["answers"][1]
	answer_c.text = "C. " + data["answers"][2]
	answer_d.text = "D. " + data["answers"][3]

	time_left = time_per_question
	time_progress.max_value = time_per_question
	time_progress.value = time_left

	update_countdown()

	answer_a.disabled = false
	answer_b.disabled = false
	answer_c.disabled = false
	answer_d.disabled = false

	answering = false


func _process(delta: float) -> void:
	if not visible or not challenge_started or challenge_finished:
		return

	if get_tree().paused:
		return

	time_left -= delta

	if time_left <= 0:
		time_left = 0
		update_countdown()
		answer_wrong()
		return

	time_progress.value = time_left
	update_countdown()


func update_countdown() -> void:
	var seconds: int = int(ceil(time_left))

	countdown_label.text = "⏱ %02d:%02d" % [
		seconds / 60,
		seconds % 60
	]


func _on_answer_pressed(answer: String) -> void:
	if not challenge_started or challenge_finished or answering:
		return

	answering = true
	disable_answers()

	var data: Dictionary = questions[current_question]

	if answer == data["correct"]:
		next_question()
	else:
		answer_wrong()


func disable_answers() -> void:
	answer_a.disabled = true
	answer_b.disabled = true
	answer_c.disabled = true
	answer_d.disabled = true


func answer_wrong() -> void:
	if not challenge_started or challenge_finished:
		return

	answering = true
	disable_answers()

	if health_container != null:
		health_container.kurangi_nyawa()

	if health_container != null and health_container.is_game_over():
		game_over()
		return

	next_question()


func next_question() -> void:
	current_question += 1

	if current_question >= questions.size():
		finish_challenge()
	else:
		show_question()


func finish_challenge() -> void:
	if challenge_finished:
		return

	challenge_finished = true
	challenge_started = false
	gate_opened = true
	answering = false

	open_gate()

	# Catat progres gerbang.
	if game_progress != null:
		game_progress.register_gate_completed(gate_number)

	var progress_text := "Gerbang %d berhasil diselesaikan!" % gate_number

	if game_progress != null:
		progress_text = "Progres gerbang: %d/3" % game_progress.completed_gates.size()

	if game_notification != null:
		if game_progress != null and game_progress.completed_gates.size() == 3:
			game_notification.show_notification(
				"✦ SEMUA GERBANG SELESAI ✦",
				"Gerbang terakhir telah terbuka! Temukan pintu keluar."
			)
		else:
			game_notification.show_notification(
				"✦ GERBANG %d SELESAI ✦" % gate_number,
				progress_text
			)

	hide()



func game_over() -> void:
	challenge_finished = true
	challenge_started = false
	answering = false

	disable_answers()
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
		print("Gerbang %d berhasil dibuka!" % gate_number)
	else:
		push_error("GateBlocker tidak ditemukan pada Gerbang %d!" % gate_number)
