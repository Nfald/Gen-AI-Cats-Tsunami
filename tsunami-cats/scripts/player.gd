extends CharacterBody2D

const SFX_JUMP := preload("res://assets/music/Cats_jump.wav")
const SFX_DIE := preload("res://assets/music/Cats_die.wav")

# Tunable values in the Inspector
@export var run_speed := 300.0            # starting auto-run speed
@export var run_speed_gain := 10.0        # extra px/s gained each second
@export var max_run_speed := 560.0        # speed cap
@export var jump_velocity := -600.0
@export var gravity := 1500.0
@export var allow_double_jump := false
@export var invulnerability_duration := 1.0

@onready var _visual: AnimatedSprite2D = $AnimatedSprite2D
@onready var _invulnerability_timer: Timer = $InvulnerabilityTimer

var _jumps_used := 0
var _invulnerable := false
var _blink_tween: Tween
var _current_run_speed := 0.0

func _ready() -> void:
	_current_run_speed = run_speed
	_invulnerability_timer.timeout.connect(_on_invulnerability_timeout)
	GameState.game_over.connect(_on_game_over)

func _play_sfx(stream: AudioStream) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = stream
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)

func _physics_process(delta: float) -> void:
	# Reset the jump count while standing on the floor
	if is_on_floor():
		_jumps_used = 0
	else:
		velocity.y += gravity * delta

	# Gradually speed up until the cap
	_current_run_speed = minf(_current_run_speed + run_speed_gain * delta, max_run_speed)

	# Auto-run to the right
	velocity.x = _current_run_speed

	# Jump (once, or twice if double jump is enabled)
	if Input.is_action_just_pressed("jump"):
		var max_jumps := 2 if allow_double_jump else 1
		if _jumps_used < max_jumps:
			velocity.y = jump_velocity
			_jumps_used += 1
			_play_sfx(SFX_JUMP)

	# Variable jump height: release early for shorter jump
	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= 0.5

	move_and_slide()
	_update_animation()

	# Track how far this run has gone (shown in HUD and result panel)
	GameState.distance += velocity.x * delta

func _update_animation() -> void:
	# Run on the floor, jump while airborne
	if is_on_floor():
		if _visual.animation != "run":
			_visual.play("run")
	else:
		if _visual.animation != "jump":
			_visual.play("jump")

func take_damage(amount: int) -> void:
	if _invulnerable:
		return  # hazards do nothing while blinking
	_play_sfx(SFX_DIE)
	var cam := get_viewport().get_camera_2d()
	if cam and cam.has_method("shake"):
		cam.shake(10.0, 0.3)

	_invulnerable = true
	GameState.remove_cats(amount)

	# Blink while invulnerable
	_invulnerability_timer.start(invulnerability_duration)
	_blink_tween = create_tween()
	_blink_tween.set_loops()
	_blink_tween.tween_property(_visual, "modulate:a", 0.2, 0.1)
	_blink_tween.tween_property(_visual, "modulate:a", 1.0, 0.1)

func _on_invulnerability_timeout() -> void:
	_invulnerable = false
	if _blink_tween:
		_blink_tween.kill()
	_visual.modulate.a = 1.0

func _on_game_over() -> void:
	_play_sfx(SFX_DIE)
	# Freeze in place when the run ends
	velocity = Vector2.ZERO
	set_physics_process(false)

	# Stop the hurt blink so the game over pose is clearly visible
	_on_invulnerability_timeout()
	_visual.play("game_over")
