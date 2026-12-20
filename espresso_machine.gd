class_name EspressoMachine extends Node2D

@onready var mug_platform: MugPlatform = $MugPlatform
@onready var pressure_gauge: PressureGauge = %PressureGauge
@onready var time_gauge: TimeGauge = %TimeGauge

@export var shot_time_max := 5.0
@export var good_duration_min := 2.5
@export var good_duration_max := 3.5
@export var lever_good_min := 0.4
@export var lever_good_max := 0.8

var pulling := false
var shot_time := 0.0

func clear():
	pulling = false
	shot_time = 0.0

func _can_pull() -> bool:
	var mug = mug_platform.occupant
	return mug and mug.filling == "none" and mug.can_accept("coffee")

func _start_pull():
	if not _can_pull():
		return
	clear()
	pulling = true
	mug_platform.occupant.draggable.enabled = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pressure_gauge.gauge_good_start = lever_good_min
	pressure_gauge.gauge_good_frac = lever_good_max - lever_good_min

	time_gauge.gauge_good_start = good_duration_min / shot_time_max
	time_gauge.gauge_good_frac = (good_duration_max - good_duration_min) / shot_time_max


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if pulling:
		shot_time += delta
