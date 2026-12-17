class_name HitPoints
extends Node

signal changed(current: int, maximum: int)

@export_range(1, 20) var maximum := 5
var current := 0


func _ready() -> void:
	restore()


func restore() -> void:
	current = maximum
	changed.emit(current, maximum)


func damage(amount: int) -> void:
	current = maxi(0, current - amount)
	changed.emit(current, maximum)


func is_empty() -> bool:
	return current == 0
