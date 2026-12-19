extends CharacterBody2D


var dragging = false
@onready
var target_position = self.global_position


func _ready() -> void:
	self.connect("input_event", self.input_event)

func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if dragging and not event.pressed:
			dragging = false

	if event is InputEventMouseMotion and dragging:
		# While dragging, move the sprite with the mouse.
		target_position = get_global_mouse_position()

func _physics_process(delta: float) -> void:
	self.velocity = (target_position - self.global_position) / delta
	move_and_slide()

func input_event(viewport: Viewport, event: InputEvent, _shape_idx: int) -> void:
	if event.is_pressed():
		dragging = true
		viewport.set_input_as_handled()