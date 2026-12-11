extends Node2D

# Set these in the Inspector
@export var player: Node2D
@export var easy_chunks: Array[PackedScene] = []
@export var medium_chunks: Array[PackedScene] = []
@export var hard_chunks: Array[PackedScene] = []
@export var medium_unlock_distance := 3000.0
@export var hard_unlock_distance := 6000.0
@export var spawn_distance := 1500.0   # spawn the next chunk this far before the end
@export var free_distance := 6000.0   # free chunks this far behind the camera

var _chunks: Array[Chunk] = []
var _next_x := 0.0

func _ready() -> void:
	_spawn_chunk()  # the first chunk replaces the test floor
	GameState.game_over.connect(_on_game_over)

func _physics_process(_delta: float) -> void:
	if _chunks.is_empty() or player == null:
		return

	# Spawn a new chunk when the player gets close to the last chunk's end
	var last: Chunk = _chunks.back()
	if player.global_position.x > last.global_position.x + last.chunk_width - spawn_distance:
		_spawn_chunk()

	_free_old_chunks()

func _spawn_chunk() -> void:
	var scene := _pick_chunk_scene()
	if scene == null:
		return

	# Pick a random chunk and place it right after the previous one
	var chunk := scene.instantiate() as Chunk
	chunk.position = Vector2(_next_x, 0.0)
	add_child(chunk)
	_chunks.append(chunk)
	_next_x += chunk.chunk_width

func _pick_chunk_scene() -> PackedScene:
	# Easy chunks are always in the pool; harder ones unlock by distance
	var pool: Array[PackedScene] = []
	pool.append_array(easy_chunks)
	if GameState.distance >= medium_unlock_distance:
		pool.append_array(medium_chunks)
	if GameState.distance >= hard_unlock_distance:
		pool.append_array(hard_chunks)

	if pool.is_empty():
		return null
	return pool.pick_random() as PackedScene

func _free_old_chunks() -> void:
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return

	# Remove chunks that are now far behind the camera
	for chunk in _chunks.duplicate():
		var chunk_end: float = chunk.global_position.x + chunk.chunk_width
		if chunk_end < camera.global_position.x - free_distance:
			_chunks.erase(chunk)
			chunk.queue_free()

func _on_game_over() -> void:
	# Stop spawning (and freeing) chunks when the run ends
	set_physics_process(false)
