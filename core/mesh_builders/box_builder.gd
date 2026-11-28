class_name MeshyBoxBuilder
extends RefCounted

# Builds a truncated (corner-beveled) box: original faces become octagons,
# each original vertex becomes a triangular corner facet.

static func build(size: Vector3, bevel: float) -> ArrayMesh:
	var ex := size.x * 0.5
	var ey := size.y * 0.5
	var ez := size.z * 0.5
	var t: float = clamp(bevel, 0.0, min(min(ex, ey), ez) * 0.49)
	if t <= 0.0:
		t = 0.001

	var verts: Array = []  # Vector3
	var vmap: Dictionary = {}
	var add_v := func(v: Vector3) -> int:
		var key := str(v)
		if vmap.has(key):
			return vmap[key]
		vmap[key] = verts.size()
		verts.append(v)
		return vmap[key]

	# corner-cut points on edges
	var corners: Array = [
		Vector3(ex, ey, ez), Vector3(-ex, ey, ez), Vector3(ex, -ey, ez), Vector3(-ex, -ey, ez),
		Vector3(ex, ey, -ez), Vector3(-ex, ey, -ez), Vector3(ex, -ey, -ez), Vector3(-ex, -ey, -ez),
	]
	for c in corners:
		var sx := 1.0 if c.x >= 0 else -1.0
		var sy := 1.0 if c.y >= 0 else -1.0
		var sz := 1.0 if c.z >= 0 else -1.0
		add_v.call(Vector3(c.x - sx * t, c.y, c.z))
		add_v.call(Vector3(c.x, c.y - sy * t, c.z))
		add_v.call(Vector3(c.x, c.y, c.z - sz * t))

	var tris: Array = []  # each: [i0,i1,i2]

	# Helper to get index by vector
	var vi := func(v: Vector3) -> int:
		return vmap[str(v)]

	# 6 octagonal faces
	var top: Array = [
		Vector3(-ex + t, ey, -ez), Vector3(ex - t, ey, -ez),
		Vector3(ex, ey, -ez + t), Vector3(ex, ey, ez - t),
		Vector3(ex - t, ey, ez), Vector3(-ex + t, ey, ez),
		Vector3(-ex, ey, ez - t), Vector3(-ex, ey, -ez + t),
	]
	_add_face(tris, top, vmap, verts)
	var bottom: Array = [
		Vector3(-ex + t, -ey, -ez), Vector3(ex - t, -ey, -ez),
		Vector3(ex, -ey, -ez + t), Vector3(ex, -ey, ez - t),
		Vector3(ex - t, -ey, ez), Vector3(-ex + t, -ey, ez),
		Vector3(-ex, -ey, ez - t), Vector3(-ex, -ey, -ez + t),
	]
	_add_face(tris, bottom, vmap, verts)
	var front: Array = [
		Vector3(-ex + t, -ey, ez), Vector3(ex - t, -ey, ez),
		Vector3(ex, -ey + t, ez), Vector3(ex, ey - t, ez),
		Vector3(ex - t, ey, ez), Vector3(-ex + t, ey, ez),
		Vector3(-ex, ey - t, ez), Vector3(-ex, -ey + t, ez),
	]
	_add_face(tris, front, vmap, verts)
	var back: Array = [
		Vector3(-ex + t, -ey, -ez), Vector3(ex - t, -ey, -ez),
		Vector3(ex, -ey + t, -ez), Vector3(ex, ey - t, -ez),
		Vector3(ex - t, ey, -ez), Vector3(-ex + t, ey, -ez),
		Vector3(-ex, ey - t, -ez), Vector3(-ex, -ey + t, -ez),
	]
	_add_face(tris, back, vmap, verts)
	var right: Array = [
		Vector3(ex, -ey, -ez + t), Vector3(ex, -ey, ez - t),
		Vector3(ex, -ey + t, ez), Vector3(ex, ey - t, ez),
		Vector3(ex, ey, ez - t), Vector3(ex, ey, -ez + t),
		Vector3(ex, ey - t, -ez), Vector3(ex, -ey + t, -ez),
	]
	_add_face(tris, right, vmap, verts)
	var left: Array = [
		Vector3(-ex, -ey, -ez + t), Vector3(-ex, -ey, ez - t),
		Vector3(-ex, -ey + t, ez), Vector3(-ex, ey - t, ez),
		Vector3(-ex, ey, ez - t), Vector3(-ex, ey, -ez + t),
		Vector3(-ex, ey - t, -ez), Vector3(-ex, -ey + t, -ez),
	]
	_add_face(tris, left, vmap, verts)

	# 8 corner triangles
	for c in corners:
		var sx := 1.0 if c.x >= 0 else -1.0
		var sy := 1.0 if c.y >= 0 else -1.0
		var sz := 1.0 if c.z >= 0 else -1.0
		var a := Vector3(c.x - sx * t, c.y, c.z)
		var b := Vector3(c.x, c.y - sy * t, c.z)
		var cc := Vector3(c.x, c.y, c.z - sz * t)
		var ia: int = vi.call(a)
		var ib: int = vi.call(b)
		var ic: int = vi.call(cc)
		tris.append([ia, ib, ic])

	# Fix winding: ensure normal points outward
	for tri in tris:
		var a: Vector3 = verts[tri[0]]
		var b: Vector3 = verts[tri[1]]
		var c: Vector3 = verts[tri[2]]
		var n := (b - a).cross(c - a)
		var centroid := (a + b + c) / 3.0
		if n.dot(centroid) < 0:
			var tmp = tri[1]
			tri[1] = tri[2]
			tri[2] = tmp

	# Build arrays
	var varr := PackedVector3Array()
	for v in verts:
		varr.append(v)
	var idx := PackedInt32Array()
	for tri in tris:
		for k in range(3):
			idx.append(tri[k])
	# UVs: simple planar based on position
	var uvarr := PackedVector2Array()
	for v in verts:
		uvarr.append(Vector2((v.x + ex) / max(size.x, 0.001), (v.z + ez) / max(size.z, 0.001)))

	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = varr
	arrays[Mesh.ARRAY_TEX_UV] = uvarr
	arrays[Mesh.ARRAY_INDEX] = idx

	var mesh := ArrayMesh.new()
	var fmt := ArrayMesh.ARRAY_FORMAT_VERTEX | ArrayMesh.ARRAY_FORMAT_TEX_UV
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, fmt)
	# generate normals
	mesh = MeshyMeshUtils.recalculate_normals(mesh, false)
	return mesh

static func _add_face(tris: Array, poly: Array, vmap: Dictionary, _verts: Array) -> void:
	# fan triangulation from first vertex
	var idxs: Array = []
	for v in poly:
		idxs.append(vmap[str(v)])
	var i := 1
	while i + 1 < idxs.size():
		tris.append([idxs[0], idxs[i], idxs[i + 1]])
		i += 1