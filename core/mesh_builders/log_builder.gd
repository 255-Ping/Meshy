class_name MeshyLogBuilder
extends RefCounted

static func build(length: float, radius: float, segments: int = 8, taper: float = 0.0) -> ArrayMesh:
	segments = max(segments, 4)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half := length * 0.5
	# vertices rings
	var ring0: Array = []  # at z=-half
	var ring1: Array = []  # at z=+half
	for i in range(segments):
		var ang := TAU * float(i) / float(segments)
		var x := cos(ang) * radius
		var y := sin(ang) * radius
		ring0.append(Vector3(x, y, -half))
		ring1.append(Vector3(x * (1.0 - taper), y * (1.0 - taper), half))
	# side quads
	for i in range(segments):
		var j := (i + 1) % segments
		var a0: Vector3 = ring0[i]
		var b0: Vector3 = ring0[j]
		var a1: Vector3 = ring1[i]
		var b1: Vector3 = ring1[j]
		# two triangles
		st.set_normal((a0 + a1).normalized()) # approximate
		st.add_vertex(a0)
		st.add_vertex(a1)
		st.add_vertex(b1)
		st.add_vertex(a0)
		st.add_vertex(b1)
		st.add_vertex(b0)
	# caps
	# center vertices
	var c0 := Vector3(0, 0, -half)
	var c1 := Vector3(0, 0, half)
	for i in range(segments):
		var j := (i + 1) % segments
		# bottom cap (normal -Z)
		st.set_normal(Vector3(0, 0, -1))
		st.add_vertex(c0)
		st.add_vertex(ring0[j])
		st.add_vertex(ring0[i])
		# top cap (normal +Z)
		st.set_normal(Vector3(0, 0, 1))
		st.add_vertex(c1)
		st.add_vertex(ring1[i])
		st.add_vertex(ring1[j])
	var mesh := st.commit()
	# UVs basic: generate planar
	# re-add UVs not present; set via recalc? We'll leave; add simple UVs by rebuilding? Skip for now.
	return mesh