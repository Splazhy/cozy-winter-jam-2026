extends AudioStreamPlayer

enum Stage {BASE, WARM, JOLLY}

const VOLUME_TARGET_MAP: Dictionary[Stage, Array] = {
	Stage.BASE: [1.0, 0.0, 0.0],
	Stage.WARM: [1.0, 1.0, 0.0],
	Stage.JOLLY: [1.0, 1.0, 1.0],
}

@export var music_stage := Stage.BASE:
	set(value):
		music_stage = value
		(func():
			var targets := VOLUME_TARGET_MAP[music_stage]
			for idx in range(len(Stage)):
				var cur_vol := get_layer_volume(idx)
				var target_vol: float = targets[idx]
				if not is_equal_approx(cur_vol, target_vol):
					var tween := create_tween()
					tween.tween_method(func(vol: float): set_layer_volume(idx, vol), cur_vol, target_vol, fade_duration)
		).call_deferred()

@export var fade_duration: float = 1.0

var music_stream: AudioStreamSynchronized

func _ready() -> void:
	music_stream = stream as AudioStreamSynchronized
	music_stage = music_stage  # Hack to activate setter of music_stage

# individual layer volume
func set_layer_volume(layer: Stage, volume: float) -> void:
	var target_db := linear_to_db(maxf(volume, 1e-4))
	print(layer, " ", target_db)
	music_stream.set_sync_stream_volume(layer, target_db)

func get_layer_volume(layer: Stage) -> float:
	return db_to_linear(music_stream.get_sync_stream_volume(layer))
