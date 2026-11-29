extends Control

var viewport: MeshyViewport
var asset: MeshyAssetData
var material_slot: MeshyMaterialSlot

# UI refs
var part_type_option: OptionButton
var size_x: SpinBox
var size_y: SpinBox
var size_z: SpinBox
var bevel_spin: SpinBox
var seg_spin: SpinBox
var radius_spin: SpinBox
var length_spin: SpinBox

var tex_style: OptionButton
var base_color_btn: ColorPickerButton
var accent_color_btn: ColorPickerButton
var wear_spin: SpinBox
var moss_spin: SpinBox
var dirt_spin: SpinBox
var grain_spin: SpinBox
var pix_check: CheckBox
var pix_size: SpinBox
var quant_spin: SpinBox
var tex_size_opt: OptionButton

var lighting_opt: OptionButton
var wire_check: CheckBox
var flat_check: CheckBox
var grid_check: CheckBox
var snap_check: CheckBox
var snap_spin: SpinBox
var set_snap_toggle: CheckBox
var set_snap_spin: SpinBox
var set_rot_snap: CheckBox
var set_rot_step: SpinBox
var set_scale_snap: CheckBox
var set_scale_step: SpinBox
var set_grid_size_spin: SpinBox
var set_grid_follow: CheckBox
var set_grid_toggle: CheckBox
var set_wire_toggle: CheckBox
var set_flat_toggle: CheckBox
var syncing_viewport_ui: bool = false
var recent_files: Array = []
var last_save_path: String = ""
var current_project_path: String = ""
var asset_dirty: bool = false
var console_history: Array = []
var console_history_index: int = -1
var window_states: Dictionary = {}
var lighting_presets: Dictionary = {}
var autosave_timer: Timer
var start_menu: Control = null
var main_ui_root: VBoxContainer
var show_start_menu: bool = true
var dirty_label: Label
var save_icon: TextureRect
var save_icon_mat: ShaderMaterial

var status_label: Label
var version_label: Label
var left_region: DockRegion
var center_region: DockRegion
var right_region: DockRegion
var bottom_region: DockRegion
var center_column: VSplitContainer
var main_split: HSplitContainer
var right_split: HSplitContainer
var mid_split: VSplitContainer
var viewport_dock_panel: PanelContainer
var hierarchy_dock_panel: PanelContainer
var console_dock_panel: PanelContainer
var center_container: VBoxContainer
var left_dock_container: VBoxContainer
var right_dock_container: VBoxContainer
var bottom_dock_container: VBoxContainer
var left_dock_panel: PanelContainer
var right_dock_panel: PanelContainer
var bottom_dock_panel: PanelContainer
var dock_presets: Dictionary = {}
var selected_property_part: int = -1
var undo_stack: Array = []
var redo_stack: Array = []
var interaction_snapshot: Dictionary = {}
var updating_properties: bool = false
var last_property_time: int = 0
var hotkeys: Dictionary = {}
var hotkey_wait_action: String = ""
var hotkey_buttons: Dictionary = {}
var console_label: RichTextLabel
var console_input: LineEdit
var log_entries: Array = []
var hierarchy_tree: Tree
var prop_selection_label: Label
var prop_pos_x: SpinBox
var prop_pos_y: SpinBox
var prop_pos_z: SpinBox
var prop_rot_x: SpinBox
var prop_rot_y: SpinBox
var prop_rot_z: SpinBox
var prop_scale_x: SpinBox
var prop_scale_y: SpinBox
var prop_scale_z: SpinBox
var prop_color_btn: Button
var prop_color_swatch: ColorRect
var base_color_swatch: ColorRect
var accent_color_swatch: ColorRect
var dir_color_swatch: ColorRect
var amb_color_swatch: ColorRect
var bg_color_swatch: ColorRect
var prop_rough: SpinBox
var prop_shape_opt: OptionButton
var prop_empty_label: Label
var prop_controls: Array = []
var prop_folds: Array = []
var prop_parent_opt: OptionButton
var export_name: LineEdit
var export_dir: String = ""
var export_dir_label: Label
var last_export_name: String = "meshy_model"
var scale_spin: SpinBox
var embed_check: CheckBox
var collision_check: CheckBox
var collision_type_opt: OptionButton

func _ready():
	asset = MeshyAssetData.new()
	asset.asset_name = "VikingProp"
	material_slot = MeshyMaterialSlot.new()
	material_slot.slot_name = "Wood"
	asset.add_material_slot(material_slot)

	_init_hotkeys()
	_load_presets_from_disk()
	_load_app_settings()
	export_name = LineEdit.new()
	export_name.text = last_export_name
	scale_spin = SpinBox.new()
	scale_spin.value = 1.0
	embed_check = CheckBox.new()
	embed_check.button_pressed = true
	collision_check = CheckBox.new()
	_apply_theme()
	_build_layout()
	autosave_timer = Timer.new()
	autosave_timer.wait_time = 60.0
	autosave_timer.timeout.connect(_autosave)
	add_child(autosave_timer)
	autosave_timer.start()
	_sync_viewport_ui()
	_update_viewport_material()
	_update_title()
	_show_start_menu()
	if not dock_presets.has("Default"):
		_save_dock_preset("Default")
	_update_viewport_material()

func _apply_theme():
	var app_theme := Theme.new()
	var font := load("res://assets/fonts/ChakraPetch-Regular.ttf")
	if font:
		app_theme.default_font = font
		var font_bold := load("res://assets/fonts/ChakraPetch-SemiBold.ttf")
		if font_bold:
			app_theme.set_font("bold_font", "RichTextLabel", font_bold)
	var bg := Color(0.07, 0.08, 0.10)
	var panel_bg := Color(0.10, 0.11, 0.13)
	var accent := Color(0.78, 0.32, 0.12)
	var text := Color(0.88, 0.88, 0.90)
	var _muted := Color(0.5, 0.52, 0.55)

	# PanelContainer
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = panel_bg
	panel_style.border_color = Color(0.22, 0.23, 0.26)
	panel_style.border_width_left = 1
	panel_style.border_width_top = 1
	panel_style.border_width_right = 1
	panel_style.border_width_bottom = 1
	panel_style.corner_radius_top_left = 0
	panel_style.corner_radius_top_right = 0
	panel_style.corner_radius_bottom_left = 0
	panel_style.corner_radius_bottom_right = 0
	panel_style.content_margin_left = 10
	panel_style.content_margin_right = 10
	panel_style.content_margin_top = 10
	panel_style.content_margin_bottom = 10
	app_theme.set_stylebox("panel", "PanelContainer", panel_style)

	# Buttons
	var btn_normal := StyleBoxFlat.new()
	btn_normal.bg_color = Color(0.14, 0.15, 0.18)
	btn_normal.border_color = Color(0.25, 0.26, 0.30)
	btn_normal.border_width_left = 1
	btn_normal.border_width_top = 1
	btn_normal.border_width_right = 1
	btn_normal.border_width_bottom = 1
	btn_normal.corner_radius_top_left = 0
	btn_normal.corner_radius_top_right = 0
	btn_normal.corner_radius_bottom_left = 0
	btn_normal.corner_radius_bottom_right = 0
	btn_normal.content_margin_left = 8
	btn_normal.content_margin_right = 8
	btn_normal.content_margin_top = 4
	btn_normal.content_margin_bottom = 4
	var btn_hover := btn_normal.duplicate()
	btn_hover.bg_color = Color(0.28, 0.29, 0.34)
	var btn_pressed := btn_normal.duplicate()
	btn_pressed.bg_color = accent.darkened(0.3)
	app_theme.set_stylebox("normal", "Button", btn_normal)
	app_theme.set_stylebox("hover", "Button", btn_hover)
	app_theme.set_stylebox("pressed", "Button", btn_pressed)
	app_theme.set_color("font_color", "Button", text)
	app_theme.set_color("font_hover_color", "Button", Color(1,1,1))
	app_theme.set_color("font_pressed_color", "Button", Color(1,1,1))

	# Labels
	app_theme.set_color("font_color", "Label", text)
	app_theme.set_font_size("font_size", "Label", 13)

	# SpinBox / LineEdit
	var input_style := StyleBoxFlat.new()
	input_style.bg_color = Color(0.1, 0.11, 0.13)
	input_style.corner_radius_top_left = 0
	input_style.corner_radius_top_right = 0
	input_style.corner_radius_bottom_left = 0
	input_style.corner_radius_bottom_right = 0
	input_style.content_margin_left = 6
	input_style.content_margin_right = 6
	app_theme.set_stylebox("normal", "LineEdit", input_style)
	app_theme.set_stylebox("normal", "SpinBox", input_style)
	app_theme.set_color("font_color", "LineEdit", text)
	app_theme.set_color("font_color", "SpinBox", text)

	# OptionButton
	app_theme.set_stylebox("normal", "OptionButton", btn_normal)
	app_theme.set_stylebox("hover", "OptionButton", btn_hover)
	app_theme.set_stylebox("pressed", "OptionButton", btn_pressed)
	app_theme.set_color("font_color", "OptionButton", text)

	# MenuBar
	app_theme.set_color("font_color", "MenuBar", text)
	app_theme.set_color("font_color", "PopupMenu", text)

	# CheckBox
	app_theme.set_color("font_color", "CheckBox", text)

	# ScrollContainer / scrollbars
	var scroll_style := StyleBoxFlat.new()
	scroll_style.bg_color = Color(0.2, 0.21, 0.24)
	scroll_style.corner_radius_top_left = 0
	scroll_style.corner_radius_top_right = 0
	scroll_style.corner_radius_bottom_left = 0
	scroll_style.corner_radius_bottom_right = 0
	app_theme.set_stylebox("scroll", "VScrollBar", scroll_style)
	app_theme.set_stylebox("scroll", "HScrollBar", scroll_style)
	var grabber_style := StyleBoxFlat.new()
	grabber_style.bg_color = accent
	app_theme.set_stylebox("grabber", "VScrollBar", grabber_style)
	app_theme.set_stylebox("grabber", "HScrollBar", grabber_style)
	app_theme.set_stylebox("grabber_highlight", "VScrollBar", grabber_style)
	app_theme.set_stylebox("grabber_pressed", "VScrollBar", grabber_style)

	# MenuBar distinct background
	var menubar_style := StyleBoxFlat.new()
	menubar_style.bg_color = Color(0.05, 0.06, 0.08)
	menubar_style.border_color = Color(0.22, 0.23, 0.26)
	menubar_style.border_width_bottom = 1
	menubar_style.content_margin_left = 0
	menubar_style.content_margin_right = 2
	menubar_style.content_margin_top = 2
	menubar_style.content_margin_bottom = 2
	app_theme.set_stylebox("normal", "MenuBar", menubar_style)
	app_theme.set_stylebox("hover", "MenuBar", menubar_style)
	app_theme.set_stylebox("pressed", "MenuBar", menubar_style)

	# PopupMenu sharp
	var popup_style := StyleBoxFlat.new()
	popup_style.bg_color = Color(0.10, 0.11, 0.13)
	popup_style.border_color = Color(0.22, 0.23, 0.26)
	popup_style.border_width_left = 1
	popup_style.border_width_top = 1
	popup_style.border_width_right = 1
	popup_style.border_width_bottom = 1
	app_theme.set_stylebox("panel", "PopupMenu", popup_style)
	app_theme.set_color("font_color", "PopupMenu", text)

	# Window (popup windows) sharp + themed
	var window_style := StyleBoxFlat.new()
	window_style.bg_color = Color(0.10, 0.11, 0.13)
	window_style.border_color = Color(0.22, 0.23, 0.26)
	window_style.border_width_left = 1
	window_style.border_width_top = 1
	window_style.border_width_right = 1
	window_style.border_width_bottom = 1
	app_theme.set_stylebox("embedded_border", "Window", window_style)
	app_theme.set_stylebox("panel", "Window", window_style)
	app_theme.set_color("title_color", "Window", text)
	app_theme.set_color("title_outline_modulate", "Window", Color(0,0,0,0))
	app_theme.set_font_size("title_font_size", "Window", 13)
	app_theme.set_color("font_hover_color", "PopupMenu", Color(1,1,1))
	app_theme.set_font_size("font_size", "PopupMenu", 13)
	var popup_hover := StyleBoxFlat.new()
	popup_hover.bg_color = Color(0.78, 0.32, 0.12, 0.35)
	app_theme.set_stylebox("hover", "PopupMenu", popup_hover)
	app_theme.set_constant("v_separation", "PopupMenu", 2)
	app_theme.set_color("font_color", "Label", text)

	self.theme = app_theme
	# background
	var bg_rect := ColorRect.new()
	bg_rect.color = bg
	bg_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg_rect.z_index = -10
	add_child(bg_rect)
	move_child(bg_rect, 0)

func _autosave():
	if not asset_dirty:
		return
	var path := OS.get_user_data_dir().path_join("autosave.tres")
	var err := ResourceSaver.save(asset, path)
	if err == OK:
		asset_dirty = false
		_log("Autosaved to " + path, "success")
	else:
		_log("Autosave failed: " + str(err), "error")

func _settings_path() -> String:
	return OS.get_user_data_dir().path_join("settings.json")

func _load_app_settings():
	var f := FileAccess.open(_settings_path(), FileAccess.READ)
	if f == null:
		return
	var data = JSON.parse_string(f.get_as_text())
	f.close()
	if not (data is Dictionary):
		return
	var rf = data.get("recent_files", [])
	recent_files = []
	for p in rf:
		if FileAccess.file_exists(str(p)):
			recent_files.append(str(p))
	last_save_path = str(data.get("last_save_path", ""))
	current_project_path = str(data.get("current_project_path", ""))
	console_history = data.get("console_history", [])
	window_states = data.get("window_states", {})
	show_start_menu = bool(data.get("show_start_menu", true))
	lighting_presets = data.get("lighting_presets", {})
	export_dir = str(data.get("export_dir", ""))
	last_export_name = str(data.get("last_export_name", "meshy_model"))

