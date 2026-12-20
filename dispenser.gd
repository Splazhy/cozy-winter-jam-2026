class_name Dispenser extends Node2D

@export var ingredient: StringName
@onready var stream: Sprite2D = $Stream
@onready var mug_platform: MugPlatform = $MugPlatform
@onready var spigot_grabbable: Draggable = $Spigot/Draggable
var dispensing_to: Mug = null:
	set(value):
		dispensing_to = value
		if value == null:
			spigot_grabbable.hover_cursor = Input.CURSOR_FORBIDDEN
			spigot_grabbable.dragging_cursor = Input.CURSOR_FORBIDDEN
		else:
			spigot_grabbable.hover_cursor = Input.CURSOR_POINTING_HAND
			spigot_grabbable.dragging_cursor = Input.CURSOR_POINTING_HAND


func _ready() -> void:
	spigot_grabbable.drag_started.connect(dispense)
	spigot_grabbable.drag_ended.connect(end_dispensing)
	mug_platform.mug_placed.connect(func(mug: Mug): dispensing_to = mug)
	mug_platform.mug_removed.connect(func(_mug: Mug): dispensing_to = null)


func dispense():
	if mug_platform.occupant:
		dispensing_to = mug_platform.occupant
		stream.visible = true


func end_dispensing():
	if dispensing_to:
		dispensing_to.accept(ingredient)
		dispensing_to = null  # Kiwi: ???
		stream.visible = false
