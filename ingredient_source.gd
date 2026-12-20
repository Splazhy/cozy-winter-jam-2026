extends Area2D

@export var item_scene: PackedScene
@export var ingredient: StringName
@export var held_items_container: Node2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	input_event.connect(_on_input_event)
	collision_shape.shape.size = sprite.get_rect().size * sprite.scale
	self.mouse_entered.connect(func(): CursorSwitcher.append(Input.CURSOR_CAN_DROP, CursorSwitcher.CursorPrecedence.Hovering))
	self.mouse_exited.connect(func(): CursorSwitcher.pop(CursorSwitcher.CursorPrecedence.Hovering))

func _on_input_event(viewport: Viewport, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			var spoon: HeldIngredient = item_scene.instantiate()
			spoon.ingredient = self.ingredient
			spoon.global_position = get_global_mouse_position()
			held_items_container.add_child(spoon)
			Sfx.play("cocoa", 4)
			viewport.set_input_as_handled()
