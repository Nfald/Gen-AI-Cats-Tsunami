extends Node2D

# Set in the Inspector
@export var player: CharacterBody2D
@export var max_visible_followers := 20
@export var ground_y := 960.0            # platform top; refreshed when the player lands
@export var player_feet_offset := 46.0   # player origin to feet (collision shape bottom)
@export var max_jump_delay := 0.2        # seconds; farthest follower jumps this much later

const FOLLOWER_SCENE := preload("res://scenes/follower.tscn")
const HISTORY_SECONDS := 1.0

var _followers: Array[Node2D] = []
var _offsets: Array[Vector2] = []
var _delays: Array[float] = []
var _feet_history: Array[float] = []
var _has_landed := false
var _drop_offset := 200.0

func _ready() -> void:
	# Create the whole pool once and reuse these nodes
	for i in max_visible_followers:
		var follower: Node2D = FOLLOWER_SCENE.instantiate()
		add_child(follower)
		_followers.append(follower)
		# Evenly spaced behind the player
		var offset := Vector2(-(float(i) + 1.0) * 50.0, 0.0)
		_offsets.append(offset)
		# Followers farther back join the jump wave later
		_delays.append(remap(-offset.x, 40.0, 220.0, 0.0, max_jump_delay))

	GameState.cat_count_changed.connect(_on_cat_count_changed)
	_update_visibility()

func _physics_process(_delta: float) -> void:
	if player == null:
		return

	# Remember the platform line and start following once the player lands
	var was_landed := _has_landed
	if player.is_on_floor():
		_has_landed = true
		ground_y = player.global_position.y + player_feet_offset
	if _has_landed and not was_landed:
		_update_visibility()

	# Before the first landing, drop from above; after that, follow the player's feet
	var feet_y := ground_y
	if not _has_landed:
		_drop_offset = max(0.0, _drop_offset - 2000.0 * _delta)
		feet_y = ground_y - _drop_offset
	else:
		feet_y = player.global_position.y + player_feet_offset

	# Record the feet line so followers can replay it with a delay
	_feet_history.push_back(feet_y)
	var max_samples := int(ceil(HISTORY_SECONDS * Engine.physics_ticks_per_second)) + 1
	if _feet_history.size() > max_samples:
		_feet_history.pop_front()

	# Move each visible follower behind the player, jumping in a wave
	var ticks := Engine.physics_ticks_per_second
	for i in _followers.size():
		var follower := _followers[i]
		if not follower.visible:
			continue
		var delay_ticks := int(round(_delays[i] * ticks))
		var sample_index := clampi(_feet_history.size() - 1 - delay_ticks, 0, _feet_history.size() - 1)
		follower.global_position = Vector2(player.global_position.x + _offsets[i].x, _feet_history[sample_index])

func _on_cat_count_changed(_count: int) -> void:
	_update_visibility()

func _update_visibility() -> void:
	# Show as many followers as cats we have, up to the cap
	var shown := clampi(GameState.cat_count - 1, 0, max_visible_followers)
	for i in _followers.size():
		var f := _followers[i] as Area2D
		if not _has_landed:
			f.visible = false
		elif i < shown:
			f.visible = true
			var v := f.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
			if v and v.animation != "run" and v.animation != "jump":
				v.play("run")
		else:
			if f.visible:
				var v2 := f.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
				if v2:
					v2.play("game_over")
				var t := get_tree().create_timer(0.4)
				t.timeout.connect(func(): f.visible = false)