func _save_app_settings():
	var f := FileAccess.open(_settings_path(), FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({
		"recent_files": recent_files,
		"last_save_path": last_save_path,
		"console_history": console_history,
		"window_states": window_states,
		"show_start_menu": show_start_menu,
		"export_dir": export_dir,
		"last_export_name": export_name.text if export_name else "meshy_model",
		"current_project_path": current_project_path,
		"lighting_presets": lighting_presets,
	}))
	f.close()

func _add_recent_file(path: String):
	if path == "":
		return
	if recent_files.has(path):
		recent_files.erase(path)
	recent_files.insert(0, path)
	if recent_files.size() > 10:
		recent_files.resize(10)
	last_save_path = path
	_save_app_settings()

func _mark_dirty():
	asset_dirty = true
	_update_title()

func _update_title():
	if dirty_label:
		dirty_label.text = " • Unsaved" if asset_dirty else ""
	if save_icon_mat:
		save_icon_mat.set_shader_parameter("tint", Color(0.85, 0.32, 0.12, 1.0) if asset_dirty else Color(0.45, 0.46, 0.5, 1.0))

func _show_start_menu():
	if not show_start_menu:
		return
	start_menu = StartMenu.new()
	start_menu.new_project.connect(_on_start_new)
	start_menu.open_project.connect(_on_start_open)
	start_menu.open_recent.connect(_on_start_recent)
	start_menu.continue_autosave.connect(_on_start_autosave)
	start_menu.open_settings.connect(func():
		if start_menu:
			start_menu.visible = false
		_open_settings_window()
		if start_menu:
			start_menu.visible = true
	)
	start_menu.quit_app.connect(func(): get_tree().quit())
	if main_ui_root:
		main_ui_root.visible = false
	add_child(start_menu)
	start_menu.set_recent(recent_files)

func _close_start_menu():
	if start_menu:
		start_menu.queue_free()
		start_menu = null
	if main_ui_root:
		main_ui_root.visible = true

func _new_project():
	_close_start_menu()
	asset = MeshyAssetData.new()
	asset.asset_name = "Untitled"
	material_slot = MeshyMaterialSlot.new()
	material_slot.slot_name = "Wood"
	asset.add_material_slot(material_slot)
	viewport.deselect()
	viewport.clear_parts()
	viewport.set_asset(asset)
	_refresh_hierarchy()
	_update_viewport_material()
	_update_properties_from_selection()
	current_project_path = ""
	asset_dirty = false
	_update_title()
	_log("New model created", "success")

func _load_project(path: String):
	var res = load(path)
	if not (res is MeshyAssetData):
		_log("Not a Meshy project: " + path, "error")
		return
	if not (res.parts is Array) or not (res.material_slots is Array):
		_log("Corrupt project file: " + path, "error")
		return
	asset = res
	if asset.material_slots.is_empty():
		asset.add_material_slot(material_slot)
	else:
		material_slot = asset.material_slots[0]
	viewport.deselect()
	viewport.set_asset(asset)
	_refresh_hierarchy()
	_update_viewport_material()
	current_project_path = path
	asset_dirty = false
	_update_title()
	_add_recent_file(path)
	_log("Loaded project: " + path, "success")

func _on_start_new():
	_close_start_menu()
	_clear_parts()
	asset_dirty = false
	_update_title()
	_log("New project", "success")

func _on_start_open():
	_close_start_menu()
	_open_load_project_dialog()

func _on_start_recent(path: String):
	_close_start_menu()
	_load_project(path)

func _on_start_autosave():
	_close_start_menu()
	_load_project(OS.get_user_data_dir().path_join("autosave.tres"))

func _build_layout():
	main_ui_root = VBoxContainer.new()
	main_ui_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(main_ui_root)
	var root_vbox := main_ui_root

	var menubar := MenuBar.new()
	menubar.prefer_global_menu = false
	menubar.custom_minimum_size = Vector2(0, 28)
	var mb_style := StyleBoxFlat.new()
	mb_style.bg_color = Color(0.10, 0.11, 0.14)
	mb_style.border_color = Color(0.78, 0.32, 0.12)
	mb_style.border_width_bottom = 2
	mb_style.content_margin_left = 0
	mb_style.content_margin_top = 2
	mb_style.content_margin_bottom = 2
	menubar.add_theme_stylebox_override("normal", mb_style)
	menubar.add_theme_stylebox_override("hover", mb_style)
	menubar.add_theme_stylebox_override("pressed", mb_style)
	root_vbox.add_child(menubar)
	_build_menubar(menubar)

	# Root split: left | (center+bottom) | right  (nested splits)
	main_split = HSplitContainer.new()
	main_split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_split.split_offset = 150
	root_vbox.add_child(main_split)

	left_region = _make_region()
	left_region.custom_minimum_size = Vector2(150, 0)
	main_split.add_child(left_region)

	right_split = HSplitContainer.new()
	right_split.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_split.split_offset = -180
	main_split.add_child(right_split)

	mid_split = VSplitContainer.new()
	mid_split.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid_split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_split.add_child(mid_split)

	center_region = _make_region()
	center_region.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center_region.size_flags_vertical = Control.SIZE_EXPAND_FILL
	center_region.custom_minimum_size = Vector2(0, 200)
	center_region.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_split.add_child(center_region)

	bottom_region = _make_region()
	bottom_region.custom_minimum_size = Vector2(0, 40)
	bottom_region.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_split.add_child(bottom_region)

	right_region = _make_region()
	right_region.custom_minimum_size = Vector2(180, 0)
	right_split.add_child(right_region)

	# Create docks
	left_dock_panel = _create_dock("Tools", _build_tools_dock)
	right_dock_panel = _create_dock("Properties", _build_properties_dock)
	hierarchy_dock_panel = _create_dock("Hierarchy", _build_hierarchy_dock)
	console_dock_panel = _create_dock("Console", _build_console_dock)
	viewport_dock_panel = _create_dock("Viewport", _build_viewport_dock)

	# Default placement
	_place_dock(left_dock_panel, left_region)
	_place_dock(right_dock_panel, right_region)
	_place_dock(hierarchy_dock_panel, left_region)
	_place_dock(console_dock_panel, bottom_region)
	_place_dock(viewport_dock_panel, center_region)
	left_region.current_tab = 0

	_apply_dock_visibility()

	call_deferred("_adjust_split_offsets")

	# Status bar
	var status_bar := HBoxContainer.new()
	status_bar.custom_minimum_size = Vector2(0, 22)
	root_vbox.add_child(status_bar)
	status_label = Label.new()
	_log("Ready")
	status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_bar.add_child(status_label)
	save_icon = TextureRect.new()
	save_icon.texture = load("res://assets/icons/floppy_icon.png")
	save_icon.custom_minimum_size = Vector2(16, 16)
	var sh := Shader.new()
	sh.code = """
shader_type canvas_item;
uniform vec4 tint : source_color = vec4(0.5, 0.5, 0.5, 1.0);
void fragment() {
	float a = texture(TEXTURE, UV).a;
	COLOR = vec4(tint.rgb, a * tint.a);
}
"""
	save_icon_mat = ShaderMaterial.new()
	save_icon_mat.shader = sh
	save_icon.material = save_icon_mat
	status_bar.add_child(save_icon)
	dirty_label = Label.new()
	dirty_label.text = ""
	status_bar.add_child(dirty_label)
	version_label = Label.new()
	version_label.text = "v" + str(ProjectSettings.get_setting("application/config/version", "0.1.0"))
	version_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	status_bar.add_child(version_label)

func _make_region() -> DockRegion:
	var tc := DockRegion.new()
	tc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tc.drag_to_rearrange_enabled = true
	tc.tabs_visible = false
	return tc

func _place_dock(panel: PanelContainer, region: TabContainer):
	if panel.get_parent():
		panel.get_parent().remove_child(panel)
	region.add_child(panel)
	var idx: int = panel.get_index()
	region.set_tab_title(idx, panel.get_meta("dock_title"))
	_update_region_tabs(region)

func _update_region_tabs(region: TabContainer):
	region.tabs_visible = region.get_child_count() > 1

func _update_all_region_tabs():
	for r in [left_region, right_region, bottom_region, center_region]:
		_update_region_tabs(r)

func _apply_dock_visibility():
	for panel in [left_dock_panel, right_dock_panel, hierarchy_dock_panel, console_dock_panel, viewport_dock_panel]:
		var t = panel.get_meta("dock_title")
		var preset = dock_presets.get("Default", {})
		if preset.has(t):
			panel.visible = preset[t].get("visible", true)
		else:
			panel.visible = true

func _adjust_split_offsets():
	if main_split:
		main_split.split_offset = -(int(main_split.size.x) - 150)
	if right_split:
		right_split.split_offset = int(right_split.size.x) - 180
	if mid_split:
		mid_split.split_offset = int(mid_split.size.y) - 60

func _create_dock(title: String, builder: Callable) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.set_meta("dock_title", title)
	if title == "Viewport":
		panel.custom_minimum_size = Vector2(300, 200)
		var vp_vbox := VBoxContainer.new()
		vp_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
		vp_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vp_vbox.add_theme_constant_override("separation", 6)
		panel.add_child(vp_vbox)
		var vp_title_bar := HBoxContainer.new()
		vp_vbox.add_child(vp_title_bar)
		vp_vbox.move_child(vp_title_bar, 0)
		var vp_lbl := Label.new()
		vp_lbl.text = title
		vp_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vp_title_bar.add_child(vp_lbl)
		var vp_close_btn := Button.new()
		vp_close_btn.text = "\u00d7"
		vp_close_btn.focus_mode = Control.FOCUS_NONE
		vp_close_btn.mouse_filter = Control.MOUSE_FILTER_STOP
		vp_close_btn.pressed.connect(func(p=panel):
			if p.get_parent():
				p.get_parent().remove_child(p)
			p.visible = false
			_update_all_region_tabs()
		)
		vp_title_bar.add_child(vp_close_btn)
		vp_title_bar.gui_input.connect(func(ev, p=panel, tb=vp_title_bar, cb=vp_close_btn):
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				if cb.get_global_rect().has_point(tb.get_global_mouse_position()):
					return
				var preview := Label.new()
				preview.text = p.get_meta("dock_title")
				tb.force_drag(p, preview)
		)
		builder.call(vp_vbox)
		return panel
	panel.custom_minimum_size = Vector2(220, 120)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	panel.add_child(scroll)
	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 6)
	scroll.add_child(vbox)
	var title_bar := HBoxContainer.new()
	vbox.add_child(title_bar)
	vbox.move_child(title_bar, 0)
	var lbl := Label.new()
	lbl.text = title
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_bar.add_child(lbl)
	var close_btn := Button.new()
	close_btn.text = "\u00d7"
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	close_btn.pressed.connect(func(p=panel):
		if p.get_parent():
			p.get_parent().remove_child(p)
		p.visible = false
		_update_all_region_tabs()
	)
	title_bar.add_child(close_btn)
	title_bar.gui_input.connect(func(ev, p=panel, tb=title_bar, cb=close_btn):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			if cb.get_global_rect().has_point(tb.get_global_mouse_position()):
				return
			var preview := Label.new()
			preview.text = p.get_meta("dock_title")
			tb.force_drag(p, preview)
	)
	builder.call(vbox)
	return panel


func _apply_dock_preset(preset_name: String):
	if not dock_presets.has(preset_name):
		_log("Preset not found: " + preset_name, "warning")
		return
	var preset = dock_presets[preset_name]
	var region_map = {"Left": left_region, "Right": right_region, "Bottom": bottom_region, "Center": center_region}
	for panel in [left_dock_panel, right_dock_panel, hierarchy_dock_panel, console_dock_panel, viewport_dock_panel]:
		var t = panel.get_meta("dock_title")
		if not preset.has(t):
			continue
		var info = preset[t]
		var rname = info.get("region", "Center")
		var reg = region_map.get(rname, center_region)
		if info.get("visible", true):
			_place_dock(panel, reg)
		else:
			if panel.get_parent():
				panel.get_parent().remove_child(panel)
	var tabs = preset.get("__tabs__", {})
	for reg_name in region_map:
		var reg: TabContainer = region_map[reg_name]
		if tabs.has(reg_name):
			var order: Array = tabs[reg_name]
			var children := reg.get_children()
			for c in children:
				reg.remove_child(c)
			for title in order:
				for c in children:
					if c.get_meta("dock_title", "") == title:
						reg.add_child(c)
						break
	var splits = preset.get("__splits__", {})
	if main_split and splits.has("main"):
		main_split.split_offset = int(splits["main"])
	if right_split and splits.has("right"):
		right_split.split_offset = int(splits["right"])
	if mid_split and splits.has("mid"):
		mid_split.split_offset = int(splits["mid"])
	_update_all_region_tabs()
	_log("Loaded preset: " + preset_name)

func _save_dock_preset(preset_name: String):
	if preset_name.strip_edges() == "":
		_log("Preset name required", "warning")
		return
	var preset := {}
	var region_names = {left_region: "Left", right_region: "Right", bottom_region: "Bottom", center_region: "Center"}
	for panel in [left_dock_panel, right_dock_panel, hierarchy_dock_panel, console_dock_panel, viewport_dock_panel]:
		var t = panel.get_meta("dock_title")
		var rname = "Center"
		for reg in region_names:
			if panel.get_parent() == reg:
				rname = region_names[reg]
				break
		preset[t] = {"region": rname, "visible": panel.get_parent() != null}
	var named := {"Left": left_region, "Right": right_region, "Bottom": bottom_region, "Center": center_region}
	var tab_data := {}
	for k in named:
		var arr: Array = []
		for c in named[k].get_children():
			arr.append(c.get_meta("dock_title", ""))
		tab_data[k] = arr
	preset["__tabs__"] = tab_data
	preset["__splits__"] = {
		"main": main_split.split_offset if main_split else 0,
		"right": right_split.split_offset if right_split else 0,
		"mid": mid_split.split_offset if mid_split else 0,
	}
	dock_presets[preset_name] = preset
	_save_presets_to_disk()
	_log("Saved preset: " + preset_name)


