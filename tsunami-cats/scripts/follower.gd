extends Area2D

const SFX_DIE := preload("res://assets/music/Cats_die.wav")

@onready var _visual: AnimatedSprite2D = $AnimatedSprite2D

var _prev_y := 0.0
var _jumping := false

func _ready() -> void:
	_visual.play("run")
	_visual.frame = randi() % _visual.sprite_frames.get_frame_count("run")
	_prev_y = global_position.y

func _process(_delta: float) -> void:
	if global_position.y < _prev_y - 2.0:
		if not _jumping:
			_jumping = true
			_visual.play("jump")
	elif _jumping:
		_jumping = false
		_visual.play("run")
	_prev_y = global_position.y

func take_damage(_amount: int) -> void:
	GameState.remove_cats(1)
	_play_sfx(SFX_DIE)
	visible = false
	set_deferred("monitoring", false)

func _play_sfx(stream: AudioStream) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = stream
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)
