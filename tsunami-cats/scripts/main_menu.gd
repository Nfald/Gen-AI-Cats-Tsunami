extends Control

const MAIN_SCENE := "res://scenes/main.tscn"

func _ready() -> void:
	# A menu is always shown unpaused
	get_tree().paused = false
	%PlayButton.pressed.connect(_on_play_pressed)
	%QuitButton.pressed.connect(_on_quit_pressed)

func _on_play_pressed() -> void:
	GameState.reset()  # every run starts with fresh data
	get_tree().change_scene_to_file(MAIN_SCENE)

func _on_quit_pressed() -> void:
	get_tree().quit()
