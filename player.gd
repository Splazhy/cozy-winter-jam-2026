class_name Player
extends Area2D

@export var flap_force := 25.0
@export var down_force := 100.0  # gravity

@onready var LASER: PackedScene = load("res://laser.tscn")

signal died()

var velocity := Vector2(0, 0)  # Area2D doesn't have velocity attribute


func _ready() -> void:
	self.area_entered.connect(func(_area: Area2D): died.emit())
	$VisibleOnScreenNotifier2D.screen_exited.connect(func(): died.emit())


func _physics_process(dt: float) -> void:
	if Input.is_action_just_pressed("ui_accept"):
		self.velocity.y = -flap_force
		shoot_laser()
	self.velocity.y += down_force * dt
	self.position += self.velocity


func shoot_laser() -> void:
	var laser: Laser = LASER.instantiate()
	laser.position = self.position
	add_sibling(laser)
