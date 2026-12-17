class_name SilverBall
extends Node2D

signal ghost_defeated

@export var speed := 270.0
@export var return_speed := 330.0
@export var damage := 2

var _target: RoseGhost
var flying := false


func throw_from(origin: Vector2, target: RoseGhost) -> void:
	global_position = origin
	_target = target
	flying = true
	show()


func advance(player_position: Vector2, delta: float) -> void:
	if not flying:
		return
	if is_instance_valid(_target) and _target.flying:
		var aim := _target.global_position + Vector2(0, -6)
		global_position = global_position.move_toward(aim, speed * delta)
		if global_position.is_equal_approx(aim):
			var defeated := _target.hit(damage)
			_target = null
			if defeated:
				ghost_defeated.emit()
		return
	global_position = global_position.move_toward(player_position, return_speed * delta)
	if global_position.is_equal_approx(player_position):
		reset()


func reset() -> void:
	_target = null
	flying = false
	hide()
