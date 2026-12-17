class_name RewardPlayback
extends Node2D

signal replay_requested

@export var animation_name: StringName

@onready var _animation: AnimationPlayer = $Animation
@onready var _sound: AudioStreamPlayer = $Sound


func play() -> void:
	_animation.stop()
	_animation.play(animation_name)
	_animation.advance(0.0)
	_sound.play()


func _request_replay() -> void:
	replay_requested.emit()
