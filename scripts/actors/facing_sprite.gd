class_name FacingSprite
extends AnimatedSprite2D

var _direction := "down"


func facing_vector() -> Vector2:
	match _direction:
		"up":
			return Vector2.UP
		"left":
			return Vector2.LEFT
		"right":
			return Vector2.RIGHT
		_:
			return Vector2.DOWN


func update_motion(motion: Vector2) -> void:
	if motion.is_zero_approx():
		play("idle_" + _direction)
	else:
		_set_direction(motion)
		play("walk_" + _direction)


func face(direction: Vector2) -> void:
	if not direction.is_zero_approx():
		_set_direction(direction)
	play("idle_" + _direction)


func _set_direction(direction: Vector2) -> void:
	if absf(direction.x) > absf(direction.y):
		_direction = "right" if direction.x > 0 else "left"
	else:
		_direction = "down" if direction.y > 0 else "up"
