extends Node


var score := 0:
	set(value):
		score = value
		var score_text = "Score: %d" % [score]
		%Score.text = score_text
		%ScoreActive.text = score_text


func _ready() -> void:
	%Player.died.connect(func(): gameover())
	%Restart.pressed.connect(func(): restart())
	%PipeSpawner.pipe_destroyed.connect(func(): score += 1)


func gameover() -> void:
	get_tree().paused = true
	$Gameover.visible = true
	$ScoreActive.visible = false


func restart() -> void:
	get_tree().paused = false  # reload doesn't unpause the scene tree.
	get_tree().reload_current_scene()
