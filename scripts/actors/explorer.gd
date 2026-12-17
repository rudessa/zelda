class_name Explorer
extends CharacterBody2D

signal prompt_changed(text: String)
signal interacted(text: String)

@export var walk_speed := 76.0

@onready var _reach: Area2D = $Reach
@onready var _sprite: FacingSprite = $Visual
@onready var _health: HitPoints = $Health

var _prompt := ""
var _action_left := 0.0
var _tools_open := false


func is_alive() -> bool:
	return not _health.is_empty()


func can_act() -> bool:
	return is_alive() and not _tools_open


func set_tools_open(open: bool) -> void:
	_tools_open = open


func take_damage(amount: int) -> void:
	_health.damage(amount)


func restore_health() -> void:
	_health.restore()


func facing_vector() -> Vector2:
	return _sprite.facing_vector()


func face_for_action(direction: Vector2, duration: float) -> void:
	_sprite.face(direction)
	_action_left = duration
	velocity = Vector2.ZERO


func _physics_process(delta: float) -> void:
	if not can_act():
		return
	if _action_left > 0.0:
		_action_left -= delta
		return

	var direction := Input.get_vector("walk_left", "walk_right", "walk_up", "walk_down")
	velocity = direction * walk_speed
	move_and_slide()
	_sprite.update_motion(get_real_velocity())

	var target := _nearest_object()
	var prompt := target.interaction_prompt() if target != null else ""
	if prompt != _prompt:
		_prompt = prompt
		prompt_changed.emit(_prompt)
	if target != null and Input.is_action_just_pressed("interact"):
		var message := target.interact()
		if not message.is_empty():
			interacted.emit(message)


func _nearest_object() -> WorldInteractable:
	var nearest: WorldInteractable
	var distance := INF
	for area in _reach.get_overlapping_areas():
		var object := area as WorldInteractable
		if object == null or not object.available:
			continue
		var candidate := object.interaction_distance_squared(global_position)
		if candidate < distance:
			nearest = object
			distance = candidate
	return nearest
