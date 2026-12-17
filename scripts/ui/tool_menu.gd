class_name ToolMenu
extends CanvasLayer

@export var player: Explorer

@onready var _panel: Control = %ToolMenu


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("tools_menu") or (_panel.visible and event.is_action_pressed("ui_cancel")):
		_toggle_tools()
	elif not _equip_shortcut(event):
		return
	get_viewport().set_input_as_handled()


func _toggle_tools() -> void:
	if _panel.visible:
		_close_tools()
	elif player.is_alive():
		_panel.show()
		player.set_tools_open(true)
		_focus_active_tool()


func _close_tools() -> void:
	_panel.hide()
	player.set_tools_open(false)


func _focus_active_tool() -> void:
	pass


func _equip_shortcut(_event: InputEvent) -> bool:
	return false
