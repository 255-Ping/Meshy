extends SceneTree
func _init():
	var scene = load("res://app/main.tscn")
	var inst = scene.instantiate()
	root.add_child(inst)
	await process_frame
	await process_frame
	print("start_menu: ", inst.start_menu != null)
	if inst.start_menu:
		print("recent files: ", inst.start_menu.recent_files.size())
	quit()
