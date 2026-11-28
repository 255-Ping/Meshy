# Mesh utilities: normal recalculation, UV helpers, mesh combination.

class_name MeshyMeshUtils
extends RefCounted

static func get_surface_arrays(mesh: ArrayMesh, surface: int = 0) -> Array:
	if mesh == null or mesh.get_surface_count() == 0:
		return []
	return mesh.surface_get_arrays(surface)

static func recalculate_normals(mesh: ArrayMesh, smooth: bool = true) -> ArrayMesh:
	if mesh == null:
		return null
	var out := ArrayMesh.new()
	for s in range(mesh.get_surface_count()):
		var arrays: Array = mesh.surface_get_arrays(s)
		var verts_raw = arrays[Mesh.ARRAY_VERTEX]
		var verts: PackedVector3Array = verts_raw if verts_raw is PackedVector3Array else PackedVector3Array()
		var idx_raw = arrays[Mesh.ARRAY_INDEX]
		var idx: PackedInt32Array = idx_raw if idx_raw is PackedInt32Array else PackedInt32Array()
		var uvs_raw = arrays[Mesh.ARRAY_TEX_UV]
		var uvs: PackedVector2Array = uvs_raw if uvs_raw is PackedVector2Array else PackedVector2Array()
		var cols: Variant = arrays[Mesh.ARRAY_COLOR]
		if verts.is_empty():
			continue
		# Build triangle list
		var triangles: Array = []
		if idx.is_empty():
			var n := verts.size()
			var i := 0
			while i + 2 < n:
				triangles.append([i, i + 1, i + 2])
				i += 3
		else:
			var i := 0
			while i + 2 < idx.size():
				triangles.append([idx[i], idx[i + 1], idx[i + 2]])
				i += 3
		# Compute face normals
		var face_normals: Array = []
		for tri in triangles:
			var a: Vector3 = verts[tri[0]]
			var b: Vector3 = verts[tri[1]]
			var c: Vector3 = verts[tri[2]]
			var nrm := (b - a).cross(c - a)
			if nrm.length() < 1e-8:
				nrm = Vector3.UP
			else:
				nrm = nrm.normalized()
			face_normals.append(nrm)
		var new_verts := PackedVector3Array()
		var new_norms := PackedVector3Array()
		var new_uvs := PackedVector2Array()
		var new_idx := PackedInt32Array()
		if smooth:
			# Weld by position
			var pos_to_i: Dictionary = {}
			var accum: Array = []  # Array of Vector3
			var uv_arr: Array = []
			# First pass: collect unique vertices
			for vi in range(verts.size()):
				var key := str(verts[vi])
				if not pos_to_i.has(key):
					pos_to_i[key] = new_verts.size()
					new_verts.append(verts[vi])
					accum.append(Vector3.ZERO)
					if vi < uvs.size():
						uv_arr.append(uvs[vi])
					else:
						uv_arr.append(Vector2.ZERO)
				# accumulate normal per triangle later
			# accumulate
			for ti in range(triangles.size()):
				var tri = triangles[ti]
				var fn: Vector3 = face_normals[ti]
				for k in range(3):
					var vi = tri[k]
					var key := str(verts[vi])
					var ni = pos_to_i[key]
					accum[ni] += fn
			for ni in range(new_verts.size()):
				var nrm: Vector3 = accum[ni]
				if nrm.length() < 1e-8:
					nrm = Vector3.UP
				else:
					nrm = nrm.normalized()
				new_norms.append(nrm)
				new_uvs.append(uv_arr[ni])
			# indices
			for tri in triangles:
				for k in range(3):
					var vi = tri[k]
					var key := str(verts[vi])
					new_idx.append(pos_to_i[key])
		else:
			# Flat: duplicate per triangle vertex
			for ti in range(triangles.size()):
				var tri = triangles[ti]
				var fn: Vector3 = face_normals[ti]
				for k in range(3):
					var vi = tri[k]
					new_verts.append(verts[vi])
					new_norms.append(fn)
					if vi < uvs.size():
						new_uvs.append(uvs[vi])
					else:
						new_uvs.append(Vector2.ZERO)
					new_idx.append(new_verts.size() - 1)
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = new_verts
		arr[Mesh.ARRAY_NORMAL] = new_norms
		if not new_uvs.is_empty():
			arr[Mesh.ARRAY_TEX_UV] = new_uvs
		if cols != null and (cols is PackedColorArray) and cols.size() == verts.size():
			# skip color remap for simplicity
			pass
		arr[Mesh.ARRAY_INDEX] = new_idx
		var fmt := ArrayMesh.ARRAY_FORMAT_VERTEX | ArrayMesh.ARRAY_FORMAT_NORMAL
		if not new_uvs.is_empty():
			fmt |= ArrayMesh.ARRAY_FORMAT_TEX_UV
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, fmt)
		# copy material if present
		var mat = mesh.surface_get_material(s)
		if mat:
			out.surface_set_material(out.get_surface_count() - 1, mat)
	return out

