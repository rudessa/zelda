extends Chest

signal reward_played(world_position: Vector2)

@export var open_record: StringName
@export var reward_scene: PackedScene
@export var repeat_prompt: String

var _opened := false
var _effect: RewardPlayback


func _ready() -> void:
	if not open_record.is_empty() and get_tree().has_meta(open_record):
		_open_lid()
		if available:
			_create_reward()


func interaction_prompt() -> String:
	return repeat_prompt if _opened else super.interaction_prompt()


func interact() -> String:
	if not available:
		return ""
	if _opened:
		_play_reward()
		return ""
	_open_lid()
	if not open_record.is_empty():
		get_tree().set_meta(open_record, true)
	_create_reward()
	_play_reward()
	return opened_message


func _open_lid() -> void:
	super.interact()
	_opened = true
	available = not repeat_prompt.is_empty()


func _create_reward() -> void:
	_effect = reward_scene.instantiate() as RewardPlayback
	$RewardAnchor.add_child(_effect)
	_effect.replay_requested.connect(_play_reward)


func _play_reward() -> void:
	_effect.play()
	reward_played.emit($RewardAnchor.global_position)
