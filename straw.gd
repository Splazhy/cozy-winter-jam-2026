class_name Straw extends Area2D

@onready var draggable: Draggable = $Draggable
@onready var sprite: Sprite2D = $Sprite2D
@onready var original_rot = rotation
@export var reversals_needed := 6
@export var min_swing_deg := 12

@export var enabled := true:
	set(value):
		enabled = value
		input_pickable = value
		visible = value

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# draggable.drag_started.connect(_on_drag_started)
	# draggable.drag_ended.connect(_on_drag_ended)
	enabled = enabled

# func _on_drag_started():

# func _on_drag_ended():
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var last_rot := rotation
	if draggable.dragging:
		var dir := get_global_mouse_position() - global_position
		rotation = clampf(Vector2.UP.angle_to(dir), -absf(original_rot), abs(original_rot))

	else:
		rotation = original_rot

	var diff = rotation - last_rot
	sprite.rotation = sprite.rotation - diff
	sprite.rotation = lerpf(0.0, sprite.rotation, pow(0.0000001, delta))


	pass


func adjust_z_order(fake_depth: bool):
	sprite.z_as_relative = fake_depth
	if fake_depth:
		sprite.z_index = -2
	else:
		sprite.z_index = 4