func _load_presets_from_disk():
	var path := OS.get_user_data_dir().path_join("dock_presets.json")
	if not FileAccess.file_exists(path):
		return
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return
	var txt := f.get_as_text()
	f.close()
	var parsed = JSON.parse_string(txt)
	if parsed is Dictionary:
		dock_presets = parsed

func _save_presets_to_disk():
	var path := OS.get_user_data_dir().path_join("dock_presets.json")
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(dock_presets))
		f.close()

func _build_viewport_dock(vbox: VBoxContainer):
	viewport = MeshyViewport.new()
	viewport.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	viewport.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(viewport)
	viewport.part_moved.connect(_on_part_moved)
	viewport.part_selected.connect(_on_part_selected)
	viewport.interaction_started.connect(_on_interaction_started)
	viewport.interaction_ended.connect(_on_interaction_ended)

func _add_section(vbox: VBoxContainer, title: String):
	var lbl := Label.new()
	lbl.text = "— " + title + " —"
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(lbl)

func _spin(parent, label: String, minv: float, maxv: float, defaultv: float, step: float) -> SpinBox:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var lbl := Label.new()
	lbl.text = label
	lbl.custom_minimum_size = Vector2(90, 0)
	row.add_child(lbl)
	var sb := SpinBox.new()
	sb.min_value = minv
	sb.max_value = maxv
	sb.step = step
	sb.value = defaultv
	sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(sb)
	return sb

func _on_part_type_changed(_i):
	pass

func _current_part_type() -> String:
	return part_type_option.get_item_text(part_type_option.selected)

func _generate_part():
	var before_gen := _snapshot_asset()
	var mesh: ArrayMesh = null
	var t := _current_part_type()
	var sx := size_x.value
	var sy := size_y.value
	var sz := size_z.value
	var bevel := bevel_spin.value
	match t:
		"Plank":
			mesh = MeshyPrimitiveBuilders.plank(Vector3(sx, sy, sz), bevel)
		"Beam":
			mesh = MeshyPrimitiveBuilders.beam(Vector3(sx, sy, sz), bevel)
		"Stone Block":
			mesh = MeshyPrimitiveBuilders.stone_block(Vector3(sx, sy, sz), bevel)
		"Log":
			mesh = MeshyPrimitiveBuilders.log(length_spin.value, radius_spin.value, int(seg_spin.value))
		"Post":
			mesh = MeshyPrimitiveBuilders.post(length_spin.value, radius_spin.value, int(seg_spin.value))
		"Crate":
			mesh = MeshyPrimitiveBuilders.crate(Vector3(sx, sy, sz), bevel)
		"Shield":
			mesh = MeshyPrimitiveBuilders.shield(radius_spin.value, size_z.value)
		"Torch":
			mesh = MeshyPrimitiveBuilders.torch(length_spin.value, radius_spin.value)
		"Empty Point":
			var sphere := SphereMesh.new()
			sphere.radius = 0.1
			sphere.height = 0.2
			# store marker mesh in a temp var? mesh can be sphere
			mesh = ArrayMesh.new()
			# convert? Instead use a dummy ArrayMesh? We'll handle preview separately below
			mesh = null
	if t == "Empty Point":
		var pd := MeshyPartData.new()
		pd.part_name = "Empty Point"
		pd.mesh = null
		pd.generator_params = {"type": "Empty Point"}
		pd.transform = Transform3D(Basis(), Vector3(asset.parts.size() * 1.2, 0, 0))
		pd.material_slot = 0
		asset.add_part(pd)
		viewport.clear_preview()
		viewport.set_asset(asset)
		viewport.select_part(asset.parts.size() - 1)
		_refresh_asset_list()
		_refresh_hierarchy()
		_update_properties_from_selection()
		_push_command(before_gen, _snapshot_asset(), "Generate Empty Point")
		_log("Generated Empty Point")
		return
	if mesh:
		var pd := MeshyPartData.new()
		pd.part_name = t
		pd.mesh = mesh
		pd.generator_params = {"type": t, "x": sx, "y": sy, "z": sz, "bevel": bevel, "segments": int(seg_spin.value), "radius": radius_spin.value, "length": length_spin.value}
		pd.transform = Transform3D(Basis(), Vector3(asset.parts.size() * 1.2, 0, 0))
		pd.material_slot = 0
		asset.add_part(pd)
		viewport.clear_preview()
		viewport.set_asset(asset)
		viewport.select_part(asset.parts.size() - 1)
		_refresh_asset_list()
		_refresh_hierarchy()
		_update_properties_from_selection()
		_push_command(before_gen, _snapshot_asset(), "Generate " + t)
		_log("Generated " + t)


func _add_part_to_asset():
	_log("Parts are added automatically on Generate")

func _clear_parts():
	var before_clear := _snapshot_asset()
	asset.parts.clear()
	viewport.clear_parts()
	viewport.set_asset(asset)
	_refresh_asset_list()
	_refresh_hierarchy()
	_push_command(before_clear, _snapshot_asset(), "Clear Parts")
	_log("Parts cleared")

func _scale_current():
	if viewport.preview_node and is_instance_valid(viewport.preview_node):
		viewport.preview_node.transform = Transform3D(viewport.preview_node.transform.basis.scaled(Vector3(2,2,2)), viewport.preview_node.transform.origin)
	elif viewport.selected_index >= 0 and viewport.selected_index < asset.parts.size():
		var node = viewport.part_nodes[viewport.selected_index]
		node.transform = Transform3D(node.transform.basis.scaled(Vector3(2,2,2)), node.transform.origin)
		asset.parts[viewport.selected_index].transform = node.transform
	_log("Scaled")

func _mirror_current():
	if viewport.preview_node and is_instance_valid(viewport.preview_node):
		var b: Basis = viewport.preview_node.transform.basis
		b.x = -b.x
		viewport.preview_node.transform.basis = b
	elif viewport.selected_index >= 0 and viewport.selected_index < asset.parts.size():
		var node = viewport.part_nodes[viewport.selected_index]
		var b: Basis = node.transform.basis
		b.x = -b.x
		node.transform.basis = b
		asset.parts[viewport.selected_index].transform = node.transform
	_log("Mirrored")

func _generate_texture():
	var before_tex := _snapshot_asset()
	var params := MeshyTextureGenerator.Params.new()
	params.texture_size = int(tex_size_opt.get_item_text(tex_size_opt.selected))
	params.style = tex_style.get_item_text(tex_style.selected)
	params.base_color = base_color_swatch.color
	params.accent_color = accent_color_swatch.color
	params.wear_amount = wear_spin.value
	params.moss_amount = moss_spin.value
	params.dirt_amount = dirt_spin.value
	params.grain_scale = grain_spin.value
	params.pixelate = pix_check.button_pressed
	params.pixel_size = int(pix_size.value)
	params.quantize_steps = int(quant_spin.value)
	params.rng_seed = randi() % 100000
	params.mask_strength = material_slot.mask_strength
	if material_slot.mask_texture:
		params.mask_image = material_slot.mask_texture.get_image()
	var res := MeshyTextureGenerator.generate(params)
	var albedo_tex := ImageTexture.create_from_image(res["albedo"])
	var rough_tex := ImageTexture.create_from_image(res["roughness"])
	var normal_tex := ImageTexture.create_from_image(res["normal"])
	material_slot.albedo_texture = albedo_tex
	material_slot.roughness_texture = rough_tex
	material_slot.normal_texture = normal_tex
	_update_viewport_material()
	_push_command(before_tex, _snapshot_asset(), "Generate Texture")
	_log("Texture generated")

func _import_texture(slot: String):
	var dialog := FileDialog.new()
	dialog.theme = self.theme
	dialog.force_native = true
	dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	dialog.access = FileDialog.ACCESS_FILESYSTEM
	dialog.filters = PackedStringArray(["*.png ; PNG", "*.jpg ; JPG", "*.jpeg ; JPEG", "*.webp ; WebP"])
	dialog.file_selected.connect(func(path):
		var before_import := _snapshot_asset()
		var tex := MeshyTextureImporter.import_image(path)
		if tex == null:
			_log("Import failed: " + path, "error")
			return
		match slot:
			"albedo":
				material_slot.albedo_texture = tex
			"roughness":
				material_slot.roughness_texture = tex
			"normal":
				material_slot.normal_texture = tex
			"mask":
				material_slot.mask_texture = tex
		_update_viewport_material()
		_push_command(before_import, _snapshot_asset(), "Import " + slot)
		_log("Imported " + slot)
		dialog.queue_free()
	)
	add_child(dialog)
	dialog.popup_centered_ratio(0.6)

func _update_viewport_material():
	var mat := material_slot.build_material()
	if prop_color_swatch:
		prop_color_swatch.color = material_slot.albedo_color
	viewport.apply_material(mat)
	if viewport.preview_node and is_instance_valid(viewport.preview_node):
		viewport.preview_node.material_override = mat
	for n in viewport.part_nodes:
		if is_instance_valid(n):
			n.material_override = mat

func _export(fmt: String):
	if viewport.preview_node and is_instance_valid(viewport.preview_node):
		var pd := MeshyPartData.new()
		pd.part_name = "Preview"
		pd.mesh = viewport.preview_node.mesh
		pd.transform = viewport.get_preview_transform()
		pd.material_slot = 0
		asset.add_part(pd)
	if asset.parts.is_empty():
		_log("Nothing to export", "warning")
		return
	asset.asset_name = export_name.text
	var opts: MeshyExportOptions = MeshyExportOptions.new()
	opts.scale_factor = scale_spin.value
	opts.embed_textures = embed_check.button_pressed
	opts.separate_textures = not embed_check.button_pressed
	opts.generate_collision = collision_check.button_pressed
	opts.collision_type = collision_type_opt.get_item_text(collision_type_opt.selected) if collision_type_opt else "trimesh"
	opts.output_name = export_name.text
	var base := export_dir
	if base == "":
		base = OS.get_user_data_dir().path_join("exports")
	DirAccess.make_dir_recursive_absolute(base)
	var path := ""
	match fmt:
		"glb":
			path = base.path_join(export_name.text + ".glb")
			var err: int = MeshyExporters.export_gltf(asset, opts, path)
			_log("GLB export: " + str(err) + " -> " + path, "error" if err != OK else "success")
		"gltf":
			path = base.path_join(export_name.text + ".gltf")
			var err: int = MeshyExporters.export_gltf(asset, opts, path)
			_log("GLTF export: " + str(err) + " -> " + path, "error" if err != OK else "success")
		"obj":
			path = base.path_join(export_name.text + ".obj")
			var err: int = MeshyExporters.export_obj(asset, opts, path)
			_log("OBJ export: " + str(err) + " -> " + path, "error" if err != OK else "success")
		"tres":
			path = base.path_join(export_name.text + ".tres")
			var err: int = MeshyExporters.export_tres(asset, opts, path)
			_log("TRES export: " + str(err) + " -> " + path, "error" if err != OK else "success")

func _on_part_moved(index: int, xf: Transform3D):
	if index >= 0 and index < asset.parts.size():
		asset.parts[index].transform = xf
		if index == viewport.selected_index:
			_update_properties_from_selection()

func _on_part_selected(index: int):
	if index >= 0:
		_log("Selected part " + str(index))
	else:
		_log("No selection")
	_update_properties_from_selection()

func _build_tools_dock(vbox: VBoxContainer):
	# Part Generator
	var gen_fold := FoldableContainer.new()
	gen_fold.title = "Part Generator"
	vbox.add_child(gen_fold)
	var gen := VBoxContainer.new()
	gen_fold.add_child(gen)
	part_type_option = OptionButton.new()
	for t in ["Plank", "Beam", "Stone Block", "Log", "Post", "Crate", "Shield", "Torch", "Empty Point"]:
		part_type_option.add_item(t)
	gen.add_child(part_type_option)

	size_x = _spin(gen, "Size X", 0.1, 50.0, 1.0, 0.1)
	size_y = _spin(gen, "Size Y", 0.1, 50.0, 0.12, 0.1)
	size_z = _spin(gen, "Size Z", 0.1, 50.0, 0.3, 0.1)
	bevel_spin = _spin(gen, "Bevel", 0.0, 0.2, 0.03, 0.01)
	seg_spin = _spin(gen, "Segments", 3, 24, 8, 1)
	radius_spin = _spin(gen, "Radius", 0.05, 10.0, 0.12, 0.01)
	length_spin = _spin(gen, "Length", 0.1, 50.0, 1.0, 0.1)

	var gen_btn := Button.new()
	gen_btn.text = "Generate Part"
	gen_btn.pressed.connect(_generate_part)
	gen.add_child(gen_btn)

	var add_btn := Button.new()
	add_btn.text = "Add to Asset"
	add_btn.pressed.connect(_add_part_to_asset)
	gen.add_child(add_btn)

	var clear_btn := Button.new()
	clear_btn.text = "Clear Asset"
	clear_btn.pressed.connect(_clear_parts)
	gen.add_child(clear_btn)

	# Transforms
	var tf_fold := FoldableContainer.new()
	tf_fold.title = "Transforms"
	vbox.add_child(tf_fold)
	var tf := VBoxContainer.new()
	tf_fold.add_child(tf)
	var scale_btn := Button.new()
	scale_btn.text = "Scale x2"
	scale_btn.pressed.connect(_scale_current)
	tf.add_child(scale_btn)
	var mirror_btn := Button.new()
	mirror_btn.text = "Mirror X"
	mirror_btn.pressed.connect(_mirror_current)
	tf.add_child(mirror_btn)

	# Viewport
	var vp_fold := FoldableContainer.new()
	vp_fold.title = "Viewport"
	vbox.add_child(vp_fold)
	var vp := VBoxContainer.new()
	vp_fold.add_child(vp)
	lighting_opt = OptionButton.new()
	for l in ["daylight", "overcast", "forge"]:
		lighting_opt.add_item(l)
	lighting_opt.item_selected.connect(func(i): viewport.set_lighting_preset(lighting_opt.get_item_text(i)); _sync_viewport_ui())
	vp.add_child(lighting_opt)
	wire_check = CheckBox.new()
	wire_check.text = "Wireframe"
	wire_check.toggled.connect(func(v): viewport.set_wireframe(v); _sync_viewport_ui())
	vp.add_child(wire_check)
	flat_check = CheckBox.new()
	flat_check.text = "Flat Shaded"
	flat_check.toggled.connect(func(v): viewport.set_flat_shaded(v); _sync_viewport_ui())
	vp.add_child(flat_check)
	grid_check = CheckBox.new()
	grid_check.text = "Grid"
	grid_check.button_pressed = true
	grid_check.toggled.connect(func(v): viewport.set_grid(v); _sync_viewport_ui())
	vp.add_child(grid_check)
	snap_check = CheckBox.new()
	snap_check.text = "Snap to Grid"
	snap_check.toggled.connect(func(v): viewport.snap_enabled = v; _sync_viewport_ui())
	vp.add_child(snap_check)
	snap_spin = _spin(vp, "Snap Size", 0.01, 2.0, 0.25, 0.01)
	snap_spin.value_changed.connect(func(v): viewport.snap_size = v; _sync_viewport_ui())

