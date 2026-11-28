extends SceneTree
func _init():
	var glb = OS.get_user_data_dir().path_join("test_exports/test.glb")
	var res = load(glb)
	print("loaded glb: ", res)
	var tres = OS.get_user_data_dir().path_join("test_exports/test.tres")
	var r2 = load(tres)
	print("loaded tres: ", r2, " type: ", typeof(r2))
	quit()
