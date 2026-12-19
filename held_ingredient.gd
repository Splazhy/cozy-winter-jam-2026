extends Area2D

@export var ingredient: StringName
@onready var draggable: Draggable = $Draggable

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	draggable.drag_ended.connect(_on_drag_ended)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if draggable.dragging:
		global_position = draggable.get_target_position()

func _on_drag_ended():
	for v in get_overlapping_areas():
		if v.is_in_group("mug_opening"):
			v.accept(self.ingredient)
			break
	queue_free()
