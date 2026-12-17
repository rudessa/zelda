extends WorldInteractable

@export_multiline var message: String
@export var use_once := false


func interact() -> String:
	if use_once:
		available = false
	return message
