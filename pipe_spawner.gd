class_name PipeSpawner
extends Node2D


@export var spawn_rate := 2.0  # per second
@export var health_rates: Dictionary[int, int] = {
	1: 5,
	2: 25,
	3: 70,
}

@onready var PIPE: PackedScene = load("res://pipe.tscn")
@onready var _timer: float = spawn_rate
@onready var bottom: Marker2D = $Bottom

signal pipe_destroyed


func _physics_process(delta: float) -> void:
	_timer -= delta
	if _timer <= 0:
		spawn_pipe_random()
		_timer = 1 / spawn_rate


func spawn_pipe_random() -> void:
	var pipe: Pipe = PIPE.instantiate()
	pipe.tree_exited.connect(func(): pipe_destroyed.emit())
	pipe.position.x = self.position.x
	pipe.position.y = randf_range(self.position.y, bottom.position.y)
	pipe.health = _pick_random(health_rates)
	add_sibling(pipe)


func _pick_random(rates: Dictionary[int, int]) -> int:
	var total := 0.0
	for weight in rates.values():
		total += weight

	var roll := randf() * total
	var cumulative := 0.0
	for item in rates:
		cumulative += rates[item]
		if roll < cumulative:
			return item

	return rates.keys().back()  # fallback for floating-point edge cases
