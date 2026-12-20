class_name EspressoMachine extends Node2D

@onready var mug_platform: MugPlatform = $MugPlatform
@onready var pressure_gauge: PressureGauge = %PressureGauge
@onready var good_time_gauge: TimeGauge = %GoodTimeGauge
@onready var shot_time_gauge: TimeGauge = %ShotTimeGauge
@onready var gauges: Node2D = $Gauges
@onready var stream: Sprite2D = $Stream

@export var shot_time_max := 5.0
@export var good_duration_min := 2.5
@export var good_duration_max := 3.5
@export var lever_good_min := 0.4
@export var lever_good_max := 0.8

@onready var lever: Node2D = $Lever
@onready var rod: Sprite2D = $Lever/Rod
@onready var handle: Area2D = $Lever/Handle
@onready var handle_dragger: Draggable = $Lever/Handle/Draggable
@onready var top_y: float = handle.position.y
@onready var bottom_y: float = ($Lever/BottomMarker).position.y

var pulling := false
var pouring := false
var shot_time := 0.0
var good_time := 0.0

func clear():
	pulling = false
	shot_time = 0.0
	good_time = 0.0

func _can_pull() -> bool:
	var mug = mug_platform.occupant
	return mug and mug.filling == "none" and mug.can_accept("coffee")

func _start_pull():
	if not _can_pull() or pulling or pouring:
		return
	clear()
	pulling = true
	mug_platform.occupant.draggable.enabled = false
	_update_cursor()

func _finish_pull():
	if not pulling:
		return
	pulling = false
	var mug: Mug = mug_platform.occupant
	if good_time <= 0.0:
		mug.draggable.enabled = true
		_update_cursor()
		return
	mug.coffee_bad = not (good_duration_min <= good_time and good_time <= good_duration_max)
	mug.start_pour("coffee")
	pouring = true
	stream.visible = true
	_update_cursor()
	await mug.fill_finished
	pouring = false
	stream.visible = false
	_update_cursor()
	mug.accept("coffee")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pressure_gauge.gauge_good_start = lever_good_min
	pressure_gauge.gauge_good_frac = lever_good_max - lever_good_min

	good_time_gauge.gauge_good_start = good_duration_min / shot_time_max
	good_time_gauge.gauge_good_frac = (good_duration_max - good_duration_min) / shot_time_max

	gauges.modulate.a = 0.0
	good_time_gauge.modulate.a = 0.0

	handle_dragger.drag_started.connect(_start_pull)

	mug_platform.mug_placed.connect(func(mug: Mug):
		_update_cursor()
		mug.contents_changed.connect(_update_cursor)
	)
	mug_platform.mug_removed.connect(func(mug: Mug):
		_update_cursor()
		mug.contents_changed.disconnect(_update_cursor)
	)
	_update_cursor()

func lerp_handle_back(delta: float):
	handle.position.y = lerpf(top_y, handle.position.y, pow(0.000001, delta))

func lerp_gauge_opacities(delta: float):
	var t_gauges_a = 1.0 if pulling else 0.0
	var t_good_time_gauge_a = 1.0 if pulling and 0 < good_time else 0.0

	gauges.modulate.a = lerpf(t_gauges_a, gauges.modulate.a, pow(0.001, delta))
	good_time_gauge.modulate.a = lerpf(t_good_time_gauge_a, good_time_gauge.modulate.a, pow(0.001, delta))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if handle_dragger.dragging:
		var y := lever.to_local(handle_dragger.get_target_position()).y
		handle.position.y = clampf(y, top_y, bottom_y)
	else:
		lerp_handle_back(delta)
	
	rod.scale.y = handle.position.y / top_y

	var pull := inverse_lerp(top_y, bottom_y, handle.position.y)

	pressure_gauge.value = lerpf(pull, pressure_gauge.value, pow(0.05, delta))

	if pulling:
		shot_time += delta

		# yes, using lerped value is a feature
		if lever_good_min <= pressure_gauge.value and pressure_gauge.value <= lever_good_max:
			good_time += delta

		good_time_gauge.frac = good_time / shot_time_max
		shot_time_gauge.frac = shot_time / shot_time_max

		if shot_time_max <= shot_time or good_duration_max < good_time:
			_finish_pull()
	else:
		lerp_handle_back(delta)

	lerp_gauge_opacities(delta)

func _update_cursor():
	handle_dragger.enabled = mug_platform.occupant != null
	var cursor: Input.CursorShape
	if pouring:
		cursor = Input.CURSOR_BUSY
	elif pulling or _can_pull():
		cursor = Input.CURSOR_VSIZE
	else:
		cursor = Input.CURSOR_FORBIDDEN
	
	handle_dragger.hover_cursor = cursor
	handle_dragger.dragging_cursor = cursor
