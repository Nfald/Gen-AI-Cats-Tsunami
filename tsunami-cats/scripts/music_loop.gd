extends AudioStreamPlayer

func _ready() -> void:
	if stream is AudioStreamMP3:
		stream.loop = true
		stream.loop_offset = 5.0
	play(5.0)
