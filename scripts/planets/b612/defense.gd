extends Node2D

signal notice(text: String)

@export var care: GardenCare
@export var player: Explorer
@export var rose: GardenRose
@export var sword: PrinceSword
@export var swing_range := 42.0
@export_range(0.0, 1.0) var swing_cone := 0.25
@export var sword_damage := 2
@export var cover_range := 40.0
@export var warning_text: String
@export var next_wave_text: String
@export var retry_text: String
@export var rose_lost_text: String
@export var missing_sword_text: String
@export var missing_cloche_text: String
@export var approach_rose_text: String

@onready var _delay: Timer = $LaunchDelay
@onready var _shelter: Timer = $Shelter
@onready var _cooldown: Timer = $ShelterCooldown
@onready var _swing_cooldown: Timer = $SwingCooldown
@onready var _waves := $Waves.get_children()
@onready var _night: AnimationPlayer = $Lighting

var _wave_index := 0
var _active := false
var _guarding := false
var _departure_night := false


func _ready() -> void:
	_on_care_changed()


func _on_care_changed() -> void:
	if _departure_night or not care.can_depart():
		return
	_departure_night = true
	if not _guarding:
		_night.play(&"dusk")


func start() -> void:
	if care.completed_visit or _guarding:
		return
	_guarding = true
	if rose.is_covered():
		_shelter.start()
	rose.show_health_meter(true)
	_night.play(&"dusk")
	notice.emit(warning_text)
	_delay.start()


func _on_launch_delay_timeout() -> void:
	for ghost in _current_wave():
		ghost.launch()
	_active = true


func _physics_process(delta: float) -> void:
	if not _active or not player.can_act():
		return
	for ghost in _current_wave():
		var strike: int = ghost.fly_toward(rose.global_position, player.global_position, delta)
		match strike:
			RoseGhost.Strike.ROSE:
				if not rose.is_covered():
					rose.take_damage(ghost.strike_damage)
			RoseGhost.Strike.PLAYER:
				player.take_damage(ghost.strike_damage)
		if not rose.is_alive():
			_lose_rose()
			return
		if not player.is_alive():
			_retry()
			return


func _unhandled_input(event: InputEvent) -> void:
	if not player.can_act():
		return
	if event.is_action_pressed("use_combat_tool"):
		if care.equipped_tool == GardenCare.Tool.CLOCHE:
			_cover_rose()
		elif care.equipped_tool == GardenCare.Tool.SWORD or _active:
			_swing()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("cover_rose"):
		_cover_rose()
		get_viewport().set_input_as_handled()


func _swing() -> void:
	if care.equipped_tool != GardenCare.Tool.SWORD:
		notice.emit(missing_sword_text)
		return
	if not _swing_cooldown.is_stopped():
		return
	var direction := player.facing_vector()
	sword.swing(direction)
	$SwordSwipe.play()
	_swing_cooldown.start()
	if not _active:
		return
	var hit_any := false
	for node in _current_wave():
		var ghost := node as RoseGhost
		var offset := ghost.global_position - player.global_position
		var in_front := offset.is_zero_approx() or offset.normalized().dot(direction) >= swing_cone
		if ghost.flying and in_front and offset.length_squared() <= swing_range * swing_range:
			hit_any = true
			if ghost.hit(sword_damage):
				care.repel_ghost()
	if hit_any:
		$SwordHit.play()
	_check_wave_finished()


func _cover_rose() -> void:
	if care.equipped_tool != GardenCare.Tool.CLOCHE:
		notice.emit(missing_cloche_text)
		return
	if player.global_position.distance_squared_to(rose.global_position) > cover_range * cover_range:
		notice.emit(approach_rose_text)
		return
	if rose.destroyed:
		return
	if not _guarding:
		rose.set_covered(not rose.is_covered())
		return
	if _shelter.is_stopped() and _cooldown.is_stopped():
		rose.set_covered(true)
		_shelter.start()


func _on_shelter_timeout() -> void:
	rose.set_covered(false)
	_cooldown.start()


func _check_wave_finished() -> void:
	for ghost in _current_wave():
		if ghost.flying:
			return
	_active = false
	_wave_index += 1
	if _wave_index < _waves.size():
		notice.emit(next_wave_text)
		_delay.start()
		return
	_guarding = false
	_shelter.stop()
	_cooldown.stop()
	rose.show_health_meter(false)
	if not _departure_night:
		_night.play(&"dawn")


func _lose_rose() -> void:
	_reset_wave()
	_guarding = false
	rose.turn_to_ash()
	rose.show_health_meter(false)
	if not _departure_night:
		_night.play(&"dawn")
	notice.emit(rose_lost_text)


func _on_rose_retry_requested() -> void:
	rose.restore_bloom()
	_restore_health()
	start()


func _retry() -> void:
	_reset_wave()
	_restore_health()
	notice.emit(retry_text)
	_delay.start()


func _restore_health() -> void:
	player.global_position = $Respawn.global_position
	player.restore_health()
	rose.restore_health()


func _reset_wave() -> void:
	_active = false
	_delay.stop()
	_swing_cooldown.stop()
	_reset_cover()
	for wave in _waves:
		for ghost in wave.get_children():
			ghost.reset()
	_wave_index = 0
	care.reset_defense()


func _reset_cover() -> void:
	_shelter.stop()
	_cooldown.stop()
	rose.set_covered(false)


func _current_wave() -> Array[Node]:
	return _waves[_wave_index].get_children()
