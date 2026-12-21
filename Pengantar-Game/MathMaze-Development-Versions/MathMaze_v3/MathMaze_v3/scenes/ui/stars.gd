extends HBoxContainer
## Tiga bintang penilaian.


func set_count(count: int) -> void:
	for i in get_child_count():
		get_child(i).modulate = Color("#ffd23f") if i < count else Color("#6b5d4d")
