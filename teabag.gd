class_name Teabag extends Area2D

@export var mug: Mug
@onready var grabbable: Draggable = $Draggable
@onready var sprite: Sprite2D = $Sprite2D
@onready var sprite_orig_pos := sprite.position
@export var item_scene: PackedScene
@onready var held_items_container: Node2D = get_tree().get_first_node_in_group("held_items")
@onready var drain: Area2D = get_tree().get_first_node_in_group("drain")
@onready var disposal_marker: Marker2D = get_tree().get_first_node_in_group("disposal_marker")

var mouse_start_pos := Vector2.ZERO
@export var drag_threshold := 100.0

@export var enabled := true:
	set(value):
		enabled = value
		input_pickable = value and mug != null and mug.can_remove_teabag()
		visible = value

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	enabled = enabled
	grabbable.drag_started.connect(func(): mouse_start_pos = get_global_mouse_position())
	mug.contents_changed.connect(func():
		input_pickable = enabled and mug.can_remove_teabag()
	)
	sprite_orig_pos = sprite.position

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var sprite_t_pos = sprite_orig_pos
	if grabbable.dragging:
		var drag_distance_up = - (get_global_mouse_position().y - mouse_start_pos.y)
		sprite_t_pos.y -= maxf(0.0, drag_distance_up)
		if drag_threshold < drag_distance_up and mug.remove_teabag():
			var held: HeldIngredient = item_scene.instantiate()
			held.ingredient = "used_teabag"
			held.acceptable = false
			held.global_position = get_global_mouse_position() + Vector2(0, 35)
			held_items_container.add_child(held)
			held.original_pos = disposal_marker.global_position - Vector2(0, 45)

	sprite.position = lerp(sprite_t_pos, sprite.position, pow(0.00001, delta))


func adjust_z_order(fake_depth: bool):
	sprite.z_as_relative = fake_depth
	if fake_depth:
		sprite.z_index = 0
	else:
		sprite.z_index = 6
