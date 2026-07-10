extends Control
## Plays the baked voice lines in order.

const LINES: Array[String] = [
	"guard_halt",
	"guard_pass",
	"shop_welcome",
	"robot_error",
	"sung_goodnight",
]

var _next := 0

@onready var _player: AudioStreamPlayer = $AudioStreamPlayer
@onready var _label: Label = $CenterContainer/VBoxContainer/LineLabel


func _on_talk_button_pressed() -> void:
	var id := LINES[_next]
	_next = (_next + 1) % LINES.size()
	_player.stream = load("res://voice/%s.wav" % id)
	_player.play()
	_label.text = id
