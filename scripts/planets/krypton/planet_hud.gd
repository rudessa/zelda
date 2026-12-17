extends ToolMenu

@export var mission: RescueMission
@export var fire_tool: FireTool
@export var count_format: String
@export var cage_ready_text: String
@export var rescued_text: String

@onready var _fire_button: Button = %Fireball


func _ready() -> void:
	_update_mission()


func _equip_shortcut(event: InputEvent) -> bool:
	if not event.is_action_pressed("equip_fireball"):
		return false
	_equip()
	return true


func _focus_active_tool() -> void:
	_fire_button.grab_focus()


func _equip() -> void:
	fire_tool.equip()
	_fire_button.set_pressed_no_signal(true)
	_update_mission()
	_close_tools()


func _update_mission() -> void:
	if mission.is_rescued():
		%MissionStatus.text = rescued_text
	elif mission.can_open_cage():
		%MissionStatus.text = cage_ready_text
	else:
		%MissionStatus.text = count_format % [mission.defeated_count(), mission.monster_goal]
	%FireSlot.visible = fire_tool.is_equipped()
	%FireHint.visible = not fire_tool.is_equipped() and not mission.is_rescued()
