extends Node

@export var mug_scene: PackedScene
@export var mugs_container: Node2D
@export var cust_slot: MugPlatform
@export var max_mugs = 3
@export var creation_period = 10.0
@onready var customer_mug_pos: Marker2D = $CustomerMugPos
var acc = 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	acc += delta
	if creation_period < acc:
		acc -= creation_period
		request_mug()

func request_mug() -> bool:
	if max_mugs <= mugs_container.get_child_count():
		return false

	if not cust_slot.can_accept(null):
		return false
	var mug: Mug = mug_scene.instantiate()
	mug.decal = MugSprite.MugDecal.values().pick_random()
	mug.order = Order.new_random()
	mugs_container.add_child(mug)
	mug.global_position = customer_mug_pos.global_position
	assert(cust_slot.place(mug))

	return true
