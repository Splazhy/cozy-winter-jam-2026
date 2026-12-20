extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var viewport = get_viewport()
	viewport.physics_object_picking_sort = true
	viewport.physics_object_picking_first_only = true
	$CustManager.customer_picked_up.connect($BackgroundMusic.on_customer_picked_up)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
