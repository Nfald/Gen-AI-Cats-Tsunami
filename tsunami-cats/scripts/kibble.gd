extends Area2D

# How much kibble this pickup gives
@export var value := 1

func _ready() -> void:
	# Only the player can touch this (mask = layer 1)
	body_entered.connect(_on_body_entered)

func _on_body_entered(_body: Node2D) -> void:
	GameState.add_kibble(value)
	queue_free()
