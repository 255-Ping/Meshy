extends SceneTree
func _init():
	var scene = load("res://app/main.tscn")
	var inst = scene.instantiate()
	root.add_child(inst)
	await process_frame
	inst._generate_part()
	await process_frame
	inst._generate_part()
	await process_frame
	print("parts=", inst.asset.parts.size(), " nodes=", inst.viewport.part_nodes.size())
	inst._refresh_hierarchy()
	print("tree children=", inst.hierarchy_tree.get_root().get_child_count())
	quit()