func _build_properties_dock(vbox: VBoxContainer):
	prop_empty_label = Label.new()
	prop_empty_label.text = "Select a part"
	prop_empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(prop_empty_label)

	# Selection label
	prop_selection_label = Label.new()
	prop_selection_label.text = "No selection"
	vbox.add_child(prop_selection_label)

	# Transform foldable
	var t_fold := FoldableContainer.new()
	t_fold.title = "Transform"
	vbox.add_child(t_fold)
	var t_box := VBoxContainer.new()
	t_fold.add_child(t_box)
	prop_pos_x = _spin(t_box, "Pos X", -1000, 1000, 0, 0.1)
	prop_controls.append(prop_pos_x.get_parent())
	prop_pos_y = _spin(t_box, "Pos Y", -1000, 1000, 0, 0.1)
	prop_controls.append(prop_pos_y.get_parent())
	prop_pos_z = _spin(t_box, "Pos Z", -1000, 1000, 0, 0.1)
	prop_controls.append(prop_pos_z.get_parent())
	prop_rot_x = _spin(t_box, "Rot X", -360, 360, 0, 1)
	prop_controls.append(prop_rot_x.get_parent())
	prop_rot_y = _spin(t_box, "Rot Y", -360, 360, 0, 1)
	prop_controls.append(prop_rot_y.get_parent())
	prop_rot_z = _spin(t_box, "Rot Z", -360, 360, 0, 1)
	prop_controls.append(prop_rot_z.get_parent())
	prop_scale_x = _spin(t_box, "Scale X", 0.01, 100, 1, 0.01)
	prop_controls.append(prop_scale_x.get_parent())
	prop_scale_y = _spin(t_box, "Scale Y", 0.01, 100, 1, 0.01)
	prop_controls.append(prop_scale_y.get_parent())
	prop_scale_z = _spin(t_box, "Scale Z", 0.01, 100, 1, 0.01)
	prop_controls.append(prop_scale_z.get_parent())
	for sb in [prop_pos_x, prop_pos_y, prop_pos_z, prop_rot_x, prop_rot_y, prop_rot_z, prop_scale_x, prop_scale_y, prop_scale_z]:
		sb.value_changed.connect(_on_property_changed)

	# Material foldable
	var m_fold := FoldableContainer.new()
	m_fold.title = "Material"
	vbox.add_child(m_fold)
	var m_box := VBoxContainer.new()
	m_fold.add_child(m_box)
	prop_color_btn = Button.new()
	prop_color_btn.text = "Albedo Color"
	prop_color_btn.pressed.connect(_open_color_window)
	prop_controls.append(prop_color_btn)
	m_box.add_child(prop_color_btn)
	prop_color_swatch = ColorRect.new()
	prop_color_swatch.custom_minimum_size = Vector2(0, 20)
	prop_color_swatch.color = material_slot.albedo_color
	prop_controls.append(prop_color_swatch)
	m_box.add_child(prop_color_swatch)
	prop_rough = _spin(m_box, "Roughness", 0.0, 1.0, 0.85, 0.05)
	prop_controls.append(prop_rough.get_parent())
	var tri := CheckBox.new()
	tri.text = "Triplanar UV"
	tri.button_pressed = material_slot.use_triplanar
	tri.toggled.connect(func(v):
		material_slot.use_triplanar = v
		_update_viewport_material()
	)
	m_box.add_child(tri)
	prop_controls.append(tri)
	var imp_alb := Button.new()
	imp_alb.text = "Import Albedo"
	imp_alb.pressed.connect(func(): _import_texture("albedo"))
	m_box.add_child(imp_alb)
	var imp_nrm := Button.new()
	imp_nrm.text = "Import Normal"
	imp_nrm.pressed.connect(func(): _import_texture("normal"))
	m_box.add_child(imp_nrm)
	var imp_mask := Button.new()
	imp_mask.text = "Import Mask"
	imp_mask.pressed.connect(func(): _import_texture("mask"))
	m_box.add_child(imp_mask)
	# Texture generator foldable
	var tex_fold := FoldableContainer.new()
	tex_fold.title = "Texture"
	vbox.add_child(tex_fold)
	var tex_box := VBoxContainer.new()
	tex_fold.add_child(tex_box)
	tex_style = OptionButton.new()
	tex_style.add_item("wood")
	tex_style.add_item("stone")
	tex_box.add_child(tex_style)
	var base_row := HBoxContainer.new()
	tex_box.add_child(base_row)
	var base_btn := Button.new()
	base_btn.text = "Base Color"
	base_btn.pressed.connect(func(): _open_color_window("base"))
	base_row.add_child(base_btn)
	base_color_swatch = ColorRect.new()
	base_color_swatch.custom_minimum_size = Vector2(40, 20)
	base_color_swatch.color = Color(0.45, 0.28, 0.15)
	base_row.add_child(base_color_swatch)

	var accent_row := HBoxContainer.new()
	tex_box.add_child(accent_row)
	var accent_btn := Button.new()
	accent_btn.text = "Accent Color"
	accent_btn.pressed.connect(func(): _open_color_window("accent"))
	accent_row.add_child(accent_btn)
	accent_color_swatch = ColorRect.new()
	accent_color_swatch.custom_minimum_size = Vector2(40, 20)
	accent_color_swatch.color = Color(0.25, 0.16, 0.08)
	accent_row.add_child(accent_color_swatch)
	wear_spin = _spin(tex_box, "Wear", 0.0, 1.0, 0.12, 0.05)
	moss_spin = _spin(tex_box, "Moss", 0.0, 1.0, 0.25, 0.05)
	dirt_spin = _spin(tex_box, "Dirt", 0.0, 1.0, 0.2, 0.05)
	grain_spin = _spin(tex_box, "Grain", 1.0, 20.0, 6.0, 0.5)
	pix_check = CheckBox.new()
	pix_check.text = "Pixelate"
	tex_box.add_child(pix_check)
	pix_size = _spin(tex_box, "Pixel Size", 1, 16, 4, 1)
	quant_spin = _spin(tex_box, "Quantize", 0, 16, 0, 1)
	tex_size_opt = OptionButton.new()
	for sz in [128, 256, 512]:
		tex_size_opt.add_item(str(sz))
	tex_size_opt.select(1)
	tex_box.add_child(tex_size_opt)
	var gentex_btn := Button.new()
	gentex_btn.text = "Generate Texture"
	gentex_btn.pressed.connect(_generate_texture)
	tex_box.add_child(gentex_btn)

	# Shape foldable
	var s_fold := FoldableContainer.new()
	s_fold.title = "Shape"
	vbox.add_child(s_fold)
	var s_box := VBoxContainer.new()
	s_fold.add_child(s_box)
	prop_shape_opt = OptionButton.new()
	for t in ["Plank", "Beam", "Stone Block", "Log", "Post", "Crate", "Shield", "Torch", "Empty Point"]:
		prop_shape_opt.add_item(t)
	prop_controls.append(prop_shape_opt)
	s_box.add_child(prop_shape_opt)
	var regen := Button.new()
	regen.text = "Regenerate Shape"
	regen.pressed.connect(_regenerate_selected_shape)
	s_box.add_child(regen)

func _build_bottom_dock(vbox: VBoxContainer):
	pass

func _part_xf(i: int) -> Transform3D:
	if i >= 0 and i < asset.parts.size():
		return asset.parts[i].transform
	return Transform3D.IDENTITY

func _same_float(ids: Array, getv: Callable) -> Variant:
	if ids.is_empty():
		return null
	var v: float = getv.call(ids[0])
	for i in ids:
		if abs(getv.call(i) - v) > 0.0001:
			return null
	return v

func _update_multi_properties(ids: Array):
	var checks := {
		prop_pos_x.get_parent(): func(i): return _part_xf(i).origin.x,
		prop_pos_y.get_parent(): func(i): return _part_xf(i).origin.y,
		prop_pos_z.get_parent(): func(i): return _part_xf(i).origin.z,
		prop_scale_x.get_parent(): func(i): return _part_xf(i).basis.x.length(),
		prop_scale_y.get_parent(): func(i): return _part_xf(i).basis.y.length(),
		prop_scale_z.get_parent(): func(i): return _part_xf(i).basis.z.length(),
	}
	for c in prop_controls:
		var vis := false
		if checks.has(c):
			var v = _same_float(ids, checks[c])
			if v != null:
				vis = true
				if c.has_node("SpinBox"):
					c.get_node("SpinBox").value = v
		elif c is SpinBox:
			var v = _same_float(ids, func(_i): return c.value)
			vis = v != null
		elif c is ColorRect:
			var col = null
			var first = null
			for i in ids:
				var cc := Color(0.6,0.45,0.3,1)
				if i < asset.parts.size() and asset.get_material_slot(asset.parts[i].material_slot):
					cc = asset.get_material_slot(asset.parts[i].material_slot).albedo_color
				if first == null:
					first = cc
				elif cc != first:
					col = null
					break
			if col == null and first != null:
				col = first
			vis = col != null
			if vis:
				c.color = col
		elif c is Button or c is OptionButton:
			vis = true
		c.visible = vis
	prop_selection_label.text = str(ids.size()) + " parts selected"

func _on_property_changed(_v):
	if updating_properties:
		return
	var before_prop := _snapshot_asset()
	_apply_properties_to_selection()
	var after := _snapshot_asset()
	var now := Time.get_ticks_msec()
	if not undo_stack.is_empty() and undo_stack.back().get("label", "") == "Property" and now - last_property_time < 700:
		undo_stack.back()["after"] = after
	else:
		undo_stack.append({"before": before_prop, "after": after, "label": "Property"})
		if undo_stack.size() > 100:
			undo_stack.pop_front()
	redo_stack.clear()
	last_property_time = now

func _apply_properties_to_selection():
	if viewport.selected_index < 0 or viewport.selected_index >= asset.parts.size():
		# preview
		if viewport.preview_node and is_instance_valid(viewport.preview_node):
			var xf: Transform3D = viewport.preview_node.transform
			xf.origin = Vector3(prop_pos_x.value, prop_pos_y.value, prop_pos_z.value)
			viewport.preview_node.transform = xf
		return
	var node = viewport.part_nodes[viewport.selected_index]
	var node_xf: Transform3D = node.transform
	node_xf.origin = Vector3(prop_pos_x.value, prop_pos_y.value, prop_pos_z.value)
	var eul := Vector3(deg_to_rad(prop_rot_x.value), deg_to_rad(prop_rot_y.value), deg_to_rad(prop_rot_z.value))
	var sc := Vector3(prop_scale_x.value, prop_scale_y.value, prop_scale_z.value)
	node_xf.basis = Basis.from_euler(eul).scaled(sc)
	node.transform = node_xf
	asset.parts[viewport.selected_index].transform = node_xf

func _build_part_mesh(params: Dictionary) -> ArrayMesh:
	var t := str(params.get("type", "Plank"))
	var sx := float(params.get("x", 1.0))
	var sy := float(params.get("y", 0.12))
	var sz := float(params.get("z", 0.3))
	var bevel := float(params.get("bevel", 0.03))
	var seg := int(params.get("segments", 8))
	var radius := float(params.get("radius", 0.12))
	var length := float(params.get("length", 1.0))
	match t:
		"Plank": return MeshyPrimitiveBuilders.plank(Vector3(sx, sy, sz), bevel)
		"Beam": return MeshyPrimitiveBuilders.beam(Vector3(sx, sy, sz), bevel)
		"Stone Block": return MeshyPrimitiveBuilders.stone_block(Vector3(sx, sy, sz), bevel)
		"Log": return MeshyPrimitiveBuilders.log(length, radius, seg)
		"Post": return MeshyPrimitiveBuilders.post(length, radius, seg)
		"Crate": return MeshyPrimitiveBuilders.crate(Vector3(sx, sy, sz), bevel)
		"Shield": return MeshyPrimitiveBuilders.shield(radius, sz)
		"Torch": return MeshyPrimitiveBuilders.torch(length, radius)
	return null

func _regenerate_selected_shape():
	if viewport.selected_indices.is_empty():
		_log("Select a part first", "warning")
		return
	var before := _snapshot_asset()
	var count := 0
	for i in viewport.selected_indices:
		if i < 0 or i >= asset.parts.size():
			continue
		var params: Dictionary = asset.parts[i].generator_params
		if params.is_empty() or str(params.get("type", "")) == "Empty Point":
			continue
		var mesh := _build_part_mesh(params)
		if mesh:
			asset.parts[i].mesh = mesh
			count += 1
	viewport.set_asset(asset)
	_push_command(before, _snapshot_asset(), "Regenerate Shape")
	_log("Regenerated " + str(count) + " part(s)", "success")

