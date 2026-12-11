extends Camera2D

# Set these in the Inspector
@export var target: Node2D        # the player to follow
@export var fixed_y := 540.0      # keep the view centered vertically
@export var look_ahead := 320.0   # player appears in the left third of the screen

var _shake_tween: Tween

func _physics_process(_delta: float) -> void:
	if target:
		# Follow horizontally and lock the vertical position
		global_position = Vector2(target.global_position.x + look_ahead, fixed_y)

func shake(intensity: float = 8.0, duration: float = 0.25) -> void:
	if _shake_tween:
		_shake_tween.kill()
	_shake_tween = create_tween()
	for i in 6:
		var off := Vector2(randf_range(-intensity, intensity), randf_range(-intensity, intensity))
		_shake_tween.tween_property(self, "offset", off, duration / 6.0)
	_shake_tween.tween_property(self, "offset", Vector2.ZERO, duration / 6.0)
