extends AudioStreamPlayer

enum Stage {BASE, WARM, JOLLY}

@export var test_music_stage: Stage = Stage.BASE # temp for testing

var music_stream: AudioStreamSynchronized

func _ready() -> void:
	music_stream = stream as AudioStreamSynchronized
	turn_base()

func _process(_delta: float) -> void:
	match test_music_stage:
		Stage.BASE:
			turn_base()
		Stage.WARM:
			turn_warm()
		Stage.JOLLY:
			turn_jolly()

# individual layer volume
func set_layer_volume(layer: Stage, volume: float) -> void:
	var target_db := linear_to_db(volume)
	music_stream.set_sync_stream_volume(layer, target_db)

func turn_base() -> void: # Final Fantasy AHH
	set_layer_volume(Stage.BASE, 1.0)
	set_layer_volume(Stage.WARM, 0.0)
	set_layer_volume(Stage.JOLLY, 0.0)

func turn_warm() -> void:
	set_layer_volume(Stage.BASE, 1.0)
	set_layer_volume(Stage.WARM, 1.0)
	set_layer_volume(Stage.JOLLY, 0.0)

func turn_jolly() -> void:
	set_layer_volume(Stage.BASE, 1.0)
	set_layer_volume(Stage.WARM, 1.0)
	set_layer_volume(Stage.JOLLY, 1.0)