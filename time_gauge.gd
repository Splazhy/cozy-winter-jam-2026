class_name TimeGauge extends ProgressBar

@onready var green: ColorRect = $Green

@export var gauge_good_start := 0.25:
	set(v):
		gauge_good_start = v
		update_zone()
@export var gauge_good_frac := 0.25:
	set(v):
		gauge_good_frac = v
		update_zone()
@export var frac := 0.0:
	set(v):
		frac = v
		update_value()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
func update_zone():
	green.anchor_left = gauge_good_start
	green.anchor_right = (gauge_good_start + gauge_good_frac)
	green.anchor_top = 0.0
	green.anchor_bottom = 1.0
	green.offset_left = 0
	green.offset_right = 0
	green.offset_top = 0
	green.offset_bottom = 0

func update_value():
	value = frac
