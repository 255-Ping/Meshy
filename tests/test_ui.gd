extends SceneTree
func _init():
	var mesh = MeshyPrimitiveBuilders.plank(Vector3(1.0, 0.12, 0.3), 0.03)
	var arrays = mesh.surface_get_arrays(0)
	var verts = arrays[Mesh.ARRAY_VERTEX]
	var idx = arrays[Mesh.ARRAY_INDEX]
	print("verts=", verts.size(), " idx=", idx.size())
	# check winding
	var bad = 0
	var i = 0
	while i + 2 < idx.size():
		var a = verts[idx[i]]
		var b = verts[idx[i+1]]
		var c = verts[idx[i+2]]
		var n = (b-a).cross(c-a)
		var cen = (a+b+c)/3.0
		if n.dot(cen) < 0:
			bad += 1
		i += 3
	print("bad winding tris:", bad, " total:", idx.size()/3)
	quit()
