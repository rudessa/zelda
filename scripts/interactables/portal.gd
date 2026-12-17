class_name PlanetPortal
extends WorldInteractable

@export_file("*.tscn") var destination: String


func interact() -> String:
	if destination.is_empty():
		return ""
	get_tree().call_deferred("change_scene_to_file", destination)
	return ""
