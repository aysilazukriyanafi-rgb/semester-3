extends CanvasLayer
## Papan teka-teki: menyusun batu angka ke dalam kotak.

signal solved(equation: String)
signal wrong

const UI = preload("res://scripts/ui.gd")
const Puzzle = preload("res://scripts/puzzle.gd")
const HINT_PRICE := 5

var puzzle: Dictionary       # pattern, solution, target, hinted
var bag: Array = []
var chosen: Array = []       # indeks batu di tas yang sudah dipasang

var equation_label: Label
var stones_row: HBoxContainer
var feedback: Label
var open_button: Button
var hint_button: Button


func setup(number: int, data: Dictionary, stones: Array) -> void:
	puzzle = data
	bag = stones.duplicate()
	layer = 5
	process_mode = Node.PROCESS_MODE_ALWAYS

	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.6)
	shade.size = Vector2(1280, 720)
	add_child(shade)

	var v := UI.centered(self, 760)
	v.add_child(UI.label("GERBANG %d" % number, 32, UI.GOLD))
	v.add_child(UI.label("Susun batu angka agar perhitungannya benar", 18))
	equation_label = UI.label("", 44)
	v.add_child(equation_label)
	v.add_child(UI.label("Batu di tasmu (klik untuk memasang):", 18))
	stones_row = UI.hbox(10)
	stones_row.custom_minimum_size.y = 62
	v.add_child(stones_row)
	feedback = UI.label("", 20, Color("#ff9d7a"))
	feedback.custom_minimum_size.y = 82
	v.add_child(feedback)
	var row := UI.hbox(10)
	v.add_child(row)
	open_button = UI.button("Buka Gerbang", _check, 200, 20)
	row.add_child(open_button)
	row.add_child(UI.button("Hapus", _remove_last, 130, 20))
	hint_button = UI.button("Petunjuk (%d koin)" % HINT_PRICE, _hint, 210, 20)
	row.add_child(hint_button)
	row.add_child(UI.button("Kembali", queue_free, 130, 20))

	if bag.size() < puzzle["solution"].size():
		feedback.text = "Batumu belum cukup. Cari lagi di labirin."
	if puzzle["hinted"]:
		_show_hint()
	_refresh()


func _refresh() -> void:
	var numbers: Array = []
	for i in chosen:
		numbers.append(bag[i])
	equation_label.text = "%s = %d" % [Puzzle.to_text(puzzle["pattern"], numbers), puzzle["target"]]
	for child in stones_row.get_children():
		stones_row.remove_child(child)
		child.queue_free()
	for i in bag.size():
		var b := UI.button(str(bag[i]), _place.bind(i), 64, 26)
		b.custom_minimum_size.y = 60
		b.disabled = chosen.has(i)
		stones_row.add_child(b)
	open_button.disabled = chosen.size() != puzzle["solution"].size()
	hint_button.disabled = puzzle["hinted"] or Data.coins < HINT_PRICE


func _place(index: int) -> void:
	if chosen.size() < puzzle["solution"].size() and not chosen.has(index):
		chosen.append(index)
		feedback.text = ""
		_refresh()


func _remove_last() -> void:
	if not chosen.is_empty():
		chosen.pop_back()
		_refresh()


func _hint() -> void:
	puzzle["hinted"] = true
	Data.add_coins(-HINT_PRICE)
	_show_hint()
	_refresh()


func _show_hint() -> void:
	feedback.text = "Petunjuk: kotak pertama bisa diisi angka %d." % puzzle["solution"][0]


func _check() -> void:
	var numbers: Array = []
	for i in chosen:
		numbers.append(bag[i])
	var result: float = Puzzle.evaluate(puzzle["pattern"], numbers)
	if is_equal_approx(result, puzzle["target"]):
		solved.emit("%s = %d" % [Puzzle.to_text(puzzle["pattern"], numbers), puzzle["target"]])
		queue_free()
		return
	feedback.text = "Belum tepat: %s = %s, bukan %d.\n%s" % [
		Puzzle.to_text(puzzle["pattern"], numbers), Puzzle.format_number(result),
		puzzle["target"], Puzzle.tip(puzzle["pattern"])]
	chosen.clear()
	_refresh()
	wrong.emit()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		queue_free()
