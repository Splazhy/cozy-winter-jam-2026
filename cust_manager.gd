extends Node

signal customer_picked_up(total: int)

var picked_up_count := 0

@export var mug_scene: PackedScene
@export var mugs_container: Node2D
@export var cust_slot: MugPlatform
@export var max_mugs := 3
@export var creation_time := 5.0
@export var creation_time_radius := 2.5
@export var pickup_time := 2.0
@export var pickup_time_radius := 1.0

@onready var customer_mug_pos: Marker2D = $CustomerMugPos
var acc := 0.0
var next_acc := 0.0
var next_order_number := 1
static var rng := RandomNumberGenerator.new()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	cust_slot.mug_placed.connect(func(_mug): reset_timer())
	cust_slot.mug_removed.connect(func(_mug): reset_timer())

	reset_timer()

func reset_timer():
	acc = 0.0
	if not cust_slot.occupant:
		next_acc = rng.randf_range(creation_time - creation_time_radius, creation_time + creation_time_radius)
	else:
		next_acc = rng.randf_range(pickup_time - pickup_time_radius, pickup_time + pickup_time_radius)
	print("timer resetted ", next_acc)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	acc += delta
	if next_acc < acc:
		print("timer acted ", acc)

		if not cust_slot.occupant:
			request_mug()
		else:
			request_pickup()
		reset_timer()

func request_mug() -> bool:
	if max_mugs <= mugs_container.get_child_count():
		return false

	if not cust_slot.can_accept(null):
		return false
	var mug: Mug = mug_scene.instantiate()
	mug.decal = MugSprite.MugDecal.values().pick_random()
	mug.order = Order.new_random()
	mug.order.id = next_order_number
	next_order_number += 1
	mugs_container.add_child(mug)
	mug.global_position = customer_mug_pos.global_position
	var place_res = cust_slot.place(mug)
	assert(place_res)

	Sfx.play("order")
	return true

func request_pickup() -> bool:
	if not cust_slot.occupant:
		return false
	
	if not cust_slot.occupant.matches_order():
		return false
	
	if cust_slot.occupant.draggable.dragging:
		return false
	
	cust_slot.occupant.leave(customer_mug_pos.global_position)
	Sfx.play("correct", 5)
	picked_up_count += 1
	customer_picked_up.emit(picked_up_count)
	return true