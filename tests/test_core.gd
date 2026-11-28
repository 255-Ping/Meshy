extends SceneTree

func _init():
	print("TEST START")
	var mesh = MeshyPrimitiveBuilders.plank(Vector3(1.0, 0.12, 0.3), 0.03)
	print("plank mesh surfaces: ", mesh.get_surface_count())
	var mesh2 = MeshyMeshUtils.recalculate_normals(mesh, false)
	print("flat mesh surfaces: ", mesh2.get_surface_count())
	# texture
	var params = MeshyTextureGenerator.Params.new()
	params.texture_size = 64
	params.style = "wood"
	var res = MeshyTextureGenerator.generate(params)
	print("albedo size: ", res["albedo"].get_width())
	# asset + export
	var asset = MeshyAssetData.new()
	asset.asset_name = "TestProp"
	var slot = MeshyMaterialSlot.new()
	asset.add_material_slot(slot)
	var pd = MeshyPartData.new()
	pd.part_name = "Plank"
	pd.mesh = mesh
	pd.material_slot = 0
	asset.add_part(pd)
	var opts = MeshyExportOptions.new()
	opts.scale_factor = 1.0
	opts.embed_textures = true
	opts.generate_collision = true
	var base = OS.get_user_data_dir().path_join("test_exports")
	DirAccess.make_dir_recursive_absolute(base)
	var glb = base.path_join("test.glb")
	var err = MeshyExporters.export_gltf(asset, opts, glb)
	print("glb err: ", err, " exists: ", FileAccess.file_exists(glb))
	var obj = base.path_join("test.obj")
	err = MeshyExporters.export_obj(asset, opts, obj)
	print("obj err: ", err, " exists: ", FileAccess.file_exists(obj))
	var tres = base.path_join("test.tres")
	err = MeshyExporters.export_tres(asset, opts, tres)
	print("tres err: ", err, " exists: ", FileAccess.file_exists(tres))
	print("TEST DONE")
	quit()