class_name Dispenser extends Node2D

@export var ingredient: StringName
@onready var stream: Sprite2D = $Stream
@onready var mug_platform: MugPlatform = $MugPlatform
@onready var spigot_grabbable: Draggable = $Spigot/Draggable
var dispensing_to: Mug = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	spigot_grabbable.drag_started.connect(dispense)
	spigot_grabbable.drag_ended.connect(end_dispensing)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func dispense():
	if mug_platform.occupant:
		dispensing_to = mug_platform.occupant
		stream.visible = true

func end_dispensing():
	if dispensing_to:
		dispensing_to.accept(ingredient)
		dispensing_to = null
		stream.visible = false