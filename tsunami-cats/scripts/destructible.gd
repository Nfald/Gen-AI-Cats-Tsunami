extends Area2D

# Set in the Inspector
@export var reward_kibble := 2
@export var contains_human := false

const HUMAN_SCENE := preload("res://scenes/human.tscn")
const PUFF_SCENE := preload("res://scenes/puff.tscn")

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(_body: Node2D) -> void:
	GameState.add_kibble(reward_kibble)
	_spawn_break_effect()
	if contains_human:
		_spawn_human()
	queue_free()

func _spawn_break_effect() -> void:
	var puff := PUFF_SCENE.instantiate()
	get_parent().add_child(puff)
	puff.global_position = global_position
	puff.modulate = Color(1.0, 0.8, 0.5)  # brown-ish break puff

func _spawn_human() -> void:
	var human := HUMAN_SCENE.instantiate()
	human.position = position  # same parent, so same world spot
	human.monitoring = false
	get_parent().add_child.call_deferred(human)

	# Brief protection so the freed human is visible before being recruited
	get_tree().create_timer(0.5).timeout.connect(func() -> void:
		if is_instance_valid(human):
			human.set_deferred("monitoring", true)
	)
