class_name MeshyExporters
extends RefCounted

# Build a Node (MeshInstance3D) from asset data + material slot for export.
static func build_export_node(asset: MeshyAssetData, opts: MeshyExportOptions) -> Node3D:
	var root := Node3D.new()
	root.name = (asset.asset_name if asset else "MeshyExport")
	# Combine all parts into one mesh if single asset? Keep sub-meshes as children for slots.
	if asset == null:
		return root
	var parts = asset.parts
	var nodes: Array = []
	for i in range(parts.size()):
		var pd: MeshyPartData = parts[i]
		if pd == null or not pd.visible:
			nodes.append(null)
			continue
		var mi: Node3D
		if pd.mesh == null:
			mi = Node3D.new()
		else:
			var mesh_node := MeshInstance3D.new()
			mesh_node.mesh = pd.mesh
			mi = mesh_node
		mi.name = pd.part_name if pd.part_name != "" else ("Part_" + str(i))
		mi.global_transform = pd.transform
		mi.scale = Vector3.ONE * opts.scale_factor
		var slot = asset.get_material_slot(pd.material_slot) if pd.material_slot >= 0 else null
		if slot == null and asset.material_slots.size() > 0:
			slot = asset.material_slots[0]
		if slot and mi is MeshInstance3D:
			(mi as MeshInstance3D).material_override = slot.build_material()
		nodes.append(mi)
	# parenting
	for i in range(parts.size()):
		var pd: MeshyPartData = parts[i]
		if pd == null or not pd.visible:
			continue
		var mi: MeshInstance3D = nodes[i]
		if pd.parent_index >= 0 and pd.parent_index < nodes.size() and nodes[pd.parent_index] != null:
			var parent_node: MeshInstance3D = nodes[pd.parent_index]
			var world_xf := mi.global_transform
			if mi.get_parent():
				mi.get_parent().remove_child(mi)
			parent_node.add_child(mi)
			mi.global_transform = world_xf
		else:
			if mi.get_parent() == null:
				root.add_child(mi)
	# ensure all added
	for i in range(nodes.size()):
		var mi = nodes[i]
		if mi and mi.get_parent() == null:
			root.add_child(mi)
	# If only one part and want combined? keep as is.
	return root

static func export_gltf(asset: MeshyAssetData, opts: MeshyExportOptions, path: String) -> int:
	var node := build_export_node(asset, opts)
	# Add to tree temporarily? append_from_scene can take node not in tree.
	var gltf := GLTFDocument.new()
	var state := GLTFState.new()
	if opts.embed_textures:
		state.handle_binary_image_mode = GLTFState.HANDLE_BINARY_IMAGE_MODE_EMBED_AS_UNCOMPRESSED
	else:
		state.handle_binary_image_mode = GLTFState.HANDLE_BINARY_IMAGE_MODE_EXTRACT_TEXTURES
		state.base_path = path.get_base_dir()
	var err := gltf.append_from_scene(node, state)
	if err != OK:
		node.queue_free()
		return err
	err = gltf.write_to_filesystem(state, path)
	node.queue_free()
	return err

static func export_tres(asset: MeshyAssetData, opts: MeshyExportOptions, path: String) -> int:
	# Save combined mesh resource
	var mesh: ArrayMesh = _combine_asset_mesh(asset, opts)
	if mesh == null:
		return ERR_INVALID_DATA
	# apply material to surface 0 if available
	if asset and asset.material_slots.size() > 0:
		var mat = asset.material_slots[0].build_material()
		if mesh.get_surface_count() > 0:
			mesh.surface_set_material(0, mat)
	var err := ResourceSaver.save(mesh, path)
	if opts.generate_collision:
		var col_path := path.get_basename() + "_collision.res"
		_export_collision(mesh, opts, col_path)
	return err

