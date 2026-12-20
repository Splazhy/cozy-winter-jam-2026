class_name Mug extends Area2D

@onready var draggable: Draggable = $Draggable
var platform: MugPlatform

@onready var visuals: Node2D = $Visuals
@onready var sprite: MugSprite = %MugSprite

@export var decal := MugSprite.MugDecal.NONE:
	set(value):
		if value == decal:
			return
		decal = value
		(func(): sprite.decal = value).call_deferred()
@export var liquid_fill := 0.0:
	set(value):
		if value == liquid_fill:
			return
		liquid_fill = value
		(func(): sprite.liquid_fill = value).call_deferred()

func _ready() -> void:
	draggable.drag_ended.connect(_on_drag_ended)
	draggable.drag_started.connect(func(): sprite.adjust_z_order(false))
	draggable.drag_ended.connect(func(): sprite.adjust_z_order(true))

func _process(delta: float) -> void:
	var last_gpos = global_position
	if draggable.dragging:
		global_position = draggable.get_target_position()
	elif platform:
		global_position = platform.global_position
	
	var diff = global_position - last_gpos

	visuals.global_position = visuals.global_position - diff
	visuals.global_position = lerp(global_position, visuals.global_position, pow(0.0000001, delta))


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

func accept(ingredient: StringName) -> bool:
	print("accepted ingredient:", ingredient)
	return false
