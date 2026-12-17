class_name GardenCare
extends Node

signal changed
signal poured(target: Vector2)
signal rose_watered_for_first_time

const DEPARTURE_RECORD := &"b612_departure"
enum Tool { NONE, CAN, CLOCHE, SWORD }

@export var player: Explorer
@export_range(1, 12) var can_capacity := 4
@export_range(0, 8) var volcano_goal := 3
@export_range(0, 12) var baobab_goal := 4
@export_range(0, 12) var plot_goal := 4
@export_range(0, 12) var ghost_goal := 6
@export var missing_tool_message: String
@export var can_key_hint: String
@export var empty_can_message: String

var equipped_tool := Tool.NONE
var water := 0
var rose_watered := false
var volcanoes_cleaned := 0
var baobabs_pulled := 0
var plots_watered := 0
var ghosts_repelled := 0
var completed_visit := false


func _ready() -> void:
	if not get_tree().has_meta(DEPARTURE_RECORD):
		return
	var record: Dictionary = get_tree().get_meta(DEPARTURE_RECORD)
	completed_visit = true
	equipped_tool = record.get("tool", Tool.CAN)
	water = record["water"]
	rose_watered = true
	volcanoes_cleaned = volcano_goal
	baobabs_pulled = baobab_goal
	plots_watered = plot_goal
	ghosts_repelled = ghost_goal


func remember_departure() -> void:
	get_tree().set_meta(DEPARTURE_RECORD, {"water": water, "tool": equipped_tool})


func equip(tool: Tool) -> void:
	equipped_tool = tool
	changed.emit()


func fill_can() -> void:
	water = can_capacity
	changed.emit()


func finish_watering(is_rose: bool, first_time: bool, target: Vector2) -> void:
	water -= 1
	if first_time:
		if is_rose:
			rose_watered = true
		else:
			plots_watered += 1
	changed.emit()
	poured.emit(target)
	if is_rose and first_time:
		rose_watered_for_first_time.emit()


func clean_volcano() -> void:
	volcanoes_cleaned += 1
	changed.emit()


func pull_baobab() -> void:
	baobabs_pulled += 1
	changed.emit()


func repel_ghost() -> void:
	ghosts_repelled += 1
	changed.emit()


func reset_defense() -> void:
	ghosts_repelled = 0
	changed.emit()


func can_depart() -> bool:
	return rose_watered and volcanoes_cleaned >= volcano_goal \
		and baobabs_pulled >= baobab_goal and plots_watered >= plot_goal \
		and ghosts_repelled >= ghost_goal


func completed_tasks() -> int:
	return int(rose_watered) + volcanoes_cleaned + baobabs_pulled + plots_watered + ghosts_repelled


func total_tasks() -> int:
	return 1 + volcano_goal + baobab_goal + plot_goal + ghost_goal
