class_name WorldInteractable
extends Area2D

@export var prompt: String
var available := true


func interact() -> String:
	return ""


func interaction_prompt() -> String:
	return prompt


func interaction_distance_squared(point: Vector2) -> float:
	return global_position.distance_squared_to(point)
