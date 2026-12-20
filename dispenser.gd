class_name Dispenser extends Node2D

@export var ingredient: StringName
@onready var stream: Sprite2D = $Stream
@onready var stream_original_scale: Vector2 = stream.scale
@onready var mug_platform: MugPlatform = $MugPlatform
@onready var spigot_grabbable: Draggable = $Spigot/Draggable
var dispensing_to: Mug = null
var running := false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	spigot_grabbable.drag_started.connect(dispense)
	# spigot_grabbable.drag_ended.connect(end_dispensing)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func dispense():
	if mug_platform.occupant and not dispensing_to and mug_platform.occupant.can_accept(ingredient):
		var fill_strength = mug_platform.occupant.start_pour(ingredient)
		dispensing_to = mug_platform.occupant
		stream.visible = true
		stream.scale.x = fill_strength * stream_original_scale.x
		await dispensing_to.fill_finished
		end_dispensing()

func end_dispensing():
	if dispensing_to:
		dispensing_to.accept(ingredient)
		dispensing_to = null
		stream.visible = false