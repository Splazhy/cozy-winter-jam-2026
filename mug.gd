class_name Mug extends Area2D

@onready var draggable: Draggable = $Draggable
var platform: MugPlatform

@onready var target_position: Vector2 = global_position

func _ready() -> void:
	draggable.drag_ended.connect(_on_drag_ended)

func _process(delta: float) -> void:
	if draggable.dragging:
		target_position = draggable.get_target_position()
	elif platform:
		target_position = platform.global_position
	
	global_position = lerp(target_position, global_position, pow(0.0000001, delta))


func _on_drag_ended():
	var best_platform: MugPlatform = null
	for v in get_overlapping_areas():
		if v is MugPlatform:
			if v.can_accept(self):
				if best_platform:
					if v.global_position.distance_squared_to(global_position) < best_platform.global_position.distance_squared_to(global_position):
						best_platform = v
				else:
					best_platform = v

	if best_platform:
		if platform:
			platform.remove()
		best_platform.place(self)
