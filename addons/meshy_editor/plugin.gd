@tool
extends EditorPlugin

# Thin adapter: reuses core builders/exporters. No duplicated logic.

var dock: Control

func _enter_tree():
	# Example: add a button to editor to generate a plank mesh resource.
	dock = preload("res://addons/meshy_editor/dock.gd").new() if ResourceLoader.exists("res://addons/meshy_editor/dock.gd") else null
	if dock:
		dock.setup(get_editor_interface())
		add_control_to_dock(DOCK_SLOT_RIGHT_UL, dock)

func _exit_tree():
	if dock:
		remove_control_from_docks(dock)
		dock.queue_free()
		dock = null