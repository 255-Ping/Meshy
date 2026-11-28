extends Tree
class_name HierarchyTree

signal reparent_requested(child_index: int, new_parent_index: int)

func _get_drag_data(at_position: Vector2) -> Variant:
	var item := get_item_at_position(at_position)
	if item == null:
		return null
	if not item.has_meta("part_index"):
		return null
	var idx: int = item.get_meta("part_index")
	if idx < 0:
		return null
	var preview := Label.new()
	preview.text = "Part " + str(idx)
	set_drag_preview(preview)
	return idx

func _can_drop_data(at_position: Vector2, data: Variant) -> bool:
	if not (data is int):
		return false
	var item := get_item_at_position(at_position)
	if item == null:
		return false
	# Allow dropping on root (parent -1) or any part
	return true

func _drop_data(at_position: Vector2, data: Variant) -> void:
	if not (data is int):
		return
	var child_idx: int = data
	var item := get_item_at_position(at_position)
	var new_parent := -1
	if item != null and item.has_meta("part_index"):
		new_parent = item.get_meta("part_index")
	# Prevent self-parent
	if new_parent == child_idx:
		return
	emit_signal("reparent_requested", child_idx, new_parent)