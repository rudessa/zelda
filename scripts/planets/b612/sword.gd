class_name PrinceSword
extends Node2D

@export var care: GardenCare
@export var front_hand := Vector2(6, -9)
@export var back_hand := Vector2(-5, -12)
@export var right_hand := Vector2(4, -10)
@export var left_hand := Vector2(-4, -10)
@export var idle_tilt := -0.72

@onready var _player := get_parent() as Explorer
@onready var _animation: AnimationPlayer = $AnimationPlayer
@onready var _held: Sprite2D = $HeldBlade
@onready var _pivot: Node2D = $Pivot


func _process(_delta: float) -> void:
	visible = care.equipped_tool == GardenCare.Tool.SWORD
	if not visible:
		_animation.stop()
		_pivot.hide()
		return
	_held.visible = not _animation.is_playing()
	if _held.visible:
		_pivot.hide()
		var direction := _player.facing_vector()
		_set_hand(direction)
		rotation = direction.angle() + idle_tilt


func swing(direction: Vector2) -> void:
	show()
	_held.hide()
	_set_hand(direction)
	rotation = direction.angle()
	_animation.stop()
	_animation.play(&"swing")


func _set_hand(direction: Vector2) -> void:
	match direction:
		Vector2.UP:
			position = back_hand
		Vector2.RIGHT:
			position = right_hand
		Vector2.LEFT:
			position = left_hand
		_:
			position = front_hand
