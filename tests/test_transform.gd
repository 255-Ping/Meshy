extends SceneTree
func _init():
	var mesh = MeshyPrimitiveBuilders.plank(Vector3(1,0.1,0.3), 0.03)
	var m2 = MeshyMeshUtils.apply_transform(mesh, Transform3D(Basis().scaled(Vector3(-1,1,1)), Vector3.ZERO))
	print("mirror surfaces: ", m2.get_surface_count())
	var m3 = MeshyMeshUtils.apply_transform(mesh, Transform3D(Basis().scaled(Vector3(2,2,2)), Vector3.ZERO))
	print("scale surfaces: ", m3.get_surface_count())
	quit()