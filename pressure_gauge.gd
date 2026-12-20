class_name PressureGauge extends Node2D

@onready var bg: TextureProgressBar = $Bg
@onready var green: TextureProgressBar = $Green
@onready var needle: Node2D = $Needle

@export var gauge_size_deg := 260.0:
	set(v):
		gauge_size_deg = v
		update_angles()
@export var gauge_good_start := 0.25:
	set(v):
		gauge_good_start = v
		update_angles()
@export var gauge_good_frac := 0.25:
	set(v):
		gauge_good_frac = v
		update_angles()
@export var value := 0.0:
	set(v):
		value = v
		update_needle()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	update_angles()

func update_angles():
	bg.radial_initial_angle = 360.0 - (gauge_size_deg / 2.0)
	bg.radial_fill_degrees = gauge_size_deg
	green.radial_initial_angle = fposmod(bg.radial_initial_angle + gauge_size_deg * gauge_good_start, 360.0)
	green.radial_fill_degrees = gauge_size_deg * gauge_good_frac
	print("pgauge: bg.radial_initial_angle=", bg.radial_initial_angle)
	print("pgauge: bg.radial_fill_degrees=", bg.radial_fill_degrees)
	print("pgauge: green.radial_initial_angle=", green.radial_initial_angle)
	print("pgauge: green.radial_fill_degrees=", green.radial_fill_degrees)
	update_needle()

func update_needle():
	needle.rotation = deg_to_rad(fposmod(bg.radial_initial_angle + gauge_size_deg * value, 360.0))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
