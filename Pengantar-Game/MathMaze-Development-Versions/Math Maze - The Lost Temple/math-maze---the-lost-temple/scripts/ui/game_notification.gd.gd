
extends PanelContainer

@onready var notification_title: Label = $VBoxContainer/NotificationTitle
@onready var notification_message: Label = $VBoxContainer/NotificationMessage

var notification_timer: Timer

func _ready() -> void:
	hide()

	notification_timer = Timer.new()
	notification_timer.one_shot = true
	notification_timer.wait_time = 3.0
	add_child(notification_timer)
	notification_timer.timeout.connect(_on_notification_timeout)


func show_notification(title: String, message: String) -> void:
	notification_title.text = title
	notification_message.text = message

	show()
	notification_timer.start()


func _on_notification_timeout() -> void:
	hide()
