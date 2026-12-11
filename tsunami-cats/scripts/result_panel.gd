extends CanvasLayer

@onready var _root: Control = $Root
@onready var _distance_label: Label = $Root/Center/Panel/DistanceLabel
@onready var _max_cats_label: Label = $Root/Center/Panel/MaxCatsLabel
@onready var _kibble_label: Label = $Root/Center/Panel/KibbleLabel
@onready var _restart_button: Button = $Root/Center/Panel/RestartButton

func _ready() -> void:
	_root.visible = false
	_restart_button.pressed.connect(_on_restart_pressed)
	GameState.game_over.connect(_on_game_over)

func _on_game_over() -> void:
	_distance_label.text = "Distance: %d" % int(GameState.distance)
	_max_cats_label.text = "Max cats: %d" % GameState.max_cat_count
	_kibble_label.text = "Kibble: %d" % GameState.kibble
	_root.visible = true

func _on_restart_pressed() -> void:
	GameState.reset()
	get_tree().reload_current_scene()
