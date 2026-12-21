extends Node
## Suara dan gerak tombol (autoload "Sfx").
## Semua tombol di game otomatis berbunyi dan sedikit membesar saat disentuh.

const SFX_DIR := "res://assets/audio/sfx/"
const NAMES := ["click", "hover", "coin", "stone", "correct", "wrong", "gate_open", "hurt", "caught",
	"powerup", "freeze", "tick", "trap_up", "win", "lose", "combo", "whoosh", "timeup", "star"]
const MUSIC_DB := -11.0

var streams := {}
var pool: Array[AudioStreamPlayer] = []
var music_player: AudioStreamPlayer
var tracks := {}
var current_music := ""
var muted := false
var music_tween: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for n in NAMES:
		streams[n] = load(SFX_DIR + n + ".wav")
	for i in 10:
		var p := AudioStreamPlayer.new()
		add_child(p)
		pool.append(p)
	music_player = AudioStreamPlayer.new()
	music_player.volume_db = MUSIC_DB
	add_child(music_player)
	for n in ["calm", "tense"]:
		var s: AudioStreamWAV = load("res://assets/audio/music_%s.wav" % n)
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_begin = 0
		# Godot mengompres WAV saat impor, jadi panjang dihitung dari durasinya
		s.loop_end = int(s.get_length() * s.mix_rate)
		tracks[n] = s
	muted = Data.muted
	_apply_mute()
	get_tree().node_added.connect(_on_node_added)


func play(sound: String, pitch := 1.0, db := 0.0) -> void:
	if muted or not streams.has(sound):
		return
	var chosen: AudioStreamPlayer = pool[0]
	for p in pool:
		if not p.playing:
			chosen = p
			break
	chosen.stream = streams[sound]
	chosen.pitch_scale = pitch
	chosen.volume_db = db
	chosen.play()


# Ganti musik latar dengan perpindahan halus. "" artinya berhenti.
func music(track: String) -> void:
	if track == current_music:
		return
	current_music = track
	if music_tween:
		music_tween.kill()
	music_tween = create_tween()
	if music_player.playing:
		music_tween.tween_property(music_player, "volume_db", -40.0, 0.35)
	music_tween.tween_callback(_swap_music.bind(track))
	if track != "":
		music_tween.tween_property(music_player, "volume_db", MUSIC_DB, 0.5)


func _swap_music(track: String) -> void:
	if track == "":
		music_player.stop()
		return
	music_player.stream = tracks[track]
	music_player.volume_db = -40.0
	music_player.play()


func toggle_mute() -> void:
	muted = not muted
	Data.muted = muted
	Data.save_game()
	_apply_mute()


func _apply_mute() -> void:
	AudioServer.set_bus_mute(0, muted)


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M:
		toggle_mute()


# ---------- Tombol ----------

func _on_node_added(node: Node) -> void:
	if node is Button:
		node.mouse_entered.connect(_button_hover.bind(node))
		node.mouse_exited.connect(_button_leave.bind(node))
		node.pressed.connect(play.bind("click"))


func _button_hover(button: Button) -> void:
	if button.disabled:
		return
	play("hover")
	_scale_button(button, 1.06)


func _button_leave(button: Button) -> void:
	_scale_button(button, 1.0)


func _scale_button(button: Button, target: float) -> void:
	if button.theme_type_variation == &"Hotspot":
		return
	if button.has_meta("scale_tween"):
		var old: Tween = button.get_meta("scale_tween")
		if old and old.is_valid():
			old.kill()
	button.pivot_offset = button.size / 2.0
	var t := button.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(button, "scale", Vector2(target, target), 0.12)
	button.set_meta("scale_tween", t)