func _refresh_asset_list():
	pass

func _refresh_hierarchy():
	if hierarchy_tree == null:
		return
	hierarchy_tree.clear()
	var root := hierarchy_tree.create_item()
	root.set_text(0, "Scene")
	for i in range(asset.parts.size()):
		var pd = asset.parts[i]
		var item := hierarchy_tree.create_item(root)
		item.set_text(0, str(i) + ": " + pd.part_name)
		item.set_meta("part_index", i)
	if viewport.preview_node and is_instance_valid(viewport.preview_node):
		var item := hierarchy_tree.create_item(root)
		item.set_text(0, "Preview")
		item.set_meta("part_index", -1)

func _on_hierarchy_selected():
	var selected = hierarchy_tree.get_selected()
	if selected == null:
		return
	viewport.deselect()
	var first := true
	var item = hierarchy_tree.get_next_selected(null)
	while item != null:
		if item.has_meta("part_index"):
			var idx = item.get_meta("part_index")
			if idx >= 0 and idx < viewport.part_nodes.size():
				viewport.select_part(idx, not first)
				first = false
		item = hierarchy_tree.get_next_selected(item)
	_update_properties_from_selection()

func _snapshot_asset() -> Dictionary:
	var data := {"parts": [], "slots": []}
	for p in asset.parts:
		data["parts"].append({
			"name": p.part_name, "mesh": p.mesh, "transform": p.transform,
			"material_slot": p.material_slot, "visible": p.visible,
			"parent_index": p.parent_index,
		})
	for slot in asset.material_slots:
		data["slots"].append({
			"name": slot.slot_name, "color": slot.albedo_color,
			"roughness": slot.roughness, "metallic": slot.metallic,
			"albedo": slot.albedo_texture, "roughness_tex": slot.roughness_texture,
			"normal": slot.normal_texture, "height": slot.height_texture,
			"mask": slot.mask_texture, "mask_strength": slot.mask_strength,
		})
	return data

func _restore_asset(data: Dictionary):
	asset.parts.clear()
	asset.material_slots.clear()
	for sd in data.get("slots", []):
		var slot := MeshyMaterialSlot.new()
		slot.slot_name = sd.get("name", "Material")
		slot.albedo_color = sd.get("color", Color(0.6,0.45,0.3,1))
		slot.roughness = sd.get("roughness", 0.85)
		slot.metallic = sd.get("metallic", 0.0)
		slot.albedo_texture = sd.get("albedo")
		slot.roughness_texture = sd.get("roughness_tex")
		slot.normal_texture = sd.get("normal")
		slot.height_texture = sd.get("height")
		slot.mask_texture = sd.get("mask")
		slot.mask_strength = float(sd.get("mask_strength", 0.5))
		asset.add_material_slot(slot)
	for pd in data.get("parts", []):
		var p := MeshyPartData.new()
		p.part_name = pd.get("name", "Part")
		p.mesh = pd.get("mesh")
		p.transform = pd.get("transform", Transform3D.IDENTITY)
		p.material_slot = pd.get("material_slot", -1)
		p.visible = pd.get("visible", true)
		p.parent_index = pd.get("parent_index", -1)
		asset.add_part(p)
	if asset.material_slots.is_empty():
		material_slot = MeshyMaterialSlot.new()
		asset.add_material_slot(material_slot)
	else:
		material_slot = asset.material_slots[0]
	viewport.deselect()
	viewport.set_asset(asset)
	_refresh_asset_list()
	_refresh_hierarchy()
	_update_properties_from_selection()
	_update_viewport_material()

func _push_command(before: Dictionary, after: Dictionary, label: String):
	if before == after:
		return
	undo_stack.append({"before": before, "after": after, "label": label})
	if undo_stack.size() > 100:
		undo_stack.pop_front()
	redo_stack.clear()
	_log(label)

func _record_action(label: String, callable: Callable):
	var before := _snapshot_asset()
	callable.call()
	_push_command(before, _snapshot_asset(), label)

func _on_interaction_started():
	interaction_snapshot = _snapshot_asset()

func _on_interaction_ended():
	if interaction_snapshot.is_empty():
		return
	_push_command(interaction_snapshot, _snapshot_asset(), "Transform")
	interaction_snapshot = {}

func _undo():
	if undo_stack.is_empty():
		return
	var cmd = undo_stack.pop_back()
	_restore_asset(cmd["before"])
	redo_stack.append(cmd)
	_log("Undo: " + str(cmd.get("label", "")))

func _redo():
	if redo_stack.is_empty():
		return
	var cmd = redo_stack.pop_back()
	_restore_asset(cmd["after"])
	undo_stack.append(cmd)
	_log("Redo: " + str(cmd.get("label", "")))

func _update_properties_from_selection():
	updating_properties = true
	var has_sel := (viewport.selected_index >= 0 and viewport.selected_index < asset.parts.size()) or (viewport.selected_preview and viewport.preview_node and is_instance_valid(viewport.preview_node))
	if not has_sel:
		prop_empty_label.visible = true
		prop_selection_label.text = "Select a part"
		for c in prop_controls:
			if is_instance_valid(c):
				c.visible = false
		for f in prop_folds:
			if is_instance_valid(f):
				f.visible = false
		updating_properties = false
		return
	prop_empty_label.visible = false
	for f in prop_folds:
		if is_instance_valid(f):
			f.visible = true

	var ids = viewport.selected_indices
	if ids.is_empty():
		ids = [viewport.selected_index]
	if ids.size() > 1:
		_update_multi_properties(ids)
		updating_properties = false
		return

	for c in prop_controls:
		if is_instance_valid(c):
			c.visible = true
	if viewport.selected_index >= 0 and viewport.selected_index < asset.parts.size():
		prop_selection_label.text = "Part " + str(viewport.selected_index)
		var xf = asset.parts[viewport.selected_index].transform
		prop_pos_x.value = xf.origin.x
		prop_pos_y.value = xf.origin.y
		prop_pos_z.value = xf.origin.z
		var rb: Basis = xf.basis
		rb.x = rb.x.normalized()
		rb.y = rb.y.normalized()
		rb.z = rb.z.normalized()
		var eul: Vector3 = rb.get_euler()
		prop_rot_x.value = rad_to_deg(eul.x)
		prop_rot_y.value = rad_to_deg(eul.y)
		prop_rot_z.value = rad_to_deg(eul.z)
		prop_scale_x.value = xf.basis.x.length()
		prop_scale_y.value = xf.basis.y.length()
		prop_scale_z.value = xf.basis.z.length()
	elif viewport.selected_preview and viewport.preview_node and is_instance_valid(viewport.preview_node):
		prop_selection_label.text = "Preview Part"
		var xf = viewport.preview_node.transform
		prop_pos_x.value = xf.origin.x
		prop_pos_y.value = xf.origin.y
		prop_pos_z.value = xf.origin.z
		var rb: Basis = xf.basis
		rb.x = rb.x.normalized()
		rb.y = rb.y.normalized()
		rb.z = rb.z.normalized()
		var eul: Vector3 = rb.get_euler()
		prop_rot_x.value = rad_to_deg(eul.x)
		prop_rot_y.value = rad_to_deg(eul.y)
		prop_rot_z.value = rad_to_deg(eul.z)
		prop_scale_x.value = xf.basis.x.length()
		prop_scale_y.value = xf.basis.y.length()
		prop_scale_z.value = xf.basis.z.length()


	updating_properties = false

func _build_menubar(menubar: MenuBar):
	var file_menu := PopupMenu.new()
	file_menu.name = "File"
	file_menu.title = "File"
	file_menu.add_item("New Asset", 100)
	file_menu.add_item("Export Window", 101)
	file_menu.add_item("Settings Window", 102)
	file_menu.add_separator()
	file_menu.add_item("Save", 103)
	file_menu.add_item("Save As...", 105)
	file_menu.add_item("Load Project", 104)
	file_menu.add_separator()
	file_menu.add_item("Quit", 199)
	file_menu.id_pressed.connect(_on_menu_id)
	menubar.add_child(file_menu)

	var edit_menu := PopupMenu.new()
	edit_menu.name = "Edit"
	edit_menu.title = "Edit"
	edit_menu.add_item("Clear Parts", 200)
	edit_menu.add_item("Scale x2", 201)
	edit_menu.add_item("Mirror X", 202)
	edit_menu.add_separator()
	edit_menu.add_item("Undo", 210)
	edit_menu.add_item("Redo", 211)
	edit_menu.id_pressed.connect(_on_menu_id)
	menubar.add_child(edit_menu)

	var view_menu := PopupMenu.new()
	view_menu.name = "View"
	view_menu.title = "View"
	view_menu.add_item("Toggle Wireframe", 400)
	view_menu.add_item("Toggle Flat Shaded", 401)
	view_menu.add_item("Toggle Grid", 402)
	view_menu.id_pressed.connect(_on_menu_id)
	menubar.add_child(view_menu)

	var docks_menu := PopupMenu.new()
	docks_menu.name = "Docks"
	docks_menu.title = "Docks"
	docks_menu.add_item("Dock Layout Editor", 500)
	docks_menu.add_item("Load Default Preset", 502)
	docks_menu.id_pressed.connect(_on_menu_id)
	menubar.add_child(docks_menu)

	var win_menu := PopupMenu.new()
	win_menu.name = "Windows"
	win_menu.title = "Windows"
	win_menu.add_item("Export Window", 600)
	win_menu.add_item("Settings Window", 601)
	win_menu.id_pressed.connect(_on_menu_id)
	menubar.add_child(win_menu)

func _on_menu_id(id: int):
	match id:
		100:
			_new_project()
		101, 600:
			_open_export_window()
		103:
			_save_project_quick()
		105:
			_open_save_project_dialog()
		104:
			_open_load_project_dialog()
		102, 601:
			_open_settings_window()
		199:
			get_tree().quit()
		200:
			_clear_parts()
		201:
			_scale_current()
		202:
			_mirror_current()
		210:
			_undo()
		211:
			_redo()
		300:
			_generate_part()
		301:
			_generate_texture()
		400:
			wire_check.button_pressed = not wire_check.button_pressed
		401:
			flat_check.button_pressed = not flat_check.button_pressed
		402:
			grid_check.button_pressed = not grid_check.button_pressed
		500:
			_open_dock_layout_window()
		502:
			_apply_dock_preset("Default")

func _save_project_quick():
	if current_project_path == "":
		_open_save_project_dialog()
		return
	var err := ResourceSaver.save(asset, current_project_path)
	if err == OK:
		asset_dirty = false
		_update_title()
		_add_recent_file(current_project_path)
		_log("Saved: " + current_project_path, "success")
	else:
		_log("Save failed: " + str(err), "error")

func _open_save_project_dialog():
	var dlg := FileDialog.new()
	dlg.theme = self.theme
	dlg.force_native = true
	dlg.file_mode = FileDialog.FILE_MODE_SAVE_FILE
	dlg.access = FileDialog.ACCESS_FILESYSTEM
	dlg.filters = PackedStringArray(["*.tres ; Godot Resource", "*.res ; Godot Binary Resource"])
	if last_save_path != "":
		dlg.current_path = last_save_path.get_base_dir()
	dlg.file_selected.connect(func(path):
		var err := ResourceSaver.save(asset, path)
		if err == OK:
			current_project_path = path
			asset_dirty = false
			_update_title()
			_add_recent_file(path)
		_log("Save project: " + str(err) + " -> " + path)
		dlg.queue_free()
	)
	add_child(dlg)
	dlg.popup_centered_ratio(0.6)

func _open_load_project_dialog():
	var dlg := FileDialog.new()
	dlg.theme = self.theme
	dlg.force_native = true
	dlg.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	dlg.access = FileDialog.ACCESS_FILESYSTEM
	dlg.filters = PackedStringArray(["*.tres ; Godot Resource", "*.res ; Godot Binary Resource"])
	if last_save_path != "":
		dlg.current_path = last_save_path.get_base_dir()
	dlg.file_selected.connect(func(path):
		var res = load(path)
		if res is MeshyAssetData:
			asset = res
			if asset.material_slots.is_empty():
				asset.add_material_slot(material_slot)
			else:
				material_slot = asset.material_slots[0]
			viewport.clear_parts()
			viewport.set_asset(asset)
			_refresh_asset_list()
			_refresh_hierarchy()
			current_project_path = path
			asset_dirty = false
			_update_title()
			_add_recent_file(path)
			_log("Loaded project: " + path)
		else:
			_log("Not a Meshy project", "error")
		dlg.queue_free()
	)
	add_child(dlg)
	dlg.popup_centered_ratio(0.6)

func _track_window(win: Window, key: String):
	var st = window_states.get(key)
	if st is Dictionary:
		win.size = Vector2i(int(st.get("w", win.size.x)), int(st.get("h", win.size.y)))
		win.position = Vector2i(int(st.get("x", win.position.x)), int(st.get("y", win.position.y)))
	win.close_requested.connect(func():
		window_states[key] = {
			"w": win.size.x, "h": win.size.y,
			"x": win.position.x, "y": win.position.y,
		}
		_save_app_settings()
	)

func _float_dock(panel: PanelContainer):
	var region = panel.get_parent()
	if region == null:
		return
	var home = panel.get_meta("last_region", center_region)
	var title := str(panel.get_meta("dock_title", "Dock"))
	region.remove_child(panel)
	var win := Window.new()
	win.title = title
	win.theme = self.theme
	win.borderless = true
	win.unresizable = false
	win.size = Vector2i(520, 420)
	win.min_size = Vector2i(300, 240)
	add_child(win)
	win.add_child(panel)
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	win.close_requested.connect(func():
		win.remove_child(panel)
		_place_dock(panel, home)
		win.queue_free()
	)
	_add_resize_edges(win)
	var st = window_states.get("dock_" + title, null)
	if st is Dictionary:
		win.size = Vector2i(st.get("w", win.size.x), st.get("h", win.size.y))
		win.position = Vector2i(st.get("x", win.position.x), st.get("y", win.position.y))
	win.popup_centered(win.size)

