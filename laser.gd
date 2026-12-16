class_name Laser
extends Area2D

@export var speed := 2000.0

@onready var screen_notifier := $VisibleOnScreenNotifier2D


func _ready() -> void:
	self.area_entered.connect(func(_area: Area2D): queue_free()) # Destroys itself after hitting the pipe.
	screen_notifier.screen_exited.connect(func(): queue_free())  # Cleans itself after exiting the screen.


func _physics_process(delta: float) -> void:
	self.position.x += speed * delta
