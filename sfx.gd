extends Node

const SOUNDS := {
	&"grab" : [preload("res://grab.wav")],
	&"clink" : [preload("res://clink_1.wav"), preload("res://clink_2.wav")],
	&"sugar" : [preload("res://sugar.wav")],
	&"cocoa" : [preload("res://cocoa.wav")],
	&"teabag" : [preload("res://teabag.wav")],
	&"dispensing" : [preload("res://dispensing.wav")],
	&"place" : [preload("res://place_1.wav"), preload("res://place_2.wav"), preload("res://place_3.wav")],
	&"trash" : [preload("res://trash.wav")],
	&"stir" : [preload("res://stir_2.wav"), preload("res://stir_3.wav"), preload("res://stir_4.wav")],
	&"powder" : [preload("res://powder.wav")],
	&"correct" : [preload("res://correct.wav")],
	&"order" : [preload("res://order.wav")],
	&"lever" : [preload("res://lever.wav")],
	&"smack" : [preload("res://smack.wav")],
}

func play(sound: StringName, volume_db := 0.0, pitch_adjust := 0.11) -> void:
	var player := AudioStreamPlayer.new()
	player.stream = SOUNDS[sound].pick_random()
	player.bus = &"SFX"
	player.volume_db = volume_db
	player.pitch_scale = randf_range(1.0 - pitch_adjust, 1.0 + pitch_adjust)
	add_child(player)
	player.play()
	player.finished.connect(player.queue_free)