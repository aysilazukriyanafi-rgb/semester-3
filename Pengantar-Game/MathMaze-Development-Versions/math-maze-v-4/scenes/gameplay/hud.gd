extends CanvasLayer
## Tampilan atas: nyawa, koin, waktu, teka-teki, isi tas, dan pesan.

signal pause_pressed

const HEART_FULL := preload("res://assets/ui/heart_full1.png")
const HEART_EMPTY := preload("res://assets/ui/heart_empty1.png")

@onready var hearts := $TopBar/Row/Hearts.get_children()
@onready var coin_label: Label = $TopBar/Row/Info/CoinLabel
@onready var time_label: Label = $TopBar/Row/Info/TimeLabel
@onready var puzzle_label: Label = $TopBar/Row/PuzzleBox/PuzzleLabel
@onready var bag_label: Label = $TopBar/Row/PuzzleBox/BagLabel
@onready var prompt_label: Label = $PromptLabel
@onready var message_label: Label = $MessageLabel

var message_time := 0.0


func set_hearts(count: int) -> void:
	for i in hearts.size():
		hearts[i].texture = HEART_FULL if i < count else HEART_EMPTY


func say(text: String, seconds := 3.0) -> void:
	message_label.text = text
	message_time = seconds


func _process(delta: float) -> void:
	if message_time > 0.0 and not get_tree().paused:
		message_time -= delta
		if message_time <= 0.0:
			message_label.text = ""


func _on_pause_button_pressed() -> void:
	pause_pressed.emit()
