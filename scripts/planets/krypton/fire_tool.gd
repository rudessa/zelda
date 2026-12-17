class_name FireTool
extends Node

@export var player: Explorer
@export var projectiles: Node2D
@export var fireball_scene: PackedScene

@onready var _interval: Timer = $Interval
@onready var _throw_sound: AudioStreamPlayer = $ThrowSound
@onready var _impact_sound: AudioStreamPlayer = $ImpactSound

var _equipped := false


func equip() -> void:
	_equipped = true


func is_equipped() -> bool:
	return _equipped


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("use_combat_tool") or not player.can_act():
		return
	if not _equipped or not _interval.is_stopped():
		return
	var orb := fireball_scene.instantiate() as FireOrb
	projectiles.add_child(orb)
	orb.struck.connect(_impact_sound.play)
	orb.launch(player.global_position, player.facing_vector())
	_interval.start()
	_throw_sound.play()
