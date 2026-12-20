class_name Draggable extends Node

static var current: Draggable

signal drag_started
signal drag_ended

@export var start_held := false
@export var hover_cursor := Input.CURSOR_CAN_DROP
@export var dragging_cursor := Input.CURSOR_DRAG

var dragging := false
var grab_offset := Vector2.ZERO
@export var enabled := true

@onready var parent: CollisionObject2D = get_parent()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	parent.input_event.connect(_on_input_event)
	parent.mouse_entered.connect(func():
		if enabled:
			CursorSwitcher.append(hover_cursor, CursorSwitcher.CursorPrecedence.Hovering)
	)
	parent.mouse_exited.connect(func(): CursorSwitcher.pop(CursorSwitcher.CursorPrecedence.Hovering))

	if start_held:
		assert(enabled)
		grab_offset = parent.global_position - parent.get_global_mouse_position()
		dragging = true
		current = self

func _on_input_event(viewport: Viewport, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if enabled and event.button_index == MOUSE_BUTTON_LEFT and event.pressed and not current:
			dragging = true
			grab_offset = parent.global_position - parent.get_global_mouse_position()
			current = self
			viewport.set_input_as_handled()
			CursorSwitcher.append(dragging_cursor, CursorSwitcher.CursorPrecedence.Dragging)
			drag_started.emit()

func _input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and not event.pressed and dragging:
			dragging = false
			current = null
			CursorSwitcher.pop(CursorSwitcher.CursorPrecedence.Dragging)
			drag_ended.emit()

func get_target_position() -> Vector2:
	return parent.get_global_mouse_position() + grab_offset

func _exit_tree() -> void:
	if current == self:
		current = null
