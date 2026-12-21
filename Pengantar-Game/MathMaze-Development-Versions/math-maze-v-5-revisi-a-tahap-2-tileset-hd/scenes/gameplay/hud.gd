extends CanvasLayer
## Tampilan atas: nyawa, koin, waktu, teka-teki, isi tas, timer gerbang, power-up, dan pesan.

signal pause_pressed

const Fx = preload("res://scripts/fx.gd")
const HEART_FULL := preload("res://assets/ui/heart_full1.png")
const HEART_EMPTY := preload("res://assets/ui/heart_empty1.png")

@onready var hearts := $TopBar/Row/Hearts.get_children()
@onready var coin_label: Label = $TopBar/Row/Info/CoinLabel
@onready var time_label: Label = $TopBar/Row/Info/TimeLabel
@onready var puzzle_label: Label = $TopBar/Row/PuzzleBox/PuzzleLabel
@onready var bag_label: Label = $TopBar/Row/PuzzleBox/BagLabel
@onready var prompt_label: Label = $PromptLabel
@onready var message_label: Label = $MessageLabel
@onready var timer_bar: ProgressBar = $GateTimer/Bar
@onready var timer_text: Label = $GateTimer/Bar/Text
@onready var combo_label: Label = $ComboLabel
@onready var power_icons := {"speed": $PowerBar/Speed, "freeze": $PowerBar/Freeze, "shield": $PowerBar/Shield}
@onready var banner: Label = $Banner
@onready var damage_flash: ColorRect = $DamageFlash
@onready var danger: TextureRect = $DangerVignette
@onready var mode_label: Label = $ModeLabel

var message_time := 0.0
var shown_hearts := 3
var combo_tween: Tween


func set_hearts(count: int) -> void:
	for i in hearts.size():
		hearts[i].texture = HEART_FULL if i < count else HEART_EMPTY
	if count < shown_hearts and count >= 0:
		Fx.pop(hearts[count], 1.6, 0.35)   # hati yang baru hilang membal
	shown_hearts = count


func say(text: String, seconds := 3.0) -> void:
	message_label.text = text
	message_time = seconds


func set_gate_time(left: float, total: float) -> void:
	timer_bar.max_value = total
	timer_bar.value = maxf(left, 0.0)
	timer_text.text = "Waktu gerbang  %d" % ceili(maxf(left, 0.0))
	timer_bar.modulate = Color(1.0, 0.45, 0.4) if left < 20.0 else Color.WHITE


func set_powers(effects: Dictionary) -> void:
	for key in power_icons:
		var entry: Control = power_icons[key]
		entry.visible = effects.has(key)
		if entry.visible:
			entry.get_node("Time").text = "%d" % ceili(effects[key])


func set_danger(amount: float) -> void:
	danger.modulate.a = amount


func flash_damage() -> void:
	damage_flash.color.a = 0.45
	create_tween().tween_property(damage_flash, "color:a", 0.0, 0.45)


func show_combo(mult: int) -> void:
	combo_label.text = "COMBO  x%d" % mult
	combo_label.show()
	Fx.pop(combo_label, 1.4, 0.3)
	if combo_tween:
		combo_tween.kill()
	combo_tween = create_tween()
	combo_tween.tween_interval(1.6)
	combo_tween.tween_callback(combo_label.hide)


# Judul level meluncur masuk dari kiri, berhenti sebentar, lalu keluar ke kanan.
func show_banner(title: String, subtitle: String) -> void:
	banner.text = title + "\n" + subtitle
	banner.position.x = -1300.0
	banner.show()
	Sfx.play("whoosh")
	var t := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(banner, "position:x", 0.0, 0.5)
	t.tween_interval(1.5)
	t.tween_property(banner, "position:x", 1300.0, 0.4).set_ease(Tween.EASE_IN)
	t.tween_callback(banner.hide)


func _process(delta: float) -> void:
	if message_time > 0.0 and not get_tree().paused:
		message_time -= delta
		if message_time <= 0.0:
			message_label.text = ""


func _on_pause_button_pressed() -> void:
	pause_pressed.emit()
