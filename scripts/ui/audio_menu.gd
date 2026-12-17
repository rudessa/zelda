extends CanvasLayer

@onready var _panel: Control = %Overlay
@onready var _volume: HSlider = %Volume
@onready var _mute: CheckButton = %Mute
@onready var _volume_label: Label = %VolumeLabel


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if _panel.visible:
			_close()
		else:
			_open()
		get_viewport().set_input_as_handled()


func _open() -> void:
	_volume.set_value_no_signal(AudioSettings.music_volume)
	_mute.set_pressed_no_signal(AudioSettings.music_muted)
	_show_volume(AudioSettings.music_volume)
	_panel.show()
	get_tree().paused = true
	_volume.grab_focus()


func _close() -> void:
	AudioSettings.save_settings()
	_panel.hide()
	get_tree().paused = false


func _on_volume_changed(value: float) -> void:
	AudioSettings.set_music_volume(value)
	_show_volume(value)


func _on_mute_toggled(enabled: bool) -> void:
	AudioSettings.set_music_muted(enabled)


func _show_volume(value: float) -> void:
	_volume_label.text = "%d%%" % roundi(value)
