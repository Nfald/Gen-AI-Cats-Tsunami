extends Node2D

const HAZARD_SCENES := [
	"res://scenes/hazard_fence.tscn",
	"res://scenes/hazard_puddle.tscn",
	"res://scenes/hazard_vacuum.tscn",
]

func _ready() -> void:
	var scene_path: String = HAZARD_SCENES[randi() % HAZARD_SCENES.size()]
	var packed := load(scene_path) as PackedScene
	if packed:
		var inst := packed.instantiate()
		add_child(inst)
