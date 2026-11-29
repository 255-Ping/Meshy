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
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.06, 0.07, 0.09)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(520, 520)
	center.add_child(panel)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "MESHY"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var title_font = get_theme_font("bold_font", "RichTextLabel") if has_theme_font("bold_font", "RichTextLabel") else null
	if title_font:
		title.add_theme_font_override("font", title_font)
	vbox.add_child(title)

	var sub := Label.new()
	sub.text = "Stylized low-poly modular prop builder"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(sub)

	var btn_new := Button.new()
	btn_new.text = "New Project"
	btn_new.pressed.connect(func(): emit_signal("new_project"))
	vbox.add_child(btn_new)

	var btn_open := Button.new()
	btn_open.text = "Open Project..."
	btn_open.pressed.connect(func(): emit_signal("open_project"))
	vbox.add_child(btn_open)

	var auto_path := OS.get_user_data_dir().path_join("autosave.tres")
	if FileAccess.file_exists(auto_path):
		var btn_auto := Button.new()
		btn_auto.text = "Continue Autosave"
		btn_auto.pressed.connect(func(): emit_signal("continue_autosave"))
		vbox.add_child(btn_auto)

	var recent_lbl := Label.new()
	recent_lbl.text = "Recent Files"
	vbox.add_child(recent_lbl)
	recent_list = ItemList.new()
	recent_list.custom_minimum_size = Vector2(0, 200)
	recent_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	recent_list.item_activated.connect(_on_recent_activated)
	vbox.add_child(recent_list)

	var btn_settings := Button.new()
	btn_settings.text = "Settings"
	btn_settings.pressed.connect(func(): emit_signal("open_settings"))
	vbox.add_child(btn_settings)

	var btn_quit := Button.new()
	btn_quit.text = "Quit"
	btn_quit.pressed.connect(func(): emit_signal("quit_app"))
	vbox.add_child(btn_quit)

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
