class_name Dispenser extends Node2D

@export var ingredient: StringName
@onready var stream: Sprite2D = $Stream
@onready var stream_original_scale: Vector2 = stream.scale
@onready var mug_platform: MugPlatform = $MugPlatform
@onready var spigot_grabbable: Draggable = $Spigot/Draggable
@onready var spigot_sprite: AnimatedSprite2D = %SpigotSprite
var dispensing_to: Mug = null
var running := false

func _ready() -> void:
	spigot_sprite.play("close")
	spigot_grabbable.drag_started.connect(dispense)
	mug_platform.mug_placed.connect(func(mug: Mug):
		_update_cursor()
		mug.contents_changed.connect(_on_mug_contents_changed)
	)
	mug_platform.mug_removed.connect(func(mug: Mug):
		_update_cursor()
		mug.contents_changed.disconnect(_on_mug_contents_changed)
	)
	_update_cursor()

func _on_mug_contents_changed():
	_update_cursor()

func _update_cursor():
	spigot_grabbable.enabled = mug_platform.occupant != null

	if mug_platform.occupant and not dispensing_to and mug_platform.occupant.can_accept(ingredient):
		spigot_grabbable.hover_cursor = Input.CURSOR_POINTING_HAND
		spigot_grabbable.dragging_cursor = Input.CURSOR_POINTING_HAND
	elif dispensing_to:
		spigot_grabbable.hover_cursor = Input.CURSOR_BUSY
		spigot_grabbable.dragging_cursor = Input.CURSOR_BUSY
	else:
		spigot_grabbable.hover_cursor = Input.CURSOR_FORBIDDEN
		spigot_grabbable.dragging_cursor = Input.CURSOR_FORBIDDEN

func dispense():
	if mug_platform.occupant and not dispensing_to and mug_platform.occupant.can_accept(ingredient):
		var fill_strength = mug_platform.occupant.start_pour(ingredient)
		dispensing_to = mug_platform.occupant
		stream.visible = true
		stream.scale.x = fill_strength * (0.25 if stream_original_scale.x < 0.5 else 1.0)
		spigot_sprite.play("open")
		Sfx.play(&"dispensing")
		_update_cursor()
		await dispensing_to.fill_finished
		end_dispensing()


func end_dispensing():
	if dispensing_to:
		spigot_sprite.play("close")
		dispensing_to.accept(ingredient)
		dispensing_to = null
		stream.visible = false
		_update_cursor()
