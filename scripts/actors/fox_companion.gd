class_name FoxCompanion
extends Node2D

const TRAIL_STEPS := 16

@export var leader: Explorer
@export var formation_partner: Node2D
@export var join_record: StringName
@export var pace := 112.0
@export var side_distance := 16.0
@export var lead_distance := 8.0
@export var narrow_gap := 10.0
@export var trail_spacing := 4.0
@export var hearing_range := 72.0
@export var attention_duration := 1.35
@export var clearance: Shape2D
@export_flags_2d_physics var obstacle_mask := 1

@onready var _sprite: FacingSprite = $Visual

var _heading := Vector2.DOWN
var _look_target := Vector2.ZERO
var _attention_left := 0.0
var _last_leader_position: Vector2
var _trail: Array[Vector2] = []
var _probe := PhysicsShapeQueryParameters2D.new()


func _ready() -> void:
	_probe.shape = clearance
	_probe.collision_mask = obstacle_mask
	if not join_record.is_empty() and not get_tree().has_meta(join_record):
		hide()
		set_physics_process(false)
	elif leader != null:
		_reset_trail()


func join_at(world_position: Vector2) -> void:
	global_position = world_position
	_reset_trail()
	_sprite.face(leader.facing_vector())
	show()
	set_physics_process(true)


func _reset_trail() -> void:
	_last_leader_position = leader.global_position
	_trail.clear()
	_trail.append(_last_leader_position)


func _physics_process(delta: float) -> void:
	if leader == null:
		return

	_record_trail()
	var previous := global_position
	global_position = global_position.move_toward(_choose_target(), pace * delta)
	var motion := global_position - previous
	_attention_left = maxf(0.0, _attention_left - delta)
	if motion.is_zero_approx() and _attention_left > 0.0:
		_sprite.face(_look_target - global_position)
	else:
		_sprite.update_motion(motion)


func react_to_squeak(source: Vector2) -> void:
	if not is_physics_processing():
		return
	if global_position.distance_to(source) > hearing_range:
		return
	_look_target = source
	_attention_left = attention_duration


func _record_trail() -> void:
	var point := leader.global_position
	var motion := point - _last_leader_position
	if motion.length_squared() > 0.01:
		_heading = motion.normalized()
	_last_leader_position = point

	if point.distance_squared_to(_trail[-1]) >= trail_spacing * trail_spacing:
		_trail.append(point)
		if _trail.size() > TRAIL_STEPS:
			_trail.pop_front()


func _choose_target() -> Vector2:
	var center := leader.global_position
	var formation := center + _heading * lead_distance
	var sideways := _heading.orthogonal() * side_distance
	var near_side := formation + sideways
	var far_side := formation - sideways
	var swap_sides := global_position.distance_squared_to(near_side) > global_position.distance_squared_to(far_side)
	if formation_partner != null:
		var partner_position := formation_partner.global_position
		swap_sides = near_side.distance_squared_to(partner_position) < far_side.distance_squared_to(partner_position)
	elif absf(_heading.x) > absf(_heading.y):
		# При движении вбок лиса держится на переднем плане.
		swap_sides = near_side.y < far_side.y
	if swap_sides:
		near_side = formation - sideways
		far_side = formation + sideways

	if _can_reach(near_side):
		return near_side
	if _can_reach(far_side):
		return far_side

	# На узком проходе лиса идёт по следу Принца.
	for i in range(_trail.size() - 1, -1, -1):
		var point := _trail[i]
		if point.distance_squared_to(center) >= narrow_gap * narrow_gap and _can_reach(point):
			return point
	return global_position


func _can_reach(point: Vector2) -> bool:
	_probe.transform = Transform2D(0.0, global_position)
	_probe.motion = point - global_position
	var fractions := get_world_2d().direct_space_state.cast_motion(_probe)
	return not fractions.is_empty() and fractions[0] >= 1.0

