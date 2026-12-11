extends Area2D

# Set in the Inspector
@export var runs_away := false
@export var run_speed := 120.0

const PUFF_SCENE := preload("res://scenes/puff.tscn")
const SFX_TRANSFORM := preload("res://assets/music/Cats_tranform.wav")

const HUMAN_TYPES := ["adult", "child", "cleaner", "vendor"]

var _frames: Array[Texture2D] = []
var _frame_index := 0
var _anim_timer := 0.0
var _anim_fps := 8.0
var _transforming := false
var _kind := "adult"

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_pick_random_human()

func _pick_random_human() -> void:
	var sprite := get_node_or_null("Sprite2D") as Sprite2D
	if sprite == null:
		return
	sprite.flip_h = runs_away
	var kind: String = HUMAN_TYPES[randi() % HUMAN_TYPES.size()]
	_kind = kind
	var state := "run" if runs_away else "idle"
	_frames.clear()
	for i in range(1, 5):
		var path := "res://assets/humans/human_%s_%s_%02d.png" % [kind, state, i]
		var tex := load(path) as Texture2D
		if tex:
			_frames.append(tex)
	if _frames.is_empty():
		var fallback := "res://assets/humans/human_%s_%s_01.png" % [kind, state]
		var t := load(fallback) as Texture2D
		if t:
			_frames.append(t)
	if not _frames.is_empty():
		sprite.texture = _frames[0]

func _play_sfx(stream: AudioStream) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = stream
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)

func _physics_process(delta: float) -> void:
	if _transforming:
		if _frames.size() > 1:
			_anim_timer += delta
			if _anim_timer >= 1.0 / _anim_fps:
				_anim_timer = 0.0
				_frame_index += 1
				if _frame_index >= _frames.size():
					_spawn_puff()
					queue_free()
					return
				var sprite := get_node_or_null("Sprite2D") as Sprite2D
				if sprite:
					sprite.texture = _frames[_frame_index]
		return
	if runs_away:
		position.x -= run_speed * delta
	# animate
	if _frames.size() > 1:
		_anim_timer += delta
		if _anim_timer >= 1.0 / _anim_fps:
			_anim_timer = 0.0
			_frame_index = (_frame_index + 1) % _frames.size()
			var sprite := get_node_or_null("Sprite2D") as Sprite2D
			if sprite:
				sprite.texture = _frames[_frame_index]

func _on_body_entered(_body: Node2D) -> void:
	# The human becomes a cat
	GameState.add_cats(1)
	_play_sfx(SFX_TRANSFORM)
	_transforming = true
	runs_away = false
	var sprite := get_node_or_null("Sprite2D") as Sprite2D
	if sprite == null:
		queue_free()
		return
	# find kind from current? re-pick not needed; use transform frames of a random type
	var kind: String = _kind
	_frames.clear()
	for i in range(1, 5):
		var path := "res://assets/humans/human_%s_transform_%02d.png" % [kind, i]
		var tex := load(path) as Texture2D
		if tex:
			_frames.append(tex)
	if _frames.is_empty():
		queue_free()
		return
	_frame_index = 0
	sprite.texture = _frames[0]

func _spawn_puff() -> void:
	var puff := PUFF_SCENE.instantiate()
	get_parent().add_child(puff)
	puff.global_position = global_position
