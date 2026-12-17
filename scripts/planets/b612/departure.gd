extends PlanetPortal

@export var care: GardenCare
@export_multiline var blocked_message: String


func interact() -> String:
	if not care.can_depart():
		return blocked_message
	care.remember_departure()
	return super.interact()
