extends Area2D

@export var item_scene: PackedScene
@export var ingredient: StringName
@export var held_items_container: Node2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	self.connect("input_event", self.input_event)

func input_event(viewport: Viewport, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			var spoon = item_scene.instantiate()
			spoon.ingredient = self.ingredient
			spoon.global_position = get_global_mouse_position()
			held_items_container.add_child(spoon)
			viewport.set_input_as_handled()