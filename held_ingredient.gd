class_name HeldIngredient extends Area2D

@export var ingredient: StringName
@onready var draggable: Draggable = $Draggable
@onready var original_pos := global_position

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	draggable.drag_ended.connect(_on_drag_ended)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if draggable.dragging:
		global_position = draggable.get_target_position()
	else:
		global_position = lerp(original_pos, global_position, pow(0.0000001, delta))
		if global_position.distance_to(original_pos) < 1.0:
			queue_free()

func _on_drag_ended():
	var return_to_origin := true
	for v in get_overlapping_areas():
		if v.is_in_group("mug_opening"):
			if v.accept(self.ingredient):
				return_to_origin = false
			break
	if not return_to_origin:
		queue_free()
