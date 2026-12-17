class_name FireOrb
extends CharacterBody2D

signal struck

@export var speed := 236.0
@export var travel_range := 128.0
@export var damage := 2

var _direction := Vector2.RIGHT
var _remaining := 0.0


func launch(origin: Vector2, direction: Vector2) -> void:
	global_position = origin
	_direction = direction.normalized()
	$Art.rotation = _direction.angle()
	_remaining = travel_range


func _physics_process(delta: float) -> void:
	var step := minf(speed * delta, _remaining)
	var collision := move_and_collide(_direction * step)
	if collision != null:
		var monster := collision.get_collider() as IceMonster
		if monster != null:
			monster.take_fire_damage(damage)
		struck.emit()
		queue_free()
		return
	_remaining -= step
	if _remaining <= 0.0:
		queue_free()
