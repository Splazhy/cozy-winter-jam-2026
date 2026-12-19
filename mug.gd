extends CharacterBody2D

@onready var draggable: Draggable = $Draggable

func _physics_process(delta: float) -> void:
	if draggable.dragging:
		self.velocity = (draggable.get_target_position() - self.global_position) / delta
		move_and_slide()
