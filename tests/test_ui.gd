extends SceneTree
func _init():
	var scene = load("res://app/main.tscn")
	var inst = scene.instantiate()
	root.add_child(inst)
	await process_frame
	await process_frame
	await process_frame
	var tabs = inst.find_children("*", "TabContainer", true, false)
	for t in tabs:
		print("tab size=", t.size)
	quit()
