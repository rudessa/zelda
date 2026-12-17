class_name IceMonster
extends CharacterBody2D

signal defeated

@export var player: Explorer
@export var mission: RescueMission
@export var speed := 29.0
@export var notice_range := 82.0
@export var attack_range := 13.0
@export_range(1, 20) var attack_damage := 1

@onready var _health: HitPoints = $Health
@onready var _art: AnimatedSprite2D = $Art
@onready var _meter: ProgressBar = $HealthMeter
@onready var _attack_timer: Timer = $AttackInterval

var alive := true


func _ready() -> void:
	if mission.is_rescued():
		alive = false
		hide()
		$Shape.set_deferred("disabled", true)


func _physics_process(_delta: float) -> void:
	if not alive or not player.can_act():
		return
	var offset := player.global_position - global_position
	var distance := offset.length()
	if distance > notice_range:
		_art.play(&"idle")
		return
	_art.flip_h = offset.x < 0
	if distance <= attack_range:
		_art.play(&"idle")
		if _attack_timer.is_stopped():
			_attack_timer.start()
			mission.damage_player(attack_damage)
		return
	_art.play(&"walk")
	velocity = offset.normalized() * speed
	move_and_slide()


func take_fire_damage(amount: int) -> void:
	if not alive:
		return
	_health.damage(amount)
	if not _health.is_empty():
		return
	alive = false
	$Shape.set_deferred("disabled", true)
	_meter.hide()
	_art.play(&"melt")
	defeated.emit()


func _on_art_animation_finished() -> void:
	if not alive:
		hide()
