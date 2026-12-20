class_name Dispenser extends Node2D

@export var ingredient: StringName
@onready var stream: Sprite2D = $Stream
@onready var stream_original_scale: Vector2 = stream.scale
@onready var mug_platform: MugPlatform = $MugPlatform
@onready var spigot_grabbable: Draggable = $Spigot/Draggable
@onready var spigot_sprite: AnimatedSprite2D = %SpigotSprite

var dispensing_to: Mug = null:
	set(value):
		dispensing_to = value
		if value == null:
			spigot_grabbable.hover_cursor = Input.CURSOR_FORBIDDEN
			spigot_grabbable.dragging_cursor = Input.CURSOR_FORBIDDEN
		else:
			spigot_grabbable.hover_cursor = Input.CURSOR_POINTING_HAND
			spigot_grabbable.dragging_cursor = Input.CURSOR_POINTING_HAND
var running := false

func _ready() -> void:
	spigot_sprite.play("close")
	spigot_grabbable.drag_started.connect(dispense)
	mug_platform.mug_placed.connect(func(mug: Mug): dispensing_to = mug)
	mug_platform.mug_removed.connect(func(_mug: Mug): dispensing_to = null)


func dispense():
	if mug_platform.occupant and not dispensing_to and mug_platform.occupant.can_accept(ingredient):
		var fill_strength = mug_platform.occupant.start_pour(ingredient)
		dispensing_to = mug_platform.occupant
		stream.visible = true
		stream.scale.x = fill_strength * stream_original_scale.x
		spigot_sprite.play("open")
		await dispensing_to.fill_finished
		end_dispensing()


func end_dispensing():
	if dispensing_to:
		spigot_sprite.play("close")
		dispensing_to.accept(ingredient)
		dispensing_to = null  # Kiwi: ???
		stream.visible = false
