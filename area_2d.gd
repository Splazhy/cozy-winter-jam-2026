extends Area2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func _on_area_entered(_area: Area2D):
	self.modulate = Color(0, 1, 0)

func _on_area_exited(_area: Area2D):
	self.modulate = Color(1, 1, 1)