static func combine_parts(parts: Array) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p in parts:
		var mesh: ArrayMesh = null
		var xf := Transform3D.IDENTITY
		if p is MeshyPartData:
			mesh = p.mesh
			xf = p.transform
		elif p is Dictionary:
			mesh = p.get("mesh")
			if p.has("transform"):
				xf = p["transform"]
		if mesh == null:
			continue
		for s in range(mesh.get_surface_count()):
			var arrays: Array = mesh.surface_get_arrays(s)
			var verts_raw = arrays[Mesh.ARRAY_VERTEX]
			var verts: PackedVector3Array = verts_raw if verts_raw is PackedVector3Array else PackedVector3Array()
			var norms_raw = arrays[Mesh.ARRAY_NORMAL]
			var norms: PackedVector3Array = norms_raw if norms_raw is PackedVector3Array else PackedVector3Array()
			var uvs_raw = arrays[Mesh.ARRAY_TEX_UV]
			var uvs: PackedVector2Array = uvs_raw if uvs_raw is PackedVector2Array else PackedVector2Array()
			var idx_raw = arrays[Mesh.ARRAY_INDEX]
			var idx: PackedInt32Array = idx_raw if idx_raw is PackedInt32Array else PackedInt32Array()
			var tri_list: Array = []
			if idx.is_empty():
				var i := 0
				while i + 2 < verts.size():
					tri_list.append([i, i+1, i+2]); i += 3
			else:
				var i := 0
				while i + 2 < idx.size():
					tri_list.append([idx[i], idx[i+1], idx[i+2]]); i += 3
			for tri in tri_list:
				for k in range(3):
					var vi = tri[k]
					if vi < norms.size():
						st.set_normal((xf.basis * norms[vi]).normalized())
					else:
						st.set_normal(Vector3.UP)
					if vi < uvs.size():
						st.set_uv(uvs[vi])
					st.add_vertex(xf * verts[vi])
	var out := st.commit()
	return out

static func apply_transform(mesh: ArrayMesh, xf: Transform3D) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if mesh == null:
		return null
	for s in range(mesh.get_surface_count()):
		var arrays: Array = mesh.surface_get_arrays(s)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX] if arrays[Mesh.ARRAY_VERTEX] is PackedVector3Array else PackedVector3Array()
		var norms_raw = arrays[Mesh.ARRAY_NORMAL]
		var norms: PackedVector3Array = norms_raw if norms_raw is PackedVector3Array else PackedVector3Array()
		var uvs_raw = arrays[Mesh.ARRAY_TEX_UV]
		var uvs: PackedVector2Array = uvs_raw if uvs_raw is PackedVector2Array else PackedVector2Array()
		var idx_raw = arrays[Mesh.ARRAY_INDEX]
		var idx: PackedInt32Array = idx_raw if idx_raw is PackedInt32Array else PackedInt32Array()
		var tri_list: Array = []
		if idx.is_empty():
			var i := 0
			while i + 2 < verts.size():
				tri_list.append([i, i+1, i+2]); i += 3
		else:
			var i := 0
			while i + 2 < idx.size():
				tri_list.append([idx[i], idx[i+1], idx[i+2]]); i += 3
		for tri in tri_list:
			for k in range(3):
				var vi = tri[k]
				if vi < norms.size():
					st.set_normal((xf.basis * norms[vi]).normalized())
				if vi < uvs.size():
					st.set_uv(uvs[vi])
				st.add_vertex(xf * verts[vi])
	var out := st.commit()
	# copy material
	if mesh.get_surface_count() > 0:
		var mat = mesh.surface_get_material(0)
		if mat and out.get_surface_count() > 0:
			out.surface_set_material(0, mat)
	return out