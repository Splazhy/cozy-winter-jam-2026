class_name CursorSwitcherClass extends Node

# First = Greater precedence
enum CursorPrecedence {
	Dragging,
	Hovering,
}

var _active: Array[bool]
var _cursor: Array[Input.CursorShape]

func _ready() -> void:
	_active.resize(len(CursorPrecedence))
	_cursor.resize(len(CursorPrecedence))

func _process(_delta: float) -> void:
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	for i in range(0, len(CursorPrecedence)):
		if _active[i]:
			Input.set_default_cursor_shape(_cursor[i])
			break

func append(cursor: Input.CursorShape, precedence: CursorPrecedence) -> void:
	_active[precedence] = true
	_cursor[precedence] = cursor

func pop(precedence: CursorPrecedence) -> void:
	_active[precedence] = false
