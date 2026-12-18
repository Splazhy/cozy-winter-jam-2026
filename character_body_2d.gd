extends CharacterBody2D


var dragging = false
var click_radius = 32 # Size of the sprite.
@onready
var target_position = self.position

func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if (event.position - self.position).length() < click_radius:
			# Start dragging if the click is on the sprite.
			if not dragging and event.pressed:
				dragging = true
		# Stop dragging if the button is released.
		if dragging and not event.pressed:
			dragging = false
	

	if event is InputEventMouseMotion and dragging:
		# While dragging, move the sprite with the mouse.
		target_position = event.position

func _physics_process(delta: float) -> void:
	self.velocity = (target_position - self.position) / delta
	move_and_slide()