func _add_resize_edges(win: Window):
	var specs := [
		["left", Input.CURSOR_HSIZE],
		["right", Input.CURSOR_HSIZE],
		["top", Input.CURSOR_VSIZE],
		["bottom", Input.CURSOR_VSIZE],
	]
	for spec in specs:
		var side: String = spec[0]
		var cursor: int = spec[1]
		var handle := ColorRect.new()
		handle.color = Color(0, 0, 0, 0)
		handle.mouse_filter = Control.MOUSE_FILTER_STOP
		handle.mouse_default_cursor_shape = cursor as Control.CursorShape
		win.add_child(handle)
		if side == "left":
			handle.anchor_left = 0; handle.anchor_top = 0; handle.anchor_right = 0; handle.anchor_bottom = 1
			handle.offset_right = 6
		elif side == "right":
			handle.anchor_left = 1; handle.anchor_top = 0; handle.anchor_right = 1; handle.anchor_bottom = 1
			handle.offset_left = -6
		elif side == "top":
			handle.anchor_left = 0; handle.anchor_top = 0; handle.anchor_right = 1; handle.anchor_bottom = 0
			handle.offset_bottom = 6
		else:
			handle.anchor_left = 0; handle.anchor_top = 1; handle.anchor_right = 1; handle.anchor_bottom = 1
			handle.offset_top = -6
		var state := {"dragging": false}
		handle.gui_input.connect(func(ev, st=state, sdside=side, w=win):
			if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
				if ev.pressed:
					st["dragging"] = true
					w.move_to_foreground()
				else:
					st["dragging"] = false
			elif ev is InputEventMouseMotion and st["dragging"]:
				var d: Vector2 = ev.relative
				var ns: Vector2i = w.size
				var np: Vector2i = w.position
				if sdside == "right":
					ns.x = max(w.min_size.x, ns.x + int(d.x))
				elif sdside == "left":
					var nw = max(w.min_size.x, ns.x - int(d.x))
					np.x += ns.x - nw
					ns.x = nw
				elif sdside == "bottom":
					ns.y = max(w.min_size.y, ns.y + int(d.y))
				elif sdside == "top":
					var nh = max(w.min_size.y, ns.y - int(d.y))
					np.y += ns.y - nh
					ns.y = nh
				w.size = ns
				w.position = np
		)

func _open_color_window(target: String = "albedo"):
	var win := Window.new()
	win.theme = self.theme
	win.title = target.capitalize() + " Color"
	win.borderless = true
	win.unresizable = true
	win.size = Vector2i(640, 720)
	win.min_size = Vector2i(420, 460)
	add_child(win)
	var bg := PanelContainer.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	win.add_child(bg)
	var root_vbox := VBoxContainer.new()
	root_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.add_child(root_vbox)
	var title_bar := HBoxContainer.new()
	root_vbox.add_child(title_bar)
	var title_lbl := Label.new()
	title_lbl.text = target.capitalize() + " Color"
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_bar.add_child(title_lbl)
	var close_btn := Button.new()
	close_btn.text = "\u00d7"
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.pressed.connect(win.queue_free)
	title_bar.add_child(close_btn)
	title_bar.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			win.start_drag()
	)
	var color_scroll := ScrollContainer.new()
	color_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	color_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_vbox.add_child(color_scroll)
	var color_content := VBoxContainer.new()
	color_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	color_scroll.add_child(color_content)
	var picker := ColorPicker.new()
	var cur_color := material_slot.albedo_color
	if target == "base" and base_color_swatch:
		cur_color = base_color_swatch.color
	elif target == "accent" and accent_color_swatch:
		cur_color = accent_color_swatch.color
	elif target == "dir_color":
		cur_color = viewport.dir_color
	elif target == "amb_color":
		cur_color = viewport.amb_color
	elif target == "bg_color":
		cur_color = viewport.bg_color
	picker.color = cur_color
	picker.custom_minimum_size = Vector2(400, 300)
	picker.size_flags_vertical = Control.SIZE_EXPAND_FILL
	color_content.add_child(picker)
	var apply_btn := Button.new()
	apply_btn.text = "Apply"
	apply_btn.pressed.connect(func():
		var before_col := _snapshot_asset()
		if target == "base" and base_color_swatch:
			base_color_swatch.color = picker.color
		elif target == "accent" and accent_color_swatch:
			accent_color_swatch.color = picker.color
		elif target == "dir_color":
			dir_color_swatch.color = picker.color
			viewport.set_custom_lighting(picker.color, viewport.amb_color, viewport.bg_color, viewport.dir_energy, viewport.amb_energy)
		elif target == "amb_color":
			amb_color_swatch.color = picker.color
			viewport.set_custom_lighting(viewport.dir_color, picker.color, viewport.bg_color, viewport.dir_energy, viewport.amb_energy)
		elif target == "bg_color":
			bg_color_swatch.color = picker.color
			viewport.set_custom_lighting(viewport.dir_color, viewport.amb_color, picker.color, viewport.dir_energy, viewport.amb_energy)
		else:
			material_slot.albedo_color = picker.color
			prop_color_swatch.color = picker.color
			_update_viewport_material()
		_push_command(before_col, _snapshot_asset(), "Color")
		win.queue_free()
	)
	color_content.add_child(apply_btn)
	_add_resize_edges(win)
	_track_window(win, "color")
	win.popup_centered(Vector2i(640, 720))

func _choose_export_dir():
	var dlg := FileDialog.new()
	dlg.theme = self.theme
	dlg.force_native = true
	dlg.file_mode = FileDialog.FILE_MODE_OPEN_DIR
	dlg.access = FileDialog.ACCESS_FILESYSTEM
	if export_dir != "":
		dlg.current_path = export_dir
	dlg.dir_selected.connect(func(path):
		export_dir = path
		if export_dir_label:
			export_dir_label.text = path
		_save_app_settings()
		_log("Export folder: " + path)
		dlg.queue_free()
	)
	add_child(dlg)
	dlg.popup_centered_ratio(0.6)

func _open_export_window():
	var win := Window.new()
	win.theme = self.theme
	win.title = "Export"
	win.borderless = true
	win.unresizable = false
	add_child(win)
	win.size = Vector2i(420, 360)
	win.min_size = Vector2i(420, 360)
	var bg := PanelContainer.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	win.add_child(bg)
	var root_vbox := VBoxContainer.new()
	root_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.add_child(root_vbox)
	var title_bar := HBoxContainer.new()
	root_vbox.add_child(title_bar)
	var title_lbl := Label.new()
	title_lbl.text = win.title
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_bar.add_child(title_lbl)
	var close_btn := Button.new()
	close_btn.text = "\u00d7"
	close_btn.pressed.connect(win.queue_free)
	title_bar.add_child(close_btn)
	title_bar.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			win.start_drag()
	)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_vbox.add_child(scroll)
	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 6)
	scroll.add_child(vbox)
	var name_edit := LineEdit.new()
	name_edit.text = export_name.text if export_name else "meshy_model"
	vbox.add_child(name_edit)
	var dir_row := HBoxContainer.new()
	vbox.add_child(dir_row)
	export_dir_label = Label.new()
	export_dir_label.text = export_dir if export_dir != "" else OS.get_user_data_dir().path_join("exports")
	export_dir_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dir_row.add_child(export_dir_label)
	var choose_dir := Button.new()
	choose_dir.text = "Choose Folder"
	choose_dir.pressed.connect(_choose_export_dir)
	dir_row.add_child(choose_dir)
	var scale_sb := _spin(vbox, "Scale Factor", 0.01, 10.0, 1.0, 0.01)
	var embed_cb := CheckBox.new()
	embed_cb.text = "Embed Textures"
	embed_cb.button_pressed = true
	vbox.add_child(embed_cb)
	var col_cb := CheckBox.new()
	col_cb.text = "Generate Collision"
	vbox.add_child(col_cb)
	collision_type_opt = OptionButton.new()
	collision_type_opt.add_item("trimesh")
	collision_type_opt.add_item("convex")
	vbox.add_child(collision_type_opt)
	var btn_glb := Button.new()
	btn_glb.text = "Export GLB"
	btn_glb.pressed.connect(func():
		export_name.text = name_edit.text
		scale_spin = scale_sb
		embed_check = embed_cb
		collision_check = col_cb
		_export("glb")
	)
	vbox.add_child(btn_glb)
	var btn_obj := Button.new()
	btn_obj.text = "Export OBJ"
	btn_obj.pressed.connect(func():
		export_name.text = name_edit.text
		scale_spin = scale_sb
		embed_check = embed_cb
		collision_check = col_cb
		_export("obj")
	)
	vbox.add_child(btn_obj)
	var btn_tres := Button.new()
	btn_tres.text = "Export TRES"
	btn_tres.pressed.connect(func():
		export_name.text = name_edit.text
		scale_spin = scale_sb
		embed_check = embed_cb
		collision_check = col_cb
		_export("tres")
	)
	vbox.add_child(btn_tres)
	win.close_requested.connect(win.queue_free)
	_add_resize_edges(win)
	_track_window(win, "export")
	win.popup_centered(Vector2i(560, 360) if win.title == "Export" else (Vector2i(360, 240) if win.title == "Settings" else Vector2i(460, 420)))

