extends Area2D

@onready var draggable: Draggable = $Draggable

func _process(_delta: float) -> void:
	if draggable.dragging:
		global_position = draggable.get_target_position()