static func export_obj(asset: MeshyAssetData, opts: MeshyExportOptions, path: String) -> int:
	var mesh: ArrayMesh = _combine_asset_mesh(asset, opts)
	if mesh == null:
		return ERR_INVALID_DATA
	var base := path.get_base_dir()
	var file_name := path.get_file().get_basename()
	var mtl_name := file_name + ".mtl"
	var mtl_path := base.path_join(mtl_name)
	# Write textures if any
	var mat_name := "Material0"
	var slot = null
	if asset and asset.material_slots.size() > 0:
		slot = asset.material_slots[0]
	var albedo_tex_file := ""
	if slot and slot.albedo_texture:
		albedo_tex_file = file_name + "_albedo.png"
		var img: Image = slot.albedo_texture.get_image()
		if img:
			img.save_png(base.path_join(albedo_tex_file))
	var obj_lines: Array = []
	var mtl_lines: Array = []
	obj_lines.append("# Meshy export")
	obj_lines.append("mtllib " + mtl_name)
	# vertices/normals/uvs
	var arrays: Array = mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX] if arrays[Mesh.ARRAY_VERTEX] is PackedVector3Array else PackedVector3Array()
	var norms_raw = arrays[Mesh.ARRAY_NORMAL]
	var norms: PackedVector3Array = norms_raw if norms_raw is PackedVector3Array else PackedVector3Array()
	var uvs_raw = arrays[Mesh.ARRAY_TEX_UV]
	var uvs: PackedVector2Array = uvs_raw if uvs_raw is PackedVector2Array else PackedVector2Array()
	var idx_raw = arrays[Mesh.ARRAY_INDEX]
	var idx: PackedInt32Array = idx_raw if idx_raw is PackedInt32Array else PackedInt32Array()
	for v in verts:
		var sv: Vector3 = v * opts.scale_factor
		obj_lines.append("v %f %f %f" % [sv.x, sv.y, sv.z])
	for vn in norms:
		obj_lines.append("vn %f %f %f" % [vn.x, vn.y, vn.z])
	for vt in uvs:
		obj_lines.append("vt %f %f" % [vt.x, vt.y])
	obj_lines.append("usemtl " + mat_name)
	obj_lines.append("s off")
	if idx.is_empty():
		var i := 0
		while i + 2 < verts.size():
			obj_lines.append("f %d/%d/%d %d/%d/%d %d/%d/%d" % [i+1, i+1, i+1, i+2, i+2, i+2, i+3, i+3, i+3])
			i += 3
	else:
		var i := 0
		while i + 2 < idx.size():
			var a := idx[i] + 1
			var b := idx[i+1] + 1
			var c := idx[i+2] + 1
			obj_lines.append("f %d/%d/%d %d/%d/%d %d/%d/%d" % [a,a,a, b,b,b, c,c,c])
			i += 3
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return ERR_FILE_CANT_WRITE
	f.store_string("\n".join(obj_lines))
	f.close()
	# MTL
	mtl_lines.append("newmtl " + mat_name)
	if slot:
		mtl_lines.append("Kd %f %f %f" % [slot.albedo_color.r, slot.albedo_color.g, slot.albedo_color.b])
		mtl_lines.append("Ks 0.0 0.0 0.0")
		mtl_lines.append("Ns 10.0")
		mtl_lines.append("d 1.0")
		mtl_lines.append("illum 2")
	if albedo_tex_file != "":
		mtl_lines.append("map_Kd " + albedo_tex_file)
	var mf := FileAccess.open(mtl_path, FileAccess.WRITE)
	if mf:
		mf.store_string("\n".join(mtl_lines))
		mf.close()
	if opts.generate_collision:
		_export_collision(mesh, opts, path.get_base_dir().path_join(file_name + "_collision.res"))
	return OK

static func _combine_asset_mesh(asset: MeshyAssetData, opts: MeshyExportOptions) -> ArrayMesh:
	if asset == null or asset.parts.is_empty():
		return null
	var parts_arr: Array = []
	for pd in asset.parts:
		if pd is MeshyPartData and pd.visible:
			parts_arr.append(pd)
	var mesh := MeshyMeshUtils.combine_parts(parts_arr)
	if mesh and opts.scale_factor != 1.0:
		mesh = MeshyMeshUtils.apply_transform(mesh, Transform3D(Basis().scaled(Vector3.ONE * opts.scale_factor), Vector3.ZERO))
	return mesh

static func _export_collision(mesh: ArrayMesh, opts: MeshyExportOptions, path: String) -> void:
	if mesh == null:
		return
	var arrays: Array = mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX] if arrays[Mesh.ARRAY_VERTEX] is PackedVector3Array else PackedVector3Array()
	if opts.collision_type == "convex":
		var convex := ConvexPolygonShape3D.new()
		convex.points = verts
		ResourceSaver.save(convex, path)
		return
	var shape := ConcavePolygonShape3D.new()
	var faces := PackedVector3Array()
	var idx_raw = arrays[Mesh.ARRAY_INDEX]
	var idx: PackedInt32Array = idx_raw if idx_raw is PackedInt32Array else PackedInt32Array()
	if idx.is_empty():
		var i := 0
		while i + 2 < verts.size():
			faces.append(verts[i]); faces.append(verts[i+1]); faces.append(verts[i+2])
			i += 3
	else:
		var i := 0
		while i + 2 < idx.size():
			faces.append(verts[idx[i]]); faces.append(verts[idx[i+1]]); faces.append(verts[idx[i+2]])
			i += 3
	shape.set_faces(faces)
	ResourceSaver.save(shape, path)

# FBX hook: Godot cannot natively write FBX. Export GLB + optional external CLI.
static func export_fbx_hook(asset: MeshyAssetData, opts: MeshyExportOptions, glb_path: String, cli_command: String = "") -> int:
	var err := export_gltf(asset, opts, glb_path)
	if err != OK:
		return err
	if cli_command != "":
		# Launch external converter (e.g., fbx converter) - best effort
		var out := []  # placeholder
		OS.execute(cli_command, [], out, true)
	return OK