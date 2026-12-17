class_name Chest
extends WorldInteractable

@export var opened_message: String


func interact() -> String:
	available = false
	$Closed.hide()
	$Open.show()
	return opened_message