func _open_settings_window():
	var win := Window.new()
	win.theme = self.theme
	win.title = "Settings"
	win.borderless = true
	win.unresizable = false
	win.size = Vector2i(520, 560)
	win.min_size = Vector2i(420, 420)
	add_child(win)
	# custom title bar
	var bg := PanelContainer.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	win.add_child(bg)
	var root_vbox := VBoxContainer.new()
	root_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.add_child(root_vbox)
	var title_bar := HBoxContainer.new()
	root_vbox.add_child(title_bar)
	var title_lbl := Label.new()
	title_lbl.text = "Settings"
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_bar.add_child(title_lbl)
	var close_btn := Button.new()
	close_btn.text = "\u00d7"
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.pressed.connect(win.queue_free)
	title_bar.add_child(close_btn)
	title_bar.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			win.start_drag()
	)
	_add_resize_edges(win)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_vbox.add_child(scroll)
	var tabs := TabContainer.new()
	tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(tabs)

	# Hotkeys tab
	var hk_box := VBoxContainer.new()
	hk_box.name = "Hotkeys"
	tabs.add_child(hk_box)
	hk_box.add_theme_constant_override("separation", 4)
	var hint := Label.new()
	hint.text = "Click a key, then press the new key."
	hk_box.add_child(hint)
	var actions := [
		["move_up", "Move Up"], ["move_down", "Move Down"],
		["move_left", "Move Left"], ["move_right", "Move Right"],
		["orbit_left", "Orbit Left"], ["orbit_right", "Orbit Right"],
		["orbit_up", "Orbit Up"], ["orbit_down", "Orbit Down"],
		["select_all", "Select All (Ctrl)"], ["delete", "Delete"],
		["deselect", "Deselect"], ["frame", "Frame Selection"],
		["grid", "Toggle Grid"], ["wireframe", "Toggle Wireframe"],
	]
	for act in actions:
		var row := HBoxContainer.new()
		hk_box.add_child(row)
		var lbl := Label.new()
		lbl.text = act[1]
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(lbl)
		var btn := Button.new()
		btn.text = _key_name(hotkeys.get(act[0], 0))
		btn.pressed.connect(func(a=act[0], b=btn):
			hotkey_wait_action = a
			b.text = "..."
		)
		hotkey_buttons[act[0]] = btn
		row.add_child(btn)

	# Viewport tab
	var vp_box := VBoxContainer.new()
	vp_box.name = "Viewport"
	tabs.add_child(vp_box)
	vp_box.add_theme_constant_override("separation", 6)
	set_snap_toggle = CheckBox.new()
	set_snap_toggle.text = "Snap to Grid"
	set_snap_toggle.button_pressed = viewport.snap_enabled
	set_snap_toggle.toggled.connect(func(v): viewport.snap_enabled = v; _sync_viewport_ui())
	vp_box.add_child(set_snap_toggle)
	set_snap_spin = _spin(vp_box, "Snap Size", 0.01, 2.0, viewport.snap_size, 0.01)
	set_snap_spin.value_changed.connect(func(v): viewport.snap_size = v; _sync_viewport_ui())
	set_rot_snap = CheckBox.new()
	set_rot_snap.text = "Snap Rotation"
	set_rot_snap.button_pressed = viewport.rotate_snap_enabled
	set_rot_snap.toggled.connect(func(v): viewport.rotate_snap_enabled = v; _sync_viewport_ui())
	vp_box.add_child(set_rot_snap)
	set_rot_step = _spin(vp_box, "Rotation Step", 1, 90, viewport.rotate_snap_step, 1)
	set_rot_step.value_changed.connect(func(v): viewport.rotate_snap_step = v; _sync_viewport_ui())
	set_scale_snap = CheckBox.new()
	set_scale_snap.text = "Snap Scale"
	set_scale_snap.button_pressed = viewport.scale_snap_enabled
	set_scale_snap.toggled.connect(func(v): viewport.scale_snap_enabled = v; _sync_viewport_ui())
	vp_box.add_child(set_scale_snap)
	set_scale_step = _spin(vp_box, "Scale Step", 0.01, 5.0, viewport.scale_snap_step, 0.01)
	set_scale_step.value_changed.connect(func(v): viewport.scale_snap_step = v; _sync_viewport_ui())
	set_grid_size_spin = _spin(vp_box, "Grid Size", 2, 200, viewport.grid_size, 1)
	set_grid_size_spin.value_changed.connect(func(v): viewport.set_grid_size(int(v)); _sync_viewport_ui())
	set_grid_follow = CheckBox.new()
	set_grid_follow.text = "Infinite Grid (follow camera)"
	set_grid_follow.button_pressed = viewport.grid_follow
	set_grid_follow.toggled.connect(func(v): viewport.grid_follow = v; _sync_viewport_ui())
	vp_box.add_child(set_grid_follow)
	set_grid_toggle = CheckBox.new()
	set_grid_toggle.text = "Show Grid"
	set_grid_toggle.button_pressed = viewport.grid_enabled
	set_grid_toggle.toggled.connect(func(v): viewport.set_grid(v); _sync_viewport_ui())
	vp_box.add_child(set_grid_toggle)
	set_wire_toggle = CheckBox.new()
	set_wire_toggle.text = "Wireframe"
	set_wire_toggle.button_pressed = viewport.wireframe_enabled
	set_wire_toggle.toggled.connect(func(v): viewport.set_wireframe(v); _sync_viewport_ui())
	vp_box.add_child(set_wire_toggle)
	set_flat_toggle = CheckBox.new()
	set_flat_toggle.text = "Flat Shaded"
	set_flat_toggle.button_pressed = viewport.flat_shaded
	set_flat_toggle.toggled.connect(func(v): viewport.set_flat_shaded(v); _sync_viewport_ui())
	vp_box.add_child(set_flat_toggle)

	# Lighting tab
	var light_box := VBoxContainer.new()
	light_box.name = "Lighting"
	tabs.add_child(light_box)
	light_box.add_theme_constant_override("separation", 6)
	for spec in [["dir_color", "Directional", viewport.dir_color], ["amb_color", "Ambient", viewport.amb_color], ["bg_color", "Background", viewport.bg_color]]:
		var row := HBoxContainer.new()
		light_box.add_child(row)
		var b := Button.new()
		b.text = str(spec[1]) + " Color"
		b.pressed.connect(func(t=spec[0]): _open_color_window(t))
		row.add_child(b)
		var sw := ColorRect.new()
		sw.custom_minimum_size = Vector2(40, 20)
		sw.color = spec[2]
		row.add_child(sw)
		match spec[0]:
			"dir_color": dir_color_swatch = sw
			"amb_color": amb_color_swatch = sw
			"bg_color": bg_color_swatch = sw
	var preset_row := HBoxContainer.new()
	light_box.add_child(preset_row)
	var preset_opt := OptionButton.new()
	preset_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for k in lighting_presets.keys():
		preset_opt.add_item(k)
	preset_row.add_child(preset_opt)
	var load_preset := Button.new()
	load_preset.text = "Load"
	load_preset.pressed.connect(func():
		if preset_opt.item_count == 0:
			return
		var key := preset_opt.get_item_text(preset_opt.selected)
		var d = lighting_presets.get(key, null)
		if d is Dictionary:
			viewport.set_custom_lighting(
				Color.from_string(str(d.get("dir", "#ffffff")), Color.WHITE),
				Color.from_string(str(d.get("amb", "#888888")), Color.GRAY),
				Color.from_string(str(d.get("bg", "#333333")), Color.DARK_GRAY),
				float(d.get("de", 1.0)), float(d.get("ae", 0.5)))
			_log("Loaded lighting preset: " + key)
	)
	preset_row.add_child(load_preset)
	var name_row := HBoxContainer.new()
	light_box.add_child(name_row)
	var name_edit := LineEdit.new()
	name_edit.placeholder_text = "Preset name"
	name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_row.add_child(name_edit)
	var save_preset := Button.new()
	save_preset.text = "Save"
	save_preset.pressed.connect(func():
		var key := name_edit.text.strip_edges()
		if key == "":
			return
		lighting_presets[key] = {
			"dir": viewport.dir_color.to_html(),
			"amb": viewport.amb_color.to_html(),
			"bg": viewport.bg_color.to_html(),
			"de": viewport.dir_energy,
			"ae": viewport.amb_energy,
		}
		preset_opt.add_item(key)
		_save_app_settings()
		_log("Saved lighting preset: " + key)
	)
	name_row.add_child(save_preset)
	var de := _spin(light_box, "Directional Energy", 0.0, 4.0, viewport.dir_energy, 0.05)
	de.value_changed.connect(func(v): viewport.dir_energy = v; viewport.set_custom_lighting(viewport.dir_color, viewport.amb_color, viewport.bg_color, viewport.dir_energy, viewport.amb_energy))
	var ae := _spin(light_box, "Ambient Energy", 0.0, 4.0, viewport.amb_energy, 0.05)
	ae.value_changed.connect(func(v): viewport.amb_energy = v; viewport.set_custom_lighting(viewport.dir_color, viewport.amb_color, viewport.bg_color, viewport.dir_energy, viewport.amb_energy))

	# About tab
	var about := VBoxContainer.new()
	about.name = "About"
	tabs.add_child(about)
	var about_rich := RichTextLabel.new()
	about_rich.bbcode_enabled = true
	about_rich.fit_content = true
	about_rich.custom_minimum_size = Vector2(0, 120)
	about_rich.text = \
		"Meshy v" + str(ProjectSettings.get_setting("application/config/version", "0.1.0")) + "\n" + \
		"Stylized low-poly modular prop builder.\n\n" + \
		"Author: [url=https://github.com/255-Ping]255-Ping[/url]\n" + \
		"[url=https://github.com/255-Ping/Meshy]Repo[/url]  •  [url=https://github.com/255-Ping/Meshy/wiki]Guide[/url]\n\n" + \
		"Licensed [url=https://polyformproject.org/licenses/noncommercial/1.0.0/]PolyForm Noncommercial 1.0.0[/url]."
	about_rich.meta_clicked.connect(func(url): OS.shell_open(str(url)))
	about.add_child(about_rich)

	_sync_viewport_ui()
	_track_window(win, "settings")
	win.popup_centered(Vector2i(520, 560))

func _open_dock_layout_window():
	var win := Window.new()
	win.theme = self.theme
	win.title = "Dock Layout"
	win.borderless = true
	win.unresizable = false
	add_child(win)
	win.size = Vector2i(460, 420)
	win.min_size = Vector2i(460, 420)
	var bg := PanelContainer.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	win.add_child(bg)
	var root_vbox := VBoxContainer.new()
	root_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.add_child(root_vbox)
	var title_bar := HBoxContainer.new()
	root_vbox.add_child(title_bar)
	var title_lbl := Label.new()
	title_lbl.text = win.title
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_bar.add_child(title_lbl)
	var close_btn := Button.new()
	close_btn.text = "\u00d7"
	close_btn.pressed.connect(win.queue_free)
	title_bar.add_child(close_btn)
	title_bar.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			win.start_drag()
	)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_vbox.add_child(scroll)
	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 6)
	scroll.add_child(vbox)

	# Preset selector
	var preset_row := HBoxContainer.new()
	vbox.add_child(preset_row)
	var preset_opt := OptionButton.new()
	preset_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preset_row.add_child(preset_opt)
	var refresh_presets := func():
		preset_opt.clear()
		for pname in dock_presets.keys():
			preset_opt.add_item(pname)
	refresh_presets.call()
	var load_btn := Button.new()
	load_btn.text = "Load"
	load_btn.pressed.connect(func():
		if preset_opt.item_count > 0:
			_apply_dock_preset(preset_opt.get_item_text(preset_opt.selected))
	)
	preset_row.add_child(load_btn)

	# Save preset row
	var save_row := HBoxContainer.new()
	vbox.add_child(save_row)
	var name_edit := LineEdit.new()
	name_edit.placeholder_text = "New preset name"
	name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	save_row.add_child(name_edit)
	var save_btn := Button.new()
	save_btn.text = "Save"
	save_btn.pressed.connect(func():
		var nm = name_edit.text.strip_edges()
		if nm != "":
			_save_dock_preset(nm)
			refresh_presets.call()
	)
	save_row.add_child(save_btn)

	# Per-dock placement
	for panel in [left_dock_panel, right_dock_panel, hierarchy_dock_panel, console_dock_panel, viewport_dock_panel]:
		var row := HBoxContainer.new()
		vbox.add_child(row)
		var cb := CheckBox.new()
		cb.text = panel.get_meta("dock_title")
		cb.button_pressed = panel.get_parent() != null
		cb.toggled.connect(func(v, p=panel):
			if v:
				if p.get_parent() == null:
					var lr = p.get_meta("last_region", center_region)
					_place_dock(p, lr)
			else:
				if p.get_parent():
					p.get_parent().remove_child(p)
			_update_all_region_tabs()
		)
		row.add_child(cb)
		var opt := OptionButton.new()
		for rname in ["Left", "Right", "Bottom", "Center"]:
			opt.add_item(rname)
		var regions = [left_region, right_region, bottom_region, center_region]
		var cur_idx := 3
		for i in range(regions.size()):
			if panel.get_parent() == regions[i]:
				cur_idx = i
				break
		if panel.get_parent() == null:
			var lr = panel.get_meta("last_region", center_region)
			for i in range(regions.size()):
				if lr == regions[i]:
					cur_idx = i
					break
		opt.select(cur_idx)
		row.add_child(opt)
		opt.item_selected.connect(func(i, p=panel):
			var regs = [left_region, right_region, bottom_region, center_region]
			_place_dock(p, regs[i])
		)

	win.close_requested.connect(win.queue_free)
	_add_resize_edges(win)
	_track_window(win, "dock_layout")
	win.popup_centered(Vector2i(420, 360) if win.title == "Export" else (Vector2i(360, 240) if win.title == "Settings" else Vector2i(460, 420)))


func _sync_viewport_ui():
	if syncing_viewport_ui:
		return
	syncing_viewport_ui = true
	if snap_check:
		snap_check.button_pressed = viewport.snap_enabled
	if snap_spin:
		snap_spin.value = viewport.snap_size
	if grid_check:
		grid_check.button_pressed = viewport.grid_enabled
	if wire_check:
		wire_check.button_pressed = viewport.wireframe_enabled
	if flat_check:
		flat_check.button_pressed = viewport.flat_shaded
	if set_snap_toggle:
		set_snap_toggle.button_pressed = viewport.snap_enabled
	if set_snap_spin:
		set_snap_spin.value = viewport.snap_size
	if set_rot_snap:
		set_rot_snap.button_pressed = viewport.rotate_snap_enabled
	if set_rot_step:
		set_rot_step.value = viewport.rotate_snap_step
	if set_scale_snap:
		set_scale_snap.button_pressed = viewport.scale_snap_enabled
	if set_scale_step:
		set_scale_step.value = viewport.scale_snap_step
	if set_grid_size_spin:
		set_grid_size_spin.value = viewport.grid_size
	if set_grid_follow:
		set_grid_follow.button_pressed = viewport.grid_follow
	if set_grid_toggle:
		set_grid_toggle.button_pressed = viewport.grid_enabled
	if set_wire_toggle:
		set_wire_toggle.button_pressed = viewport.wireframe_enabled
	if set_flat_toggle:
		set_flat_toggle.button_pressed = viewport.flat_shaded
	syncing_viewport_ui = false

func _build_hierarchy_dock(vbox: VBoxContainer):
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_add_section(vbox, "Hierarchy")
	hierarchy_tree = HierarchyTree.new()
	hierarchy_tree.select_mode = Tree.SelectMode.SELECT_MULTI
	hierarchy_tree.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hierarchy_tree.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hierarchy_tree.custom_minimum_size = Vector2(0, 30)
	hierarchy_tree.item_selected.connect(_on_hierarchy_selected)
	hierarchy_tree.reparent_requested.connect(_on_reparent_requested)
	vbox.add_child(hierarchy_tree)

func _build_console_dock(vbox: VBoxContainer):
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_add_section(vbox, "Console")
	console_label = RichTextLabel.new()
	console_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	console_label.custom_minimum_size = Vector2(0, 30)
	console_label.scroll_active = true
	console_label.bbcode_enabled = true
	console_label.fit_content = false
	vbox.add_child(console_label)
	console_input = LineEdit.new()
	console_input.placeholder_text = "Type a command (help)"
	vbox.add_child(console_input)
	console_input.text_submitted.connect(_on_console_command)
	console_input.gui_input.connect(_on_console_input)
	var clear_btn := Button.new()
	clear_btn.text = "Clear Console"
	clear_btn.pressed.connect(_clear_console)
	vbox.add_child(clear_btn)

const CONSOLE_COMMANDS := ["help", "clear", "stat", "select", "deselect", "delete", "generate", "rename", "move", "rot", "scale", "wireframe", "grid", "flat", "snap", "light", "export", "save", "load"]

func _console_add_history(text: String):
	console_history.append(text)
	if console_history.size() > 50:
		console_history.pop_front()
	console_history_index = console_history.size()
	_save_app_settings()

func _on_console_input(event: InputEvent):
	if not (event is InputEventKey) or not event.pressed:
		return
	var k: InputEventKey = event
	if k.keycode == KEY_UP:
		if console_history.is_empty():
			return
		console_history_index = max(0, console_history_index - 1)
		console_input.text = console_history[console_history_index]
		get_viewport().set_input_as_handled()
	elif k.keycode == KEY_DOWN:
		if console_history.is_empty():
			return
		console_history_index = min(console_history.size(), console_history_index + 1)
		console_input.text = "" if console_history_index >= console_history.size() else console_history[console_history_index]
		get_viewport().set_input_as_handled()
	elif k.keycode == KEY_TAB:
		var typed := console_input.text.strip_edges().to_lower()
		for cmd in CONSOLE_COMMANDS:
			if cmd.begins_with(typed) and typed != "":
				console_input.text = cmd + " "
				console_input.caret_column = console_input.text.length()
				break
		get_viewport().set_input_as_handled()

