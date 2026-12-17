extends Node2D

@export var can_distance := 13.0
@export var hand_height := 8.0
@export var spout_angle := 0.58

@onready var _player := get_parent() as Explorer
@onready var _can: Sprite2D = $Can
@onready var _animation: AnimationPlayer = $AnimationPlayer


func pour(target: Vector2) -> void:
	var direction := _player.global_position.direction_to(target)
	if direction.is_zero_approx():
		direction = _player.facing_vector()
	_player.face_for_action(direction, _animation.get_animation(&"pour").length)

	_can.position = direction * can_distance + Vector2.UP * hand_height
	_can.flip_h = direction.x < 0.0
	var art_angle := PI - spout_angle if _can.flip_h else spout_angle
	_can.rotation = direction.angle() - art_angle
	_animation.stop()
	_animation.play(&"pour")
