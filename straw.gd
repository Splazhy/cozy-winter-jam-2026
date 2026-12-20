class_name Straw extends Area2D

@onready var draggable: Draggable = $Draggable
@onready var sprite: Sprite2D = $Sprite2D
@onready var original_rot = rotation
@export var mug: Mug
@export var reversals_needed := 6

@export var min_swing_deg := 12.0:
	set(value):
		min_swing_deg = value
		min_swing = deg_to_rad(value)

var min_swing := deg_to_rad(min_swing_deg)

@export var enabled := true:
	set(value):
		enabled = value
		input_pickable = value and mug != null and mug.can_stir()
		visible = value

var _last_swing_max_rot: float
var _curr_swing_dir: int
var _reversals: int

func reset_swings():
	_last_swing_max_rot = original_rot
	_curr_swing_dir = sign(-original_rot)
	_reversals = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	draggable.drag_started.connect(_on_drag_started)
	# draggable.drag_ended.connect(_on_drag_ended)
	enabled = enabled
	mug.contents_changed.connect(func():
		input_pickable = enabled and mug.can_stir()
	)
	min_swing_deg = min_swing_deg

func _on_drag_started():
	if mug.can_stir():
		reset_swings()

# func _on_drag_ended():
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var last_rot := rotation
	if draggable.dragging:
		var dir := get_global_mouse_position() - global_position
		rotation = clampf(Vector2.UP.angle_to(dir), -absf(original_rot), absf(original_rot))

		var swing_target = _last_swing_max_rot + (min_swing * _curr_swing_dir)
		if 0 < (rotation - swing_target) * _curr_swing_dir:
			_last_swing_max_rot = rotation
			_curr_swing_dir = - _curr_swing_dir
			Sfx.play("clink")
			_reversals += 1
			print("stir reversal")
			if reversals_needed <= _reversals:
				print("stirred")
				mug.stir()
				_reversals = 0
		else:
			if (rotation - _last_swing_max_rot) * _curr_swing_dir < 0:
				_last_swing_max_rot = rotation
	else:
		rotation = original_rot

	var diff = rotation - last_rot
	sprite.rotation = sprite.rotation - diff
	sprite.rotation = lerpf(0.0, sprite.rotation, pow(1e-7, delta))


func adjust_z_order(fake_depth: bool):
	sprite.z_as_relative = fake_depth
	if fake_depth:
		sprite.z_index = -2
	else:
		sprite.z_index = 4