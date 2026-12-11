extends Area2D

@export var damage := 1

var _triggered := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	# blink outline-ish (modulate) to mark danger
	var t := create_tween().set_loops()
	t.tween_property(self, "modulate", Color(1, 0.4, 0.4, 1), 0.8)
	t.tween_property(self, "modulate", Color(1, 1, 1, 1), 0.8)

func _on_area_entered(area: Area2D) -> void:
	if area.has_method("take_damage"):
		_on_body_entered(area)

func _on_body_entered(body: Node2D) -> void:
	if _triggered:
		return
	if body.has_method("take_damage"):
		_triggered = true
		set_deferred("monitoring", false)
		body.take_damage(damage)