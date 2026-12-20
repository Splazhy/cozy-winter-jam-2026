class_name HeldIngredient extends Area2D

@export var ingredient: StringName
@onready var draggable: Draggable = $Draggable
@onready var collision: CollisionShape2D = $CollisionShape
@onready var sprite: AnimatedSprite2D = $Sprite2D
@onready var original_pos := global_position

var acceptable = true

const SHAPES: Dictionary[StringName, Vector2] = {
	"stirstraw": Vector2(4, 102),
	"cocoa": Vector2(18, 18),
	"sugar": Vector2(10, 65),
	"teabag": Vector2(34, 38),
	"used_teabag": Vector2(19, 91),
}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	draggable.drag_ended.connect(_on_drag_ended)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if draggable.dragging:
		global_position = draggable.get_target_position()
		sprite.play(ingredient)
		collision.shape.size = SHAPES[ingredient]
	else:
		global_position = lerp(original_pos, global_position, pow(1e-7, delta))
		if global_position.distance_to(original_pos) < 1.0:
			queue_free()

func _on_drag_ended():
	var return_to_origin := true
	for v in get_overlapping_areas():
		if v.is_in_group("mug_opening"):
			if acceptable and v.accept(self.ingredient):
				return_to_origin = false
			break
	if not return_to_origin:
		queue_free()
	else:
		var t := create_tween()
		t.tween_property(self, "modulate:a", 0.0, 0.3)
		t.tween_callback(func():
			queue_free()
		)
