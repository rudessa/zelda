extends PlanetPortal

@export var mission: RescueMission
@export var locked_prompt: String
@export var locked_message: String


func interaction_prompt() -> String:
	return super.interaction_prompt() if mission.is_rescued() else locked_prompt


func interact() -> String:
	if not mission.is_rescued():
		return locked_message
	return super.interact()