func _on_console_command(text: String):
	var raw := text.strip_edges()
	if raw == "":
		return
	_console_add_history(raw)
	console_input.clear()
	_log("> " + raw)
	var parts := raw.split(" ", false)
	var cmd := parts[0].to_lower()
	var args: Array = parts.slice(1)
	match cmd:
		"help", "?":
			_log("Commands: help, clear, stat, select <name|index|all>, deselect, delete, generate <type>, rename <name>, move <x> <y> <z>, rot <x> <y> <z>, scale <x> <y> <z>, wireframe <on|off>, grid <on|off>, flat <on|off>, snap <on|off|value>, light <daylight|overcast|forge>, export <glb|gltf|obj|tres>, save, load <path>")
		"clear":
			_clear_console()
		"stat":
			_log("Parts: " + str(asset.parts.size()) + " | Selected: " + str(viewport.selected_indices.size()))
		"select":
			_console_select(args)
		"deselect":
			viewport.deselect()
			_log("Deselected")
		"delete":
			_delete_selected()
		"generate":
			if args.is_empty():
				_log("Usage: generate <type>", "warning")
			else:
				var wanted: String = args[0].to_lower()
				for i in range(part_type_option.item_count):
					if part_type_option.get_item_text(i).to_lower() == wanted:
						part_type_option.select(i)
						_generate_part()
						return
				_log("Unknown part type: " + wanted, "warning")
		"rename":
			if args.is_empty():
				_log("Usage: rename <name>", "warning")
			elif viewport.selected_indices.size() == 1:
				var idx = viewport.selected_indices[0]
				asset.parts[idx].part_name = args[0]
				_refresh_hierarchy()
				_log("Renamed part " + str(idx))
			else:
				_log("Select exactly one part first", "warning")
		"move", "rot", "scale":
			_console_transform(cmd, args)
		"wireframe":
			if args.size() > 0:
				wire_check.button_pressed = args[0].to_lower() == "on"
		"grid":
			if args.size() > 0:
				grid_check.button_pressed = args[0].to_lower() == "on"
		"flat":
			if args.size() > 0:
				flat_check.button_pressed = args[0].to_lower() == "on"
		"snap":
			_console_snap(args)
		"light":
			if args.is_empty():
				_log("Usage: light <daylight|overcast|forge>", "warning")
			else:
				for i in range(lighting_opt.item_count):
					if lighting_opt.get_item_text(i) == args[0].to_lower():
						lighting_opt.select(i)
						viewport.set_lighting_preset(args[0].to_lower())
						return
				_log("Unknown lighting preset", "warning")
		"export":
			if args.is_empty():
				_log("Usage: export <glb|gltf|obj|tres>", "warning")
			else:
				_export(args[0].to_lower())
		"save":
			_open_save_project_dialog()
		"load":
			if args.is_empty():
				_open_load_project_dialog()
			else:
				var res = load(args[0])
				if res is MeshyAssetData:
					asset = res
					viewport.set_asset(asset)
					_refresh_hierarchy()
					_log("Loaded: " + args[0])
				else:
					_log("Failed to load: " + args[0], "error")
		_:
			_log("Unknown command: " + cmd + " (try help)", "warning")

func _console_select(args: Array):
	if args.is_empty():
		_log("Usage: select <name|index|all>", "warning")
		return
	if args[0].to_lower() == "all":
		viewport.select_all()
		_update_properties_from_selection()
		_log("Selected all")
		return
	var q: String = args[0].to_lower()
	for i in range(asset.parts.size()):
		var n: String = asset.parts[i].part_name.to_lower()
		if n == q or str(i) == q:
			viewport.select_part(i)
			_update_properties_from_selection()
			_log("Selected part " + str(i))
			return
	_log("Part not found: " + args[0], "warning")

func _console_transform(cmd: String, args: Array):
	if viewport.selected_indices.is_empty():
		_log("Select a part first", "warning")
		return
	if args.size() < 3:
		_log("Usage: " + cmd + " <x> <y> <z>", "warning")
		return
	var v: Vector3 = Vector3(float(args[0]), float(args[1]), float(args[2]))
	var before := _snapshot_asset()
	for i in viewport.selected_indices:
		if i >= asset.parts.size():
			continue
		var xf: Transform3D = asset.parts[i].transform
		if cmd == "move":
			xf.origin = v
		elif cmd == "rot":
			var rb: Basis = xf.basis
			rb.x = rb.x.normalized(); rb.y = rb.y.normalized(); rb.z = rb.z.normalized()
			var sc := Vector3(xf.basis.x.length(), xf.basis.y.length(), xf.basis.z.length())
			xf.basis = Basis.from_euler(Vector3(deg_to_rad(v.x), deg_to_rad(v.y), deg_to_rad(v.z))).scaled(sc)
		elif cmd == "scale":
			var rb: Basis = xf.basis
			rb.x = rb.x.normalized(); rb.y = rb.y.normalized(); rb.z = rb.z.normalized()
			xf.basis = rb.scaled(v)
		asset.parts[i].transform = xf
	viewport.set_asset(asset)
	_log(cmd + " applied")
	_push_command(before, _snapshot_asset(), "Console " + cmd)

func _console_snap(args: Array):
	if args.is_empty():
		_log("Usage: snap <on|off|value>", "warning")
		return
	if args[0].to_lower() == "on":
		viewport.snap_enabled = true
	elif args[0].to_lower() == "off":
		viewport.snap_enabled = false
	else:
		viewport.snap_size = max(0.01, float(args[0]))
		viewport.snap_enabled = true
	_sync_viewport_ui()
	_log("Snap set")

func _clear_console():
	log_entries.clear()
	if console_label:
		console_label.clear()
	_log("Console cleared")

func _log(message: String, level: String = "info"):
	var color := "#cfcfcf"
	match level:
		"success": color = "#7fd47f"
		"warning": color = "#e0b84c"
		"error": color = "#e06060"
	var ts := Time.get_time_string_from_system()
	var line := "[color=%s][%s] %s[/color]" % [color, ts, message]
	log_entries.append(line)
	if log_entries.size() > 300:
		log_entries.pop_front()
	if console_label:
		console_label.text = "\n".join(log_entries)
		console_label.call_deferred("scroll_to_line", console_label.get_line_count() - 1)
	var short := message
	if short.length() > 90:
		short = short.substr(0, 87) + "..."
	status_label.text = short

func _on_reparent_requested(child_index: int, new_parent_index: int):
	if child_index < 0 or child_index >= asset.parts.size():
		return
	# Prevent parenting to a descendant
	var cur := new_parent_index
	while cur >= 0 and cur < asset.parts.size():
		if cur == child_index:
			_log("Cannot parent a part to its own child", "warning")
			return
		cur = asset.parts[cur].parent_index
	var before_rep := _snapshot_asset()
	asset.parts[child_index].parent_index = new_parent_index
	viewport.set_asset(asset)
	_refresh_hierarchy()
	_push_command(before_rep, _snapshot_asset(), "Reparent")
	_log("Reparented part " + str(child_index) + " to " + str(new_parent_index))

func _init_hotkeys():
	hotkeys = {
		"move_up": KEY_UP, "move_down": KEY_DOWN,
		"move_left": KEY_LEFT, "move_right": KEY_RIGHT,
		"orbit_left": KEY_LEFT, "orbit_right": KEY_RIGHT,
		"orbit_up": KEY_UP, "orbit_down": KEY_DOWN,
		"select_all": KEY_A, "delete": KEY_DELETE,
		"deselect": KEY_ESCAPE, "frame": KEY_F,
		"grid": KEY_G, "wireframe": KEY_W,
	}
	var path := OS.get_user_data_dir().path_join("hotkeys.json")
	if FileAccess.file_exists(path):
		var f := FileAccess.open(path, FileAccess.READ)
		if f:
			var saved = JSON.parse_string(f.get_as_text())
			f.close()
			if saved is Dictionary:
				for k in hotkeys.keys():
					if saved.has(k):
						hotkeys[k] = int(saved[k])

func _save_hotkeys():
	var path := OS.get_user_data_dir().path_join("hotkeys.json")
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(hotkeys))
		f.close()

static func _key_name(code: int) -> String:
	if code >= KEY_A and code <= KEY_Z:
		return char(code)
	if code >= KEY_0 and code <= KEY_9:
		return char(code)
	match code:
		KEY_UP: return "Up"
		KEY_DOWN: return "Down"
		KEY_LEFT: return "Left"
		KEY_RIGHT: return "Right"
		KEY_ESCAPE: return "Esc"
		KEY_DELETE: return "Delete"
		KEY_BACKSPACE: return "Backspace"
		KEY_SPACE: return "Space"
	return "Key " + str(code)

func _input(event: InputEvent):
	if not (event is InputEventKey):
		return
	var k: InputEventKey = event
	if not k.pressed or k.echo:
		return
	if hotkey_wait_action != "":
		hotkeys[hotkey_wait_action] = k.keycode
		_save_hotkeys()
		var btn = hotkey_buttons.get(hotkey_wait_action)
		if btn:
			btn.text = _key_name(k.keycode)
		hotkey_wait_action = ""
		_log("Hotkey updated")
		get_viewport().set_input_as_handled()
		return
	var focus := get_viewport().gui_get_focus_owner()
	if focus is LineEdit or focus is SpinBox or focus is TextEdit:
		return
	var ctrl := k.ctrl_pressed or k.meta_pressed
	var shift := k.shift_pressed

	# Ctrl + arrow: orbit camera
	if ctrl and (k.keycode == hotkeys["orbit_up"] or k.keycode == hotkeys["orbit_down"] or k.keycode == hotkeys["orbit_left"] or k.keycode == hotkeys["orbit_right"]):
		if k.keycode == hotkeys["orbit_left"]:
			viewport.orbit_yaw -= 10
		elif k.keycode == hotkeys["orbit_right"]:
			viewport.orbit_yaw += 10
		elif k.keycode == hotkeys["orbit_up"]:
			viewport.orbit_pitch = clamp(viewport.orbit_pitch - 10, -89, 89)
		elif k.keycode == hotkeys["orbit_down"]:
			viewport.orbit_pitch = clamp(viewport.orbit_pitch + 10, -89, 89)
		viewport._update_camera()
		get_viewport().set_input_as_handled()
		return

	# Save / Save As
	if ctrl and k.keycode == KEY_S:
		if k.shift_pressed:
			_open_save_project_dialog()
		else:
			_save_project_quick()
		get_viewport().set_input_as_handled()
		return

	# Undo / redo
	if ctrl and k.keycode == KEY_Z:
		if k.shift_pressed:
			_redo()
		else:
			_undo()
		get_viewport().set_input_as_handled()
		return
	if ctrl and k.keycode == KEY_Y:
		_redo()
		get_viewport().set_input_as_handled()
		return

	# Ctrl+D deselect
	if ctrl and k.keycode == KEY_D:
		viewport.deselect()
		get_viewport().set_input_as_handled()
		return

	# Ctrl+A select all
	if ctrl and k.keycode == hotkeys["select_all"]:
		viewport.select_all()
		_update_properties_from_selection()
		_log("Selected all parts")
		get_viewport().set_input_as_handled()
		return

	# Escape deselect
	if k.keycode == hotkeys["deselect"]:
		viewport.deselect()
		get_viewport().set_input_as_handled()
		return

	# Delete selected parts
	if k.keycode == hotkeys["delete"] or k.keycode == KEY_BACKSPACE:
		_delete_selected()
		get_viewport().set_input_as_handled()
		return

	# F frame selection
	if k.keycode == hotkeys["frame"]:
		_frame_selection()
		get_viewport().set_input_as_handled()
		return

	# G toggle grid
	if k.keycode == hotkeys["grid"] and not ctrl:
		grid_check.button_pressed = not grid_check.button_pressed
		get_viewport().set_input_as_handled()
		return

	# W toggle wireframe
	if k.keycode == hotkeys["wireframe"] and not ctrl:
		wire_check.button_pressed = not wire_check.button_pressed
		get_viewport().set_input_as_handled()
		return

	# Arrow keys move selected parts relative to camera
	if k.keycode in [hotkeys["move_up"], hotkeys["move_down"], hotkeys["move_left"], hotkeys["move_right"]] and not ctrl:
		var cam_basis := viewport.camera.global_transform.basis
		var forward := Vector3(-cam_basis.z.x, 0, -cam_basis.z.z).normalized()
		var right := Vector3(cam_basis.x.x, 0, cam_basis.x.z).normalized()
		var step := viewport.snap_size if viewport.snap_enabled else 0.1
		if shift:
			step *= 5
		var delta := Vector3.ZERO
		if k.keycode == hotkeys["move_up"]:
			delta = forward * step
		elif k.keycode == hotkeys["move_down"]:
			delta = -forward * step
		elif k.keycode == hotkeys["move_left"]:
			delta = -right * step
		elif k.keycode == hotkeys["move_right"]:
			delta = right * step
		viewport.move_selected_by(delta)
		_update_properties_from_selection()
		get_viewport().set_input_as_handled()
		return

func _delete_selected():
	var before_del := _snapshot_asset()
	var ids = viewport.selected_indices
	if ids.is_empty():
		return
	ids.sort()
	ids.reverse()
	for i in ids:
		if i >= 0 and i < asset.parts.size():
			asset.parts.remove_at(i)
	viewport.deselect()
	viewport.set_asset(asset)
	_refresh_asset_list()
	_refresh_hierarchy()
	_push_command(before_del, _snapshot_asset(), "Delete")
	_log("Deleted parts")

func _frame_selection():
	var ids = viewport.selected_indices
	if ids.is_empty():
		return
	var center := Vector3.ZERO
	var count := 0
	for i in ids:
		if i < viewport.part_nodes.size() and is_instance_valid(viewport.part_nodes[i]):
			center += viewport.part_nodes[i].position
			count += 1
	if count == 0:
		return
	center /= count
	viewport.pan_offset = center
	viewport._update_camera()

