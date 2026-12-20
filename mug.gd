class_name Mug extends Area2D

static var last_hovered: Mug = null

@onready var draggable: Draggable = $Draggable
@onready var mug_sprite: MugSprite = $Visuals/MugSprite
@onready var visuals: Node2D = $Visuals
@onready var sprite: MugSprite = %MugSprite
@onready var straw: Straw = %Straw
@onready var teabag: Teabag = %Teabag
@onready var progressbar: ProgressBar = %ProgressBar

const TEA_STEEP_MIN_TIME := 20.0
const TEA_STEEP_MAX_TIME := 30.0

var platform: MugPlatform
var order: Order
var leave_pos = null

# "water" | "milk" | "none" | "coffee"
var filled: StringName = "none"
var filling: StringName = "none"
var milk_splashes := 0
var sugar := 0
var has_cocoa := false
var needs_stir := false
var has_stirstraw := false:
	set(value):
		has_stirstraw = value
		straw.enabled = value

var has_teabag := false:
	set(value):
		has_teabag = value
		teabag.enabled = value
var tea_steeped := false
var tea_bitter := false # requires tea_steeped == true
var tea_steep_time := 0.0
var coffee_bad := false

func clear():
	filled = "none"
	filling = "none"
	milk_splashes = 0
	sugar = 0
	has_cocoa = false
	needs_stir = false
	has_stirstraw = false
	has_teabag = false
	tea_steeped = false
	tea_bitter = false
	tea_steep_time = 0.0
	coffee_bad = false
	mug_sprite.clear()

signal fill_finished
signal contents_changed

@export var decal := MugSprite.MugDecal.NONE:
	set(value):
		if value == decal:
			return
		decal = value
		(func(): sprite.decal = value).call_deferred()
@export var liquid_fill := 0.0:
	set(value):
		if value == liquid_fill:
			return
		liquid_fill = value
		(func(): sprite.liquid_fill = value).call_deferred()

func _ready() -> void:
	draggable.drag_ended.connect(_on_drag_ended)
	draggable.drag_started.connect(func():
		sprite.adjust_z_order(false)
		straw.adjust_z_order(false)
		teabag.adjust_z_order(false)
		)
	draggable.drag_ended.connect(func():
		sprite.adjust_z_order(true)
		straw.adjust_z_order(true)
		teabag.adjust_z_order(true)
		)
	draggable.drag_started.connect(func():
		Sfx.play("grab", -4)
		)
	mouse_entered.connect(func(): Mug.last_hovered = self)
	tree_exited.connect(func():
		if Mug.last_hovered == self:
			Mug.last_hovered = null
	)

func _update_progress_bar():
	progressbar.visible = false
	progressbar.self_modulate = Color8(255, 255, 255)
	if _is_steeping_tea():
		if tea_steep_time < TEA_STEEP_MIN_TIME:
			progressbar.value = tea_steep_time / TEA_STEEP_MIN_TIME
			progressbar.visible = true
		elif tea_steep_time < TEA_STEEP_MAX_TIME:
			progressbar.value = (TEA_STEEP_MAX_TIME - tea_steep_time) / (TEA_STEEP_MAX_TIME - TEA_STEEP_MIN_TIME)
			progressbar.visible = true
			progressbar.self_modulate = Color8(0, 255, 0)
	elif tea_bitter:
		progressbar.visible = true
		progressbar.value = 0
		progressbar.self_modulate = Color8(255, 0, 0)


func _is_steeping_tea() -> bool:
	return has_teabag and filled == "water" and (filling == "none" or filling == "milk") and not tea_bitter

func _process(delta: float) -> void:
	if _is_steeping_tea():
		tea_steep_time += delta
		if TEA_STEEP_MIN_TIME < tea_steep_time and not tea_steeped:
			tea_steeped = true
			sprite.liquid = MugSprite.LiquidType.TEA
			contents_changed.emit()
		if TEA_STEEP_MAX_TIME < tea_steep_time and not tea_bitter:
			tea_bitter = true
			contents_changed.emit()

	_update_progress_bar()

	var last_gpos = global_position
	if draggable.dragging:
		global_position = draggable.get_target_position()
	elif leave_pos != null:
		global_position = leave_pos
	elif platform:
		global_position = platform.global_position
	
	var diff = global_position - last_gpos

	var vis_t_rot = 0.0
	var vis_t_off = Vector2.ZERO
	var drop_target = _pick_drop_target()
	if drop_target != null and drop_target.is_in_group("drain"):
		vis_t_rot = deg_to_rad(-60.0)
		# vis_t_off = Vector2(45, 10)
		var pivot = - draggable.grab_offset
		vis_t_off = pivot - pivot.rotated(vis_t_rot)

	visuals.rotation = lerp(vis_t_rot, visuals.rotation, pow(0.0000001, delta))

	var lerp_pow_base = 0.0000001 if not leave_pos else 0.0001
	visuals.global_position = visuals.global_position - diff
	visuals.global_position = lerp(global_position + vis_t_off, visuals.global_position, pow(lerp_pow_base, delta))


func _pick_drop_target() -> Area2D:
	var best_platform: MugPlatform = null
	var drain: Area2D = null

	for v in get_overlapping_areas():
		if v is MugPlatform:
			if v.can_accept(self):
				if best_platform:
					if v.global_position.distance_squared_to(global_position) < best_platform.global_position.distance_squared_to(global_position):
						best_platform = v
				else:
					best_platform = v
		elif v.is_in_group("drain"):
			drain = v

	if best_platform and drain:
		if drain.global_position.distance_squared_to(global_position) < best_platform.global_position.distance_squared_to(global_position):
			best_platform = null
		else:
			drain = null
	
	if best_platform:
		return best_platform
	return drain

func _on_drag_ended():
	Sfx.play("place")
	var drop_target = _pick_drop_target()
	if drop_target == null: return
	var best_platform: MugPlatform = drop_target if drop_target is MugPlatform else null
	var drain: Area2D = drop_target if drop_target.is_in_group("drain") else null

	if best_platform:
		if platform:
			platform.remove()
		best_platform.place(self)
	
	if drain:
		var was_not_empty = filled != "none" or sugar > 0 or has_cocoa or has_teabag or milk_splashes > 0
		if (was_not_empty):
			Sfx.play(&"trash")
		clear()
		contents_changed.emit()

func get_current_route() -> StringName:
	if has_cocoa:
		return "cocoa"
	if has_teabag or tea_steeped:
		return "tea"
	if filled == "coffee":
		return "coffee"
	if filled == "milk":
		return "milk"
	return "none"

func can_accept(ingredient: StringName) -> bool:
	match ingredient:
		"water":
			return filled == "none"
		"teabag":
			return get_current_route() == "none"
		"coffee":
			return get_current_route() == "none" and filled != "water"
		"cocoa":
			return get_current_route() == "none"
		"milk":
			return true
		"sugar":
			return true
		"stirstraw":
			return not has_stirstraw
		_:
			assert(false, "unknown ingredient")
			return false

func print_mug_state():
	print(
		" filled=", filled,
		" filling=", filling,
		" milk_splashes=", milk_splashes,
		" sugar=", sugar,
		" has_cocoa=", has_cocoa,
		" needs_stir=", needs_stir,
		" has_stirstraw=", has_stirstraw,
		" has_teabag=", has_teabag,
		" tea_steeped=", tea_steeped
	)

func status_text() -> String:
	var lines: PackedStringArray = []

	var order_text: String = "Order #" + str(order.id) + ": "
	if order.drink == "cocoa":
		order_text += "hot choco"
	else:
		order_text += order.drink

	if order.drink != "water":
		order_text += ", "
		order_text += str(order.sugar) if order.sugar else "no"
		order_text += " sugar"

	if order.milk_splash:
		order_text += ", +milk"
	lines.append(order_text)

	var mug_text_parts: PackedStringArray = []
	if filled != "none":
		if filled == "water":
			if has_cocoa:
				mug_text_parts.append("hot choco")
			elif tea_steeped:
				mug_text_parts.append("tea")
			else:
				mug_text_parts.append("water")
		else:
			mug_text_parts.append(filled)
	else:
		if has_cocoa:
			mug_text_parts.append("cocoa")
	if has_teabag:
		mug_text_parts.append("teabag")

	if sugar:
		mug_text_parts.append(str(sugar, " sugar"))
	if milk_splashes:
		mug_text_parts.append(str("+", milk_splashes, " milk"))
	
	var is_empty = mug_text_parts.size() == 0
	if is_empty:
		mug_text_parts.append("empty")

	lines.append("Mug: " + ", ".join(mug_text_parts))

	var blocker_states_parts: PackedStringArray = []
	if needs_stir:
		blocker_states_parts.append("Needs stirring")
	if order.sugar < sugar:
		blocker_states_parts.append("Too sweet")
	if tea_bitter:
		blocker_states_parts.append("Too bitter")
	if coffee_bad:
		blocker_states_parts.append("Bad shot")
	if not order.milk_splash and 0 < milk_splashes:
		blocker_states_parts.append("Too milky")
	if not drink_type_matches_order() and (get_current_route() != "none" or (order.drink == "coffee" and filled != "none")):
		blocker_states_parts.append("Wrong drink")
	if platform and platform.is_customer_slot and not matches_order() and not is_empty and blocker_states_parts.size() == 0:
		blocker_states_parts.append("Incomplete order")
	lines.append(", ".join(blocker_states_parts))

	var passer_status := ""
	if leave_pos != null:
		passer_status = "Good job!"
	elif matches_order():
		if platform and platform.is_customer_slot:
			passer_status = "Waiting for pickup..."
		else:
			passer_status = "Ready to serve"
	lines.append(passer_status)

	return "\n".join(lines)

func drink_type_matches_order() -> bool:
	return (get_current_route() == order.drink or (
		order.drink == "water" and get_current_route() == "none"
	)) and ((filled == "none" or filled == "coffee") if order.drink == "coffee" else true)

func matches_order() -> bool:
	if not drink_type_matches_order():
		return false
	if filled == "none" or needs_stir or has_teabag or tea_bitter or coffee_bad:
		return false
	if sugar != order.sugar:
		return false
	if (0 < milk_splashes) != order.milk_splash:
		return false
	
	return true

func milk_would_splash():
	return not (filled == "none" and get_current_route() == "none")

func fill_amt_for(ingredient: StringName) -> float:
	if not can_accept(ingredient):
		return 0

	if milk_would_splash() and ingredient == "milk":
		return 0.1
	else:
		return 1

# for dispensers
func start_pour(ingredient: StringName) -> float:
	if not can_accept(ingredient):
		return 0
	
	assert(ingredient == "milk" or ingredient == "water" or ingredient == "coffee")

	print("start pouring ingredient:", ingredient)
	print_mug_state()

	var fills := ingredient != "milk" or not milk_would_splash()
	var target_fill_level := 1.0 if filled != "none" or fills else 0.1

	if fills:
		match ingredient:
			"coffee":
				sprite.liquid = MugSprite.LiquidType.COFFEE
			"milk":
				sprite.liquid = MugSprite.LiquidType.MILK
			_:
				pass

	filling = ingredient
	draggable.enabled = false
	contents_changed.emit()
	var t := create_tween()
	t.tween_property(mug_sprite, "liquid_fill", target_fill_level, 1.0)
	t.tween_callback(_on_pour_finish)
	return fill_amt_for(ingredient)

func _on_pour_finish():
	assert(filling != "none")
	fill_finished.emit()

func stirrable_ingredient_types():
	var count = 0
	if filled != "none":
		count += 1
	if 0 < sugar:
		count += 1
	if has_cocoa:
		count += 1
	if filled != "milk" and 0 < milk_splashes:
		count += 1
	return count

func stirrable_ingredient_count():
	var count = 0
	if filled != "none":
		count += 1
	count += sugar
	if has_cocoa:
		count += 1
	count += milk_splashes
	return count

func accept(ingredient: StringName) -> bool:
	if not can_accept(ingredient):
		return false
	
	print("accepted ingredient:", ingredient)
	print_mug_state()

	if filling != "none" and (ingredient == "milk" or ingredient == "water" or ingredient == "coffee"):
		assert(filling == ingredient, "trying to accept incorrect fill-type ingredient while filling")
		filling = "none"
		draggable.enabled = true
	
	var ing_count_before = stirrable_ingredient_count()

	match ingredient:
		"milk":
			if not milk_would_splash():
				filled = "milk"
			else:
				milk_splashes += 1
		"water":
			filled = "water"
		"coffee":
			filled = "coffee"
		"cocoa":
			has_cocoa = true
			Sfx.play(&"powder")
		"sugar":
			sugar += 1
			Sfx.play(&"sugar", 10)
		"stirstraw":
			has_stirstraw = true
		"teabag":
			has_teabag = true
			Sfx.play(&"teabag")

	var ing_types_after = stirrable_ingredient_types()
	var ing_count_after = stirrable_ingredient_count()

	if ing_types_after <= 1:
		pass
	elif ing_count_before < ing_count_after:
		needs_stir = true

	print_mug_state()
	contents_changed.emit()
	return true

func can_stir() -> bool:
	return not has_teabag and filling == "none" and filled != "none"

func stir() -> bool:
	if not can_stir():
		return false
	if get_current_route() == "cocoa":
		sprite.liquid = MugSprite.LiquidType.COCOA
	needs_stir = false
	contents_changed.emit()
	return true

func can_remove_teabag() -> bool:
	return has_teabag and tea_steeped
func remove_teabag() -> bool:
	if not can_remove_teabag():
		return false
	has_teabag = false
	contents_changed.emit()
	return true

func leave(to: Vector2):
	leave_pos = to
	draggable.enabled = false
	var t := create_tween()
	t.tween_property(visuals, "modulate:a", 0.0, 0.3)
	t.tween_callback(func():
		platform.remove()
		queue_free()
	)
