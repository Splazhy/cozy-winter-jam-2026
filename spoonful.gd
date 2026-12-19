extends Area2D

@export var ingredient: StringName
var held := true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if held:
		global_position = get_global_mouse_position()

func _input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and held and not event.pressed:
			held = false
			for v in get_overlapping_areas():
				if v.is_in_group("mug_opening"):
					v.accept(self.ingredient)
					break
			queue_free()