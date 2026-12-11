extends CanvasLayer

@onready var kibble_label: Label = %KibbleLabel
@onready var cats_label: Label = %CatsLabel
@onready var distance_label: Label = %DistanceLabel
@onready var _safe_area: MarginContainer = %SafeArea
@onready var _pause_panel: Control = %PausePanel
@onready var _pause_button: Button = %PauseButton
@onready var _resume_button: Button = %ResumeButton
@onready var _quit_button: Button = %QuitButton

var _prev_cat_count := 0

func _ready() -> void:
	# Update the labels when run data changes
	GameState.kibble_changed.connect(_on_kibble_changed)
	GameState.cat_count_changed.connect(_on_cat_count_changed)

	# Show the current values right away
	_prev_cat_count = GameState.cat_count
	_on_kibble_changed(GameState.kibble)
	_on_cat_count_changed(GameState.cat_count)

	_pause_button.pressed.connect(_on_pause_pressed)
	_resume_button.pressed.connect(_on_resume_pressed)
	_quit_button.pressed.connect(_on_quit_pressed)

	# Keep the HUD inside the notch/status bar area on phones
	get_viewport().size_changed.connect(_apply_safe_area)
	_apply_safe_area.call_deferred()

func _process(_delta: float) -> void:
	distance_label.text = "%d" % int(GameState.distance)

func _unhandled_input(event: InputEvent) -> void:
	# The pause action toggles the scene tree pause; ignore it after game over
	if event.is_action_pressed("pause") and not GameState.is_game_over:
		_toggle_pause()
		get_viewport().set_input_as_handled()

func _on_kibble_changed(kibble: int) -> void:
	kibble_label.text = "%d" % kibble

func _on_cat_count_changed(cat_count: int) -> void:
	var delta := cat_count - _prev_cat_count
	_prev_cat_count = cat_count
	cats_label.text = "%d" % cat_count
	if delta != 0:
		_spawn_floating_text(delta)

func _on_pause_pressed() -> void:
	if not GameState.is_game_over:
		_toggle_pause()

func _toggle_pause() -> void:
	var paused := not get_tree().paused
	get_tree().paused = paused
	_pause_panel.visible = paused

func _on_resume_pressed() -> void:
	get_tree().paused = false
	_pause_panel.visible = false

func _on_quit_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _spawn_floating_text(delta: int) -> void:
	var player := get_node_or_null("/root/Main/Player") as Node2D
	if player == null:
		return
	var packed := load("res://scenes/floating_text.tscn") as PackedScene
	if packed == null:
		return
	var scene := get_tree().current_scene
	if scene == null:
		return
	var marker := packed.instantiate() as Node2D
	scene.add_child(marker)
	marker.global_position = player.global_position + Vector2(0, -40)
	if marker.has_method("setup"):
		marker.setup(delta)

func _apply_safe_area() -> void:
	# Desktop windows have no notch, so only inset on mobile devices
	if not OS.has_feature("mobile"):
		return

	var safe := DisplayServer.get_display_safe_area()
	if safe.size == Vector2i.ZERO:
		return

	var view_size := get_viewport().get_visible_rect().size
	var to_canvas := get_viewport().get_screen_transform().affine_inverse()
	var top_left := to_canvas * Vector2(safe.position)
	var bottom_right := to_canvas * Vector2(safe.end)

	_safe_area.add_theme_constant_override("margin_left", int(maxf(0.0, top_left.x)))
	_safe_area.add_theme_constant_override("margin_top", int(maxf(0.0, top_left.y)))
	_safe_area.add_theme_constant_override("margin_right", int(maxf(0.0, view_size.x - bottom_right.x)))
	_safe_area.add_theme_constant_override("margin_bottom", int(maxf(0.0, view_size.y - bottom_right.y)))
