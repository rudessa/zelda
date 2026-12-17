class_name RoseGhost
extends Node2D

enum Strike { NONE, ROSE, PLAYER }

@export var speed := 23.0
@export var charge_speed := 32.0
@export var charge_distance := 48.0
@export var strike_interval := 1.15
@export_range(1, 20) var strike_damage := 1
@export var rose_reach := 13.0
@export var player_reach := 11.0

@onready var _spawn := position
@onready var _fade: AnimationPlayer = $Fade
@onready var _health: HitPoints = $Health

var flying := false
var _strike_left := 0.0


func launch() -> void:
	reset()
	_health.restore()
	flying = true
	show()


func fly_toward(rose: Vector2, player: Vector2, delta: float) -> Strike:
	if not flying:
		return Strike.NONE
	_strike_left = maxf(0.0, _strike_left - delta)
	var distance := global_position.distance_to(rose)
	if distance > rose_reach:
		var step_speed := charge_speed if distance <= charge_distance else speed
		global_position = global_position.move_toward(rose, minf(step_speed * delta, distance - rose_reach))
	if _strike_left > 0.0:
		return Strike.NONE
	if global_position.distance_to(rose) <= rose_reach + 0.05:
		_strike_left = strike_interval
		return Strike.ROSE
	if global_position.distance_squared_to(player) <= player_reach * player_reach:
		_strike_left = strike_interval
		return Strike.PLAYER
	return Strike.NONE


func hit(damage: int) -> bool:
	if not flying:
		return false
	_health.damage(damage)
	if not _health.is_empty():
		_fade.play(&"hit")
		return false
	flying = false
	_fade.play(&"vanish")
	return true


func reset() -> void:
	flying = false
	_fade.stop()
	position = _spawn
	modulate = Color.WHITE
	_strike_left = strike_interval
	hide()
