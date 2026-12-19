extends Node

@export var mug_scene: PackedScene
@export var mugs_container: Node2D
@export var cust_slot: MugPlatform
@export var max_mugs = 3
@export var creation_period = 10
var acc = 0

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

	var mug = mug_scene.instantiate()
	if not cust_slot.place(mug):
		mug.queue_free()
		return false
	mugs_container.add_child(mug)
	mug.global_position = cust_slot.global_position

	return true
