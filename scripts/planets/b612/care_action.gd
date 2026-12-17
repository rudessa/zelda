class_name CareAction
extends WorldInteractable

enum Action { FILL, ROSE, PLOT, VOLCANO, BAOBAB }

@export var care: GardenCare
@export var action := Action.FILL

@onready var _before := get_node_or_null("Before") as CanvasItem
@onready var _after := get_node_or_null("After") as CanvasItem
@onready var _shape := get_node_or_null("Obstacle/Shape") as CollisionShape2D
@onready var _shore := get_node_or_null("Reach") as CollisionPolygon2D
@onready var _reach := get_node_or_null("Reach") as CollisionShape2D

var _completed := false


func _ready() -> void:
	if care != null and care.completed_visit and action != Action.FILL:
		_finish()


func interaction_prompt() -> String:
	if action == Action.FILL or action == Action.ROSE or action == Action.PLOT:
		if care.equipped_tool != GardenCare.Tool.CAN:
			return prompt + "\n" + care.can_key_hint
	return prompt


func interaction_distance_squared(point: Vector2) -> float:
	if _shore != null:
		return _distance_to_shore(point)
	return _watering_target(point).distance_squared_to(point)


func _watering_target(point: Vector2) -> Vector2:
	if _reach != null and _reach.shape is RectangleShape2D:
		var row := _reach.shape as RectangleShape2D
		var local_point := _reach.to_local(point)
		var closest := Vector2(clampf(local_point.x, -row.size.x * 0.5, row.size.x * 0.5), 0.0)
		return _reach.to_global(closest)
	return global_position


func _distance_to_shore(point: Vector2) -> float:
	var local_point := _shore.to_local(point)
	var boundary := _shore.polygon
	var distance := INF
	for i in range(boundary.size()):
		var next := (i + 1) % boundary.size()
		var edge := Geometry2D.get_closest_point_to_segment(local_point, boundary[i], boundary[next])
		distance = minf(distance, _shore.to_global(edge).distance_squared_to(point))
	return distance


func interact() -> String:
	if not available:
		return ""
	match action:
		Action.FILL:
			if care.equipped_tool != GardenCare.Tool.CAN:
				return care.missing_tool_message
			care.fill_can()
		Action.ROSE, Action.PLOT:
			if care.equipped_tool != GardenCare.Tool.CAN:
				return care.missing_tool_message
			if care.water <= 0:
				return care.empty_can_message
			var first_time := not _completed
			_finish()
			var target := _watering_target(care.player.global_position)
			care.finish_watering(action == Action.ROSE, first_time, target)
		Action.VOLCANO:
			care.clean_volcano()
			_finish()
		Action.BAOBAB:
			care.pull_baobab()
			_finish()

	return ""


func _finish() -> void:
	_completed = true
	available = action == Action.ROSE or action == Action.PLOT
	if _after != null:
		_before.hide()
		_after.show()
	if action == Action.BAOBAB and _shape != null:
		_shape.set_deferred("disabled", true)
