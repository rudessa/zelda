class_name GardenRose
extends CareAction

signal retry_requested

@export var ash_prompt: String
@export var covered_prompt: String
@export_multiline var covered_tool_prompt: String
@export var cover_prompt: String
@export var covered_message: String

@onready var _bloom: Sprite2D = $Bloom
@onready var _ashes: Sprite2D = $Ashes
@onready var _footprint: CollisionShape2D = $Obstacle/Shape
@onready var _cloche: Sprite2D = $Cloche
@onready var _health: HitPoints = $Health
@onready var _health_meter: Control = $HealthMeter

var destroyed := false
var _covered := false


func interaction_prompt() -> String:
	if destroyed:
		return ash_prompt
	var cloche_selected := care.equipped_tool == GardenCare.Tool.CLOCHE
	if is_covered():
		return covered_prompt if cloche_selected else covered_tool_prompt
	if cloche_selected:
		return cover_prompt
	return super.interaction_prompt()


func interact() -> String:
	if destroyed:
		retry_requested.emit()
		return ""
	if is_covered():
		return covered_message
	return super.interact()


func is_covered() -> bool:
	return _covered


func set_covered(covered: bool) -> void:
	_covered = covered
	_cloche.visible = covered


func is_alive() -> bool:
	return not _health.is_empty()


func take_damage(amount: int) -> void:
	_health.damage(amount)


func restore_health() -> void:
	_health.restore()


func show_health_meter(show_meter: bool) -> void:
	_health_meter.visible = show_meter


func turn_to_ash() -> void:
	destroyed = true
	_bloom.hide()
	_ashes.show()
	_footprint.set_deferred("disabled", true)
	available = true


func restore_bloom() -> void:
	destroyed = false
	_ashes.hide()
	_bloom.show()
	_footprint.set_deferred("disabled", false)
	available = true
