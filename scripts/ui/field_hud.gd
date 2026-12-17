extends CanvasLayer

@export_multiline var planet_title: String

@onready var _hint: Label = %Hint
@onready var _message: Label = %Message
@onready var _timer: Timer = $MessageTimer


func _ready() -> void:
	%Intro.text = planet_title


func show_prompt(text: String) -> void:
	_hint.text = text
	_hint.visible = not text.is_empty()


func show_message(text: String) -> void:
	_message.text = text
	_message.show()
	_timer.start()


func dismiss_message() -> void:
	_timer.stop()
	_message.hide()
