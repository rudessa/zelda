extends WorldInteractable

@export var broken_message: String


func interact() -> String:
	available = false
	$Intact.hide()
	$Debris.show()
	$Obstacle/Shape.set_deferred("disabled", true)
	return broken_message
