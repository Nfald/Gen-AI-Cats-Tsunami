extends Node2D

@onready var label: Label = $Label

var _delta := 0

func setup(delta: int) -> void:
	_delta = delta
	if label:
		label.text = "%+d" % delta
		label.modulate = Color(0.0, 0.911, 0.0, 1.0) if delta > 0 else Color(1.0, 0.288, 0.259, 1.0)

func _ready() -> void:
	var tween := create_tween()
	tween.tween_property(self, "position:y", position.y - 10, 2.5)
	if label:
		tween.parallel().tween_property(label, "modulate:a", 0.0, 3.5)
	tween.tween_callback(queue_free)
