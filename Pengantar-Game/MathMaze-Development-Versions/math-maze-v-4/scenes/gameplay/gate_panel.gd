extends CanvasLayer
## Papan teka-teki: menyusun batu angka ke dalam kotak.

signal solved(equation: String)
signal wrong
signal closed

const Puzzle = preload("res://scripts/puzzle.gd")
const HINT_PRICE := 5
const BOARD := "Center/Board/Content/"

@onready var gate_title: Label = get_node(BOARD + "GateTitle")
@onready var equation_label: Label = get_node(BOARD + "Equation")
@onready var stone_buttons := get_node(BOARD + "Stones").get_children()
@onready var feedback: Label = get_node(BOARD + "Feedback")
@onready var open_button: Button = get_node(BOARD + "Actions/OpenButton")
@onready var hint_button: Button = get_node(BOARD + "Actions/HintButton")

var puzzle: Dictionary       # pattern, solution, target, hinted
var bag: Array = []
var chosen: Array = []       # indeks batu di tas yang sudah dipasang


func open(number: int, data: Dictionary, stones: Array) -> void:
	puzzle = data
	bag = stones.duplicate()
	chosen.clear()
	gate_title.text = "GERBANG %d" % number
	feedback.text = ""
	if bag.size() < puzzle["solution"].size():
		feedback.text = "Batumu belum cukup. Cari lagi di labirin."
	if puzzle["hinted"]:
		_show_hint()
	_refresh()
	show()


func close() -> void:
	if visible:
		hide()
		closed.emit()


func _chosen_numbers() -> Array:
	return chosen.map(func(i): return bag[i])


func _refresh() -> void:
	equation_label.text = "%s = %d" % [Puzzle.to_text(puzzle["pattern"], _chosen_numbers()), puzzle["target"]]
	for i in stone_buttons.size():
		var b: Button = stone_buttons[i]
		b.visible = i < bag.size()
		if b.visible:
			b.text = str(bag[i])
			b.disabled = chosen.has(i)
	open_button.disabled = chosen.size() != puzzle["solution"].size()
	hint_button.disabled = puzzle["hinted"] or Data.coins < HINT_PRICE


func _on_stone_pressed(index: int) -> void:
	if chosen.size() < puzzle["solution"].size() and not chosen.has(index):
		chosen.append(index)
		feedback.text = ""
		_refresh()


func _on_remove_button_pressed() -> void:
	if not chosen.is_empty():
		chosen.pop_back()
		_refresh()


func _on_hint_button_pressed() -> void:
	puzzle["hinted"] = true
	Data.add_coins(-HINT_PRICE)
	_show_hint()
	_refresh()


func _show_hint() -> void:
	feedback.text = "Petunjuk: kotak pertama bisa diisi angka %d." % puzzle["solution"][0]


func _on_open_button_pressed() -> void:
	var numbers := _chosen_numbers()
	var result: float = Puzzle.evaluate(puzzle["pattern"], numbers)
	if is_equal_approx(result, puzzle["target"]):
		solved.emit("%s = %d" % [Puzzle.to_text(puzzle["pattern"], numbers), puzzle["target"]])
		close()
		return
	feedback.text = "Belum tepat: %s = %s, bukan %d.\n%s" % [
		Puzzle.to_text(puzzle["pattern"], numbers), Puzzle.format_number(result),
		puzzle["target"], Puzzle.tip(puzzle["pattern"])]
	chosen.clear()
	_refresh()
	wrong.emit()


func _on_back_button_pressed() -> void:
	close()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
