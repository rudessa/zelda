extends ToolMenu

@export var care: GardenCare
@export var progress_format: String
@export var details_format: String
@export var water_format: String

@onready var _buttons: Array[Button] = [%WateringCan, %Cloche, %Sword]


func _ready() -> void:
	_update_status()


func _equip_shortcut(event: InputEvent) -> bool:
	if event.is_action_pressed("equip_can"):
		_on_can_pressed()
	elif event.is_action_pressed("equip_cloche"):
		_on_cloche_pressed()
	elif event.is_action_pressed("equip_sword"):
		_on_sword_pressed()
	else:
		return false
	return true


func _focus_active_tool() -> void:
	var selected := maxi(0, int(care.equipped_tool) - 1)
	_buttons[selected].grab_focus()


func _update_status() -> void:
	%Progress.text = progress_format % [care.completed_tasks(), care.total_tasks()]
	%ProgressBar.max_value = care.total_tasks()
	%ProgressBar.value = care.completed_tasks()
	%TaskDetails.text = details_format % [
		int(care.rose_watered), care.plots_watered, care.plot_goal,
		care.volcanoes_cleaned, care.volcano_goal, care.baobabs_pulled, care.baobab_goal,
		care.ghosts_repelled, care.ghost_goal
	]
	var selected := int(care.equipped_tool) - 1
	for i in range(_buttons.size()):
		_buttons[i].set_pressed_no_signal(i == selected)
	%HeldTool.visible = selected >= 0
	if selected >= 0:
		%ToolIcon.texture = _buttons[selected].icon
		%ToolStatus.text = water_format % [care.water, care.can_capacity] if care.equipped_tool == GardenCare.Tool.CAN else str(selected + 1)


func _equip(tool: GardenCare.Tool) -> void:
	care.equip(tool)
	_close_tools()


func _on_can_pressed() -> void:
	_equip(GardenCare.Tool.CAN)


func _on_cloche_pressed() -> void:
	_equip(GardenCare.Tool.CLOCHE)


func _on_sword_pressed() -> void:
	_equip(GardenCare.Tool.SWORD)
