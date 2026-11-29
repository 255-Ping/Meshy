extends SceneTree
func _init():
	var scene = load("res://app/main.tscn")
	var inst = scene.instantiate()
	root.add_child(inst)
	await process_frame
	await process_frame
	print("recent_files in main: ", inst.recent_files)
	print("start_menu recent: ", inst.start_menu.recent_files if inst.start_menu else "none")
	if inst.start_menu and inst.start_menu.recent_list:
		print("list count: ", inst.start_menu.recent_list.item_count)
	quit()
