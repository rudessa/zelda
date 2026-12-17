extends Node

const SETTINGS_PATH := "user://audio_settings.cfg"
const MUSIC_BUS := &"Music"

var music_volume := 75.0
var music_muted := false


func _ready() -> void:
	var settings := ConfigFile.new()
	if settings.load(SETTINGS_PATH) == OK:
		music_volume = clampf(float(settings.get_value("music", "volume", music_volume)), 0.0, 100.0)
		music_muted = bool(settings.get_value("music", "muted", music_muted))
	_apply_music_settings()


func set_music_volume(value: float) -> void:
	music_volume = clampf(value, 0.0, 100.0)
	_apply_music_settings()


func set_music_muted(value: bool) -> void:
	music_muted = value
	_apply_music_settings()


func save_settings() -> void:
	var settings := ConfigFile.new()
	settings.set_value("music", "volume", music_volume)
	settings.set_value("music", "muted", music_muted)
	if settings.save(SETTINGS_PATH) != OK:
		push_warning("Не удалось сохранить настройки музыки.")


func _apply_music_settings() -> void:
	var bus := AudioServer.get_bus_index(MUSIC_BUS)
	AudioServer.set_bus_volume_db(bus, linear_to_db(music_volume / 100.0) if music_volume > 0.0 else -80.0)
	AudioServer.set_bus_mute(bus, music_muted or music_volume == 0.0)
