class_name Pipe
extends Area2D

const HEALTH_COLORS: Array[Color] = [
	Color.RED,
	Color.YELLOW,
	Color.GREEN
]

@export var speed = 500.0
@export var health = 3:
	set(value):
		health = value
		if health <= 0:
			queue_free()
		else:
			var idx = min(health, len(HEALTH_COLORS)) - 1
			$Sprite2D.modulate = HEALTH_COLORS[idx]


func _ready() -> void:
	self.area_entered.connect(func(_area: Area2D): health -= 1)


func _physics_process(delta: float) -> void:
	self.position.x -= speed * delta
