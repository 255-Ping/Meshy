@tool
extends Control

# Thin editor adapter: reuses Meshy core generators, no duplicated logic.

var _editor: EditorInterface

func setup(editor: EditorInterface):
	_editor = editor

func _ready():
	var label := Label.new()
	label.text = "Meshy Core"
	add_child(label)

	var gen := Button.new()
	gen.text = "Insert Plank Mesh"
	gen.pressed.connect(_insert_plank)
	add_child(gen)

	var exp := Button.new()
	exp.text = "Export Selected GLB"
	exp.pressed.connect(_export_selected)
	add_child(exp)

func _insert_plank():
	if _editor == null:
		return
	var root := _editor.get_edited_scene_root()
	if root == null:
		return
	var mi := MeshInstance3D.new()
	mi.name = "MeshyPlank"
	mi.mesh = MeshyPrimitiveBuilders.plank(Vector3(1.0, 0.12, 0.3), 0.03)
	root.add_child(mi)
	mi.owner = root

func _export_selected():
	if _editor == null:
		return
	var sel := _editor.get_selection().get_selected_nodes()
	if sel.is_empty():
		return
	var asset := MeshyAssetData.new()
	for node in sel:
		if node is MeshInstance3D:
			var pd := MeshyPartData.new()
			pd.part_name = node.name
			pd.mesh = node.mesh
			pd.transform = node.global_transform
			asset.add_part(pd)
	if asset.parts.is_empty():
		return
	var opts := MeshyExportOptions.new()
	var path := OS.get_user_data_dir().path_join("editor_export.glb")
	var err := MeshyExporters.export_gltf(asset, opts, path)
	print("[Meshy] Editor GLB export: ", err, " -> ", path)
