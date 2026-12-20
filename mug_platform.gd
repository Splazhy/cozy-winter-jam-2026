class_name MugPlatform extends Area2D

signal mug_placed(mug: Mug)
signal mug_removed(mug: Mug)

var occupant: Mug = null
@export var is_customer_slot := false

# mug is nullable, specifying new mug
func can_accept(_mug: Mug) -> bool:
	return occupant == null

func place(mug: Mug) -> bool:
	if occupant == null:
		occupant = mug
		mug.platform = self
		occupant.tree_exiting.connect(_on_mug_tree_exiting)
		mug_placed.emit(mug)
		return true
	elif occupant == mug:
		return false
	else:
		return false

func remove() -> bool:
	if occupant != null:
		var old_occupant = occupant
		occupant.tree_exiting.disconnect(_on_mug_tree_exiting)
		occupant.platform = null
		occupant = null
		mug_removed.emit(old_occupant)
		return true
	return false

func _on_mug_tree_exiting():
	var old_occupant = occupant
	occupant = null
	mug_removed.emit(old_occupant)
