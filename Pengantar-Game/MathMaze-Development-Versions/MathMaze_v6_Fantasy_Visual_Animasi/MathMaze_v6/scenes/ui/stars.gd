extends HBoxContainer
## Tiga bintang penilaian.

const GOLD := Color("#ffd23f")
const GREY := Color("#6b5d4d")


func set_count(count: int) -> void:
	for i in get_child_count():
		get_child(i).modulate = GOLD if i < count else GREY


# Bintang muncul satu per satu dengan efek membal dan bunyi.
func animate(count: int) -> void:
	for i in get_child_count():
		var star: Control = get_child(i)
		star.pivot_offset = Vector2(20, 20)
		star.scale = Vector2.ZERO
		star.modulate = GOLD if i < count else GREY
		var t := star.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_interval(0.35 + i * 0.35)
		if i < count:
			t.tween_callback(Sfx.play.bind("star", 1.0 + i * 0.12))
		t.tween_property(star, "scale", Vector2.ONE, 0.35)
