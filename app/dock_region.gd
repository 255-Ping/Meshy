extends TabContainer
class_name DockRegion

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	return data is PanelContainer

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	if not (data is PanelContainer):
		return
	var panel: PanelContainer = data
	if panel.get_parent() and panel.get_parent() != self:
		panel.get_parent().remove_child(panel)
	if panel.get_parent() != self:
		add_child(panel)
	var idx := panel.get_index()
	set_tab_title(idx, panel.get_meta("dock_title", panel.name))
	tabs_visible = get_child_count() > 1