extends Area2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	self.connect("body_entered", self.body_entered)
	self.connect("body_exited", self.body_exited)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func body_entered(_body):
	self.modulate = Color(0, 1, 0)

func body_exited(_body):
	self.modulate = Color(1, 1, 1)