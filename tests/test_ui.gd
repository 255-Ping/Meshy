extends SceneTree
func _init():
	var scene = load("res://app/main.tscn")
	var inst = scene.instantiate()
	root.add_child(inst)
	await process_frame
	inst._generate_part()
	await process_frame
	inst._add_part_to_asset()
	await process_frame
	var vp = inst.viewport
	print("part_nodes size: ", vp.part_nodes.size())
	print("hierarchy_tree: ", vp == null)
	# call refresh
	inst._refresh_hierarchy()
	print("tree root children: ", inst.hierarchy_tree.get_root().get_child_count() if inst.hierarchy_tree.get_root() else 0)
	# pick
	var center = vp.subviewport_container.size * 0.5
	var idx = vp._pick_part(center)
	print("picked: ", idx)
	# click
	var ev = InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	ev.position = center
	vp._on_gui_input(ev)
	print("selected_index after click: ", vp.selected_index)
	quit()
