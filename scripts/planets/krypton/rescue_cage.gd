extends WorldInteractable

@export var mission: RescueMission
@export var locked_prompt: String
@export var locked_message: String
@export var rescue_message: String

@onready var _body: CollisionShape2D = $Obstacle/Shape


func _ready() -> void:
	if mission.is_rescued():
		available = false
		_show_open()


func interaction_prompt() -> String:
	return super.interaction_prompt() if mission.can_open_cage() else locked_prompt


func interact() -> String:
	if mission.is_rescued():
		return ""
	if not mission.can_open_cage():
		return locked_message
	if not mission.release_fox($FreedSpot.global_position):
		return ""
	available = false
	_show_open()
	$OpenSound.play()
	return rescue_message


func _show_open() -> void:
	$Closed.hide()
	$Open.show()
	$WhiteFox.hide()
	_body.set_deferred("disabled", true)
