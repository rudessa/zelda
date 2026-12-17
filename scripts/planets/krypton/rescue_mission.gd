class_name RescueMission
extends Node

signal changed
signal notice(text: String)

const RESCUE_RECORD := &"krypton_rescued"

@export var player: Explorer
@export var white_fox: FoxCompanion
@export var monster_goal := 14
@export var defeat_text: String

@onready var _hurt_cooldown: Timer = $HurtCooldown
@onready var _restart: Timer = $Restart
@onready var _hurt_sound: AudioStreamPlayer = $HurtSound

var _defeated := 0
var _rescued := false


func _ready() -> void:
	_rescued = get_tree().has_meta(RESCUE_RECORD)
	if _rescued:
		_defeated = monster_goal


func _on_monster_defeated() -> void:
	_defeated += 1
	changed.emit()


func is_rescued() -> bool:
	return _rescued


func defeated_count() -> int:
	return _defeated


func can_open_cage() -> bool:
	return _defeated >= monster_goal


func release_fox(world_position: Vector2) -> bool:
	if _rescued or not can_open_cage() or not is_instance_valid(white_fox):
		return false
	white_fox.join_at(world_position)
	_rescued = true
	get_tree().set_meta(RESCUE_RECORD, true)
	changed.emit()
	return true


func damage_player(amount: int) -> void:
	if not player.can_act() or not _hurt_cooldown.is_stopped():
		return
	_hurt_cooldown.start()
	_hurt_sound.play()
	player.take_damage(amount)
	if not player.is_alive():
		notice.emit(defeat_text)
		_restart.start()


func _on_restart_timeout() -> void:
	get_tree().reload_current_scene()
