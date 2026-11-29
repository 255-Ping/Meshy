extends Control
class_name StartMenu

signal new_project
signal open_project
signal open_recent(path: String)
signal continue_autosave
signal open_settings
signal quit_app

var recent_list: ItemList
var recent_files: Array = []

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.06, 0.07, 0.09)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 80)
	margin.add_theme_constant_override("margin_right", 80)
	margin.add_theme_constant_override("margin_top", 60)
	margin.add_theme_constant_override("margin_bottom", 60)
	add_child(margin)

	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(900, 620)
	center.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "MESHY"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 48)
	vbox.add_child(title)

	var sub := Label.new()
	sub.text = "Stylized low-poly modular prop and structure builder"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 16)
	vbox.add_child(sub)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 24)
	vbox.add_child(spacer)

	var actions := HBoxContainer.new()

	actions.add_theme_constant_override("separation", 12)
	vbox.add_child(actions)

	var btn_new := Button.new()
	btn_new.text = "New Project"
	btn_new.custom_minimum_size = Vector2(200, 42)
	btn_new.pressed.connect(func(): emit_signal("new_project"))
	actions.add_child(btn_new)

	var btn_open := Button.new()
	btn_open.text = "Open Project..."
	btn_open.custom_minimum_size = Vector2(200, 42)
	btn_open.pressed.connect(func(): emit_signal("open_project"))
	actions.add_child(btn_open)

	var auto_path := OS.get_user_data_dir().path_join("autosave.tres")
	if FileAccess.file_exists(auto_path):
		var btn_auto := Button.new()
		btn_auto.text = "Continue Autosave"
		btn_auto.custom_minimum_size = Vector2(200, 42)
		btn_auto.pressed.connect(func(): emit_signal("continue_autosave"))
		actions.add_child(btn_auto)

	var recent_lbl := Label.new()
	recent_lbl.text = "Recent Files"
	recent_lbl.add_theme_font_size_override("font_size", 18)
	vbox.add_child(recent_lbl)

	recent_list = ItemList.new()
	recent_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	recent_list.custom_minimum_size = Vector2(0, 200)
	recent_list.item_activated.connect(_on_recent_activated)
	vbox.add_child(recent_list)

	var footer := HBoxContainer.new()

	footer.add_theme_constant_override("separation", 12)
	vbox.add_child(footer)

	var btn_settings := Button.new()
	btn_settings.text = "Settings"
	btn_settings.pressed.connect(func(): emit_signal("open_settings"))
	footer.add_child(btn_settings)

	var btn_quit := Button.new()
	btn_quit.text = "Quit"
	btn_quit.pressed.connect(func(): emit_signal("quit_app"))
	footer.add_child(btn_quit)

func set_recent(files: Array):
	recent_files = files
	if recent_list == null:
		return
	recent_list.clear()
	for f in files:
		recent_list.add_item(f)

func _on_recent_activated(index: int):
	if index >= 0 and index < recent_files.size():
		emit_signal("open_recent", recent_files[index])
