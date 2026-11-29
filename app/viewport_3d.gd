extends Control
class_name MeshyViewport

signal part_selected(index: int)
signal part_moved(index: int, transform: Transform3D)
signal interaction_started
signal interaction_ended

var subviewport_container: SubViewportContainer
var subviewport: SubViewport
var scene_root: Node3D
var camera: Camera3D
var mesh_instance: MeshInstance3D
var grid_instance: MeshInstance3D
var light: DirectionalLight3D
var env: WorldEnvironment
var point_lights: Array = []

var orbit_yaw := 45.0
var orbit_pitch := 30.0
var orbit_distance := 2.6
var pan_offset := Vector3.ZERO

var wireframe_material: ShaderMaterial
var wireframe_enabled := false
var flat_shaded := false
var grid_enabled := true
var snap_enabled := false
var snap_size := 0.25
var rotate_snap_enabled := false
var rotate_snap_step := 15.0
var scale_snap_enabled := false
var scale_snap_step := 0.25
var grid_size := 10
var grid_follow := false
var dir_color := Color(1.0, 0.95, 0.85)
var amb_color := Color(0.5, 0.55, 0.6)
var bg_color := Color(0.35, 0.45, 0.6)
var dir_energy := 1.2
var amb_energy := 0.5

var current_mesh: ArrayMesh
var current_material: Material

# Multi-part scene
var part_nodes: Array = []
var selected_index: int = -1
var selected_indices: Array = []
var selected_preview: bool = false
var preview_node: MeshInstance3D = null
var dragging_part: bool = false
var dragging_gizmo: bool = false
var drag_axis: int = -1
var drag_plane_y: float = 0.0
var drag_offset: Vector3 = Vector3.ZERO
var drag_start_mouse: Vector2 = Vector2.ZERO
var drag_start_pos: Vector3 = Vector3.ZERO
var drag_start_basis: Basis = Basis.IDENTITY
var drag_start_scale: Vector3 = Vector3.ONE
var highlight_material: StandardMaterial3D

# Gizmo
var gizmo_root: Node3D
var gizmo_handles: Array = []
var hovered_gizmo: MeshInstance3D = null  # MeshInstance3D

func _ready():
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_setup_ui()

func _setup_ui():
	subviewport_container = SubViewportContainer.new()
	subviewport_container.stretch = true
	subviewport_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	subviewport_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	subviewport_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	subviewport_container.gui_input.connect(_on_gui_input)
	gui_input.connect(_on_gui_input)
	subviewport_container.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(subviewport_container)

	subviewport = SubViewport.new()
	subviewport.size = Vector2i(1024, 768)
	subviewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	subviewport_container.add_child(subviewport)

	var world_3d := World3D.new()
	subviewport.world_3d = world_3d

	scene_root = Node3D.new()
	subviewport.add_child(scene_root)

	camera = Camera3D.new()
	scene_root.add_child(camera)
	_update_camera()

	light = DirectionalLight3D.new()
	light.shadow_enabled = true
	scene_root.add_child(light)

	env = WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.18, 0.2, 0.22)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.4, 0.42, 0.45)
	e.ambient_light_energy = 0.6
	env.environment = e
	scene_root.add_child(env)

	grid_instance = MeshInstance3D.new()
	_build_grid()
	scene_root.add_child(grid_instance)

	for i in range(2):
		var pl := OmniLight3D.new()
		pl.visible = false
		scene_root.add_child(pl)
		point_lights.append(pl)

	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode unshaded, wireframe;
void fragment() {
	ALBEDO = vec3(0.3, 0.9, 0.4);
}
"""
	wireframe_material = ShaderMaterial.new()
	wireframe_material.shader = sh

	highlight_material = StandardMaterial3D.new()
	highlight_material.albedo_color = Color(1.0, 0.8, 0.1, 0.2)
	highlight_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	highlight_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	# Gizmo
	gizmo_root = Node3D.new()
	gizmo_root.visible = false
	scene_root.add_child(gizmo_root)
	_build_gizmo()

	set_lighting_preset("daylight")

func _build_grid():
	var im := ImmediateMesh.new()
	im.surface_begin(Mesh.PRIMITIVE_LINES)
	var step := 1.0
	for i in range(-grid_size, grid_size + 1):
		var t := float(i) * step
		im.surface_add_vertex(Vector3(t, 0, -grid_size))
		im.surface_add_vertex(Vector3(t, 0, grid_size))
		im.surface_add_vertex(Vector3(-grid_size, 0, t))
		im.surface_add_vertex(Vector3(grid_size, 0, t))
	im.surface_end()
	grid_instance.mesh = im
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.35, 0.38, 0.4)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color.a = 0.5
	grid_instance.material_override = mat

func _build_gizmo():
	gizmo_handles.clear()
	var colors := [Color(0.9,0.2,0.2), Color(0.2,0.9,0.2), Color(0.2,0.4,0.95)]
	for i in range(3):
		# shaft
		var shaft := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.04
		cyl.bottom_radius = 0.04
		cyl.height = 0.7
		shaft.mesh = cyl
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.no_depth_test = true
		mat.albedo_color = colors[i]
		shaft.material_override = mat
		shaft.set_meta("axis", i)
		shaft.set_meta("mode", "translate")
		shaft.set_meta("base_color", colors[i])
		gizmo_root.add_child(shaft)
		gizmo_handles.append(shaft)
		# tip cone
		var tip := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = 0.1
		cone.height = 0.25
		tip.mesh = cone
		tip.material_override = mat
		tip.set_meta("axis", i)
		tip.set_meta("mode", "translate")
		tip.set_meta("base_color", colors[i])
		gizmo_root.add_child(tip)
		gizmo_handles.append(tip)
		# scale handle (cube) at end
		var sh := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.18,0.18,0.18)
		sh.mesh = box
		var smat := StandardMaterial3D.new()
		smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		smat.no_depth_test = true
		smat.albedo_color = Color(1,1,0.2)
		sh.material_override = smat
		sh.set_meta("axis", i)
		sh.set_meta("mode", "scale")
		sh.set_meta("base_color", Color(1,1,0.2))
		gizmo_root.add_child(sh)
		gizmo_handles.append(sh)

	# Position/orient
	for i in range(3):
		var axis: Vector3 = [Vector3.RIGHT, Vector3.UP, Vector3.FORWARD][i]
		var shaft: MeshInstance3D = gizmo_handles[i*3]
		var tip: MeshInstance3D = gizmo_handles[i*3+1]
		var sh: MeshInstance3D = gizmo_handles[i*3+2]
		shaft.position = axis * 0.35
		tip.position = axis * 0.82
		sh.position = axis * 1.0
		if i == 0:
			shaft.rotation_degrees = Vector3(0,0,-90)
			tip.rotation_degrees = Vector3(0,0,-90)
		elif i == 2:
			shaft.rotation_degrees = Vector3(-90,0,0)
			tip.rotation_degrees = Vector3(-90,0,0)

	# Rotate rings
	for i in range(3):
		var ring := MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = 0.42
		torus.outer_radius = 0.46
		ring.mesh = torus
		var rmat := StandardMaterial3D.new()
		rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		rmat.no_depth_test = true
		rmat.albedo_color = [Color(0.2,0.9,0.9), Color(0.9,0.3,0.9), Color(0.9,0.9,0.2)][i]
		ring.material_override = rmat
		ring.set_meta("axis", i)
		ring.set_meta("mode", "rotate")
		ring.set_meta("base_color", [Color(0.2,0.9,0.9), Color(0.9,0.3,0.9), Color(0.9,0.9,0.2)][i])
		gizmo_root.add_child(ring)
		gizmo_handles.append(ring)
	gizmo_handles[9].rotation_degrees = Vector3(0, 0, 90)
	gizmo_handles[10].rotation_degrees = Vector3(0, 0, 0)
	gizmo_handles[11].rotation_degrees = Vector3(90, 0, 0)

func _update_camera():
	if camera == null:
		return
	var yaw := deg_to_rad(orbit_yaw)
	var pitch := deg_to_rad(orbit_pitch)
	var dir := Vector3(cos(pitch) * sin(yaw), sin(pitch), cos(pitch) * cos(yaw))
	camera.position = pan_offset + dir * orbit_distance
	camera.look_at(pan_offset, Vector3.UP)

func _on_gui_input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				# Gizmo pick first
				var giz: Variant = _pick_gizmo(event.position)
				if giz != null and (selected_index >= 0 or selected_preview):
					var axis: int = giz["axis"]
					var mode: String = giz["mode"]
					dragging_gizmo = true
					dragging_part = true
					drag_axis = axis
					set_meta("drag_mode", mode)
					emit_signal("interaction_started")
					drag_start_mouse = event.position
					if selected_index >= 0 and selected_index < part_nodes.size():
						drag_start_basis = part_nodes[selected_index].transform.basis
					elif preview_node and is_instance_valid(preview_node):
						drag_start_basis = preview_node.transform.basis
					var _node = null
					if selected_index >= 0 and selected_index < part_nodes.size():
						_node = part_nodes[selected_index]
						drag_start_pos = _node.position
						drag_start_scale = _node.scale
					elif preview_node and is_instance_valid(preview_node):
						_node = preview_node
						drag_start_pos = preview_node.position
						drag_start_scale = preview_node.scale
					return
				var idx := _pick_part(event.position)
				if idx >= 0:
					select_part(idx, event.shift_pressed)
					emit_signal("interaction_started")
					dragging_part = true
					drag_axis = -1
					if idx < part_nodes.size():
						drag_plane_y = part_nodes[idx].position.y
						var hit: Variant = _raycast_ground(event.position, drag_plane_y)
						if hit != null:
							drag_offset = part_nodes[idx].position - hit
				elif idx == -2 and preview_node and is_instance_valid(preview_node):
					emit_signal("interaction_started")
					_clear_all_highlights()
					# select preview
					selected_preview = true
					preview_node.material_overlay = highlight_material
					_add_outline(preview_node)
					gizmo_root.visible = true
					gizmo_root.position = preview_node.position
					_scale_gizmo_to_node(preview_node)
					dragging_part = true
					drag_axis = -1
					drag_plane_y = preview_node.position.y
					var hit: Variant = _raycast_ground(event.position, drag_plane_y)
					if hit != null:
						drag_offset = preview_node.position - hit
				else:
					# Clicking empty space keeps the current selection; orbit instead.
					set_meta("dragging", true)
			else:
				dragging_part = false
				dragging_gizmo = false
				drag_axis = -1
				set_meta("dragging", false)
				emit_signal("interaction_ended")
		elif event.button_index == MOUSE_BUTTON_MIDDLE:
			set_meta("panning", event.pressed)
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP:
			orbit_distance = max(0.5, orbit_distance - 0.3)
			_update_camera()
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			orbit_distance += 0.3
			_update_camera()
	elif event is InputEventMouseMotion:
		if dragging_part:
			if dragging_gizmo and drag_axis >= 0:
				var mode: String = get_meta("drag_mode", "translate")
				if mode == "scale":
					_drag_scale(event.position)
				elif mode == "rotate":
					_drag_rotate(event.position)
				else:
					_drag_axis(event.position)
			elif selected_index >= 0 and selected_index < part_nodes.size():
				var hit: Variant = _raycast_ground(event.position, drag_plane_y)
				if hit != null:
					part_nodes[selected_index].position = _drag_snap(hit + drag_offset)
					emit_signal("part_moved", selected_index, part_nodes[selected_index].transform)
			elif preview_node and is_instance_valid(preview_node):
				var hit: Variant = _raycast_ground(event.position, drag_plane_y)
				if hit != null:
					preview_node.position = _drag_snap(hit + drag_offset)
		elif get_meta("dragging", false):
			orbit_yaw -= event.relative.x * 0.5
			orbit_pitch = clamp(orbit_pitch + event.relative.y * 0.5, -89.0, 89.0)
			_update_camera()
		elif get_meta("panning", false):
			var right := camera.global_transform.basis.x
			var up := camera.global_transform.basis.y
			pan_offset -= (right * event.relative.x + up * -event.relative.y) * 0.01 * orbit_distance
			_update_camera()
		else:
			_update_gizmo_hover(event.position)

func _drag_axis(mouse_pos: Vector2):
	var node = null
	if selected_index >= 0 and selected_index < part_nodes.size():
		node = part_nodes[selected_index]
	elif selected_preview and preview_node and is_instance_valid(preview_node):
		node = preview_node
	if node == null:
		return
	var axis_vec := Vector3.ZERO
	match drag_axis:
		0: axis_vec = Vector3.RIGHT
		1: axis_vec = Vector3.UP
		2: axis_vec = Vector3.FORWARD
	var rd = _ray_from_screen(mouse_pos)
	var origin: Vector3 = rd[0]
	var dir: Vector3 = rd[1]
	var p0: Vector3 = drag_start_pos
	var w: Vector3 = origin - p0
	var a_dot_d := axis_vec.dot(dir)
	var denom := 1.0 - a_dot_d * a_dot_d
	if abs(denom) < 1e-6:
		return
	var t := (axis_vec.dot(w) - w.dot(dir) * a_dot_d) / denom
	node.position = _drag_snap(p0 + axis_vec * t)
	if selected_index >= 0 and selected_index < part_nodes.size():
		emit_signal("part_moved", selected_index, node.transform)

func _update_gizmo_hover(pos: Vector2):
	if not gizmo_root.visible:
		if hovered_gizmo:
			_clear_gizmo_hover()
		return
	var giz: Variant = _pick_gizmo(pos)
	var handle: MeshInstance3D = giz["handle"] if giz != null and giz is Dictionary and giz.has("handle") else null
	if handle == hovered_gizmo:
		return
	_clear_gizmo_hover()
	hovered_gizmo = handle
	if hovered_gizmo and is_instance_valid(hovered_gizmo):
		var base: Color = hovered_gizmo.get_meta("base_color", Color(1,1,1))
		var mat = hovered_gizmo.material_override
		if mat is StandardMaterial3D:
			mat.albedo_color = base.lightened(0.45)
		hovered_gizmo.scale = Vector3.ONE * 1.35

func _clear_gizmo_hover():
	if hovered_gizmo and is_instance_valid(hovered_gizmo):
		var base: Color = hovered_gizmo.get_meta("base_color", Color(1,1,1))
		var mat = hovered_gizmo.material_override
		if mat is StandardMaterial3D:
			mat.albedo_color = base
		hovered_gizmo.scale = Vector3.ONE
	hovered_gizmo = null

func _drag_rotate(mouse_pos: Vector2):
	var node = null
	if selected_index >= 0 and selected_index < part_nodes.size():
		node = part_nodes[selected_index]
	elif selected_preview and preview_node and is_instance_valid(preview_node):
		node = preview_node
	if node == null:
		return
	var delta_px := mouse_pos - drag_start_mouse
	var axis := Vector3.ZERO
	var px := 0.0
	match drag_axis:
		0:
			axis = Vector3.RIGHT
			px = delta_px.y
		1:
			axis = Vector3.UP
			px = delta_px.x
		2:
			axis = Vector3.FORWARD
			px = delta_px.y
	var angle := deg_to_rad(px * 0.5)
	if rotate_snap_enabled and rotate_snap_step > 0:
		var deg := rad_to_deg(angle)
		deg = round(deg / rotate_snap_step) * rotate_snap_step
		angle = deg_to_rad(deg)
	var sc := Vector3(drag_start_basis.x.length(), drag_start_basis.y.length(), drag_start_basis.z.length())
	var rb: Basis = drag_start_basis
	rb.x = rb.x.normalized()
	rb.y = rb.y.normalized()
	rb.z = rb.z.normalized()
	var new_basis := (Basis(axis, angle) * rb).scaled(sc)
	node.transform = Transform3D(new_basis, node.position)
	if selected_index >= 0 and selected_index < part_nodes.size():
		emit_signal("part_moved", selected_index, node.transform)

func _drag_scale(mouse_pos: Vector2):
	var node = null
	if selected_index >= 0 and selected_index < part_nodes.size():
		node = part_nodes[selected_index]
	elif selected_preview and preview_node and is_instance_valid(preview_node):
		node = preview_node
	if node == null:
		return
	var axis_vec := Vector3.ZERO
	match drag_axis:
		0: axis_vec = Vector3.RIGHT
		1: axis_vec = Vector3.UP
		2: axis_vec = Vector3.FORWARD
	var rd = _ray_from_screen(mouse_pos)
	var origin: Vector3 = rd[0]
	var dir: Vector3 = rd[1]
	var p0: Vector3 = drag_start_pos
	var w: Vector3 = origin - p0
	var a_dot_d := axis_vec.dot(dir)
	var denom := 1.0 - a_dot_d * a_dot_d
	if abs(denom) < 1e-6:
		return
	var t := (axis_vec.dot(w) - w.dot(dir) * a_dot_d) / denom
	var sc: Vector3 = drag_start_scale
	var delta: float = t
	if scale_snap_enabled and scale_snap_step > 0:
		delta = round(delta / scale_snap_step) * scale_snap_step
	match drag_axis:
		0: sc.x = max(0.01, drag_start_scale.x + delta)
		1: sc.y = max(0.01, drag_start_scale.y + delta)
		2: sc.z = max(0.01, drag_start_scale.z + delta)
	node.scale = sc
	if selected_index >= 0 and selected_index < part_nodes.size():
		emit_signal("part_moved", selected_index, node.transform)

func _viewport_pos(screen_pos: Vector2) -> Vector2:
	if subviewport_container.size.x <= 0 or subviewport_container.size.y <= 0:
		return screen_pos
	return screen_pos * (Vector2(subviewport.size) / subviewport_container.size)

func _ray_from_screen(screen_pos: Vector2):
	var vp_pos := _viewport_pos(screen_pos)
	var origin := camera.project_ray_origin(vp_pos)
	var dir := camera.project_ray_normal(vp_pos)
	return [origin, dir]

func _raycast_ground(screen_pos: Vector2, plane_y: float):
	var rd = _ray_from_screen(screen_pos)
	var origin: Vector3 = rd[0]
	var dir: Vector3 = rd[1]
	if abs(dir.y) < 1e-6:
		return null
	var t := (plane_y - origin.y) / dir.y
	if t < 0:
		return null
	return origin + dir * t

func _pick_gizmo(screen_pos: Vector2) -> Variant:
	if not gizmo_root.visible:
		return -1
	var rd = _ray_from_screen(screen_pos)
	var origin: Vector3 = rd[0]
	var dir: Vector3 = rd[1]
	for i in range(gizmo_handles.size()):
		var h: MeshInstance3D = gizmo_handles[i]
		var aabb := h.get_aabb()
		var inv := h.global_transform.affine_inverse()
		var local_origin := inv * origin
		var local_dir := (inv.basis * dir).normalized()
		var inter: Variant = aabb.intersects_ray(local_origin, local_dir)
		if inter is Vector3:
			return {"axis": h.get_meta("axis"), "mode": h.get_meta("mode"), "handle": h}
	return null

func _pick_part(screen_pos: Vector2) -> int:
	var rd = _ray_from_screen(screen_pos)
	var origin: Vector3 = rd[0]
	var dir: Vector3 = rd[1]
	var best_idx := -1
	var best_dist := INF
	for i in range(part_nodes.size()):
		var node: Node3D = part_nodes[i]
		if node == null:
			continue
		var target: Node3D = node
		if node is MeshInstance3D:
			pass
		else:
			var picker := node.get_node_or_null("Picker")
			if picker is MeshInstance3D:
				target = picker
		if not (target is MeshInstance3D):
			continue
		var mi: MeshInstance3D = target
		var aabb := mi.get_aabb()
		var inv := mi.global_transform.affine_inverse()
		var local_origin := inv * origin
		var local_dir := (inv.basis * dir).normalized()
		var inter: Variant = aabb.intersects_ray(local_origin, local_dir)
		if inter is Vector3:
			var hit_point: Vector3 = inter
			var world_pt: Vector3 = mi.global_transform * hit_point
			var dist := origin.distance_to(world_pt)
			if dist < best_dist:
				best_dist = dist
				best_idx = i
	# preview node
	if preview_node and is_instance_valid(preview_node):
		var aabb := preview_node.get_aabb()
		var inv := preview_node.global_transform.affine_inverse()
		var local_origin := inv * origin
		var local_dir := (inv.basis * dir).normalized()
		var inter: Variant = aabb.intersects_ray(local_origin, local_dir)
		if inter is Vector3:
			var hit_point: Vector3 = inter
			var world_pt: Vector3 = preview_node.global_transform * hit_point
			var dist := origin.distance_to(world_pt)
			if dist < best_dist:
				best_idx = -2
	return best_idx

# Public API
func set_asset(asset):
	clear_parts()
	if asset == null:
		return
	# Create nodes
	var nodes: Array = []
	for i in range(asset.parts.size()):
		var pd = asset.parts[i]
		if pd == null or not pd.visible:
			nodes.append(null)
			continue
		var node: Node3D
		if pd.mesh == null:
			node = Node3D.new()
			node.set_meta("is_empty", true)
			var picker := MeshInstance3D.new()
			picker.name = "Picker"
			var box := BoxMesh.new()
			box.size = Vector3(0.15, 0.15, 0.15)
			picker.mesh = box
			var mat := StandardMaterial3D.new()
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mat.albedo_color = Color(0.9, 0.9, 0.2, 0.0)
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			picker.material_override = mat
			node.add_child(picker)
		else:
			var mi := MeshInstance3D.new()
			mi.mesh = pd.mesh
			if asset.material_slots.size() > 0:
				var slot = asset.get_material_slot(pd.material_slot)
				if slot == null and asset.material_slots.size() > 0:
					slot = asset.material_slots[0]
				if slot:
					mi.material_override = slot.build_material()
			node = mi
		node.transform = pd.transform
		node.set_meta("part_index", i)
		scene_root.add_child(node)
		nodes.append(node)
	part_nodes = nodes
	# Parenting based on parent_index
	for i in range(asset.parts.size()):
		var pd = asset.parts[i]
		if pd == null:
			continue
		if pd.parent_index >= 0 and pd.parent_index < part_nodes.size():
			var parentNode = part_nodes[pd.parent_index]
			var childNode = part_nodes[i]
			if parentNode and childNode and parentNode != childNode:
				# reparent keeping world transform
				var world_xf = childNode.global_transform
				childNode.get_parent().remove_child(childNode)
				parentNode.add_child(childNode)
				childNode.global_transform = world_xf
	# Remove nulls from part_nodes? Keep alignment with asset indices; null placeholders
	# but part_nodes size must match asset.parts for indexing. Keep nulls.

func clear_parts():
	for n in part_nodes:
		if is_instance_valid(n):
			n.queue_free()
	part_nodes.clear()
	selected_index = -1
	if preview_node and is_instance_valid(preview_node):
		preview_node.queue_free()
		preview_node = null
	gizmo_root.visible = false

func set_preview_mesh(mesh: ArrayMesh, mat: Material = null):
	if preview_node and is_instance_valid(preview_node):
		preview_node.queue_free()
		preview_node = null
	if mesh == null:
		return
	preview_node = MeshInstance3D.new()
	preview_node.mesh = mesh
	if mat:
		preview_node.material_override = mat
	scene_root.add_child(preview_node)
	preview_node.position = Vector3.ZERO

func clear_preview():
	if preview_node and is_instance_valid(preview_node):
		preview_node.queue_free()
	preview_node = null

func _highlight_node(node: Node3D, on: bool):
	if not is_instance_valid(node):
		return
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node
		mi.material_overlay = highlight_material if on else null
		if on:
			_add_outline(mi)
		else:
			_remove_outline(mi)
	else:
		var picker := node.get_node_or_null("Picker")
		if picker is MeshInstance3D:
			var pm: MeshInstance3D = picker
			pm.material_override = highlight_material if on else null

func select_part(index: int, additive: bool = false):
	if not additive:
		selected_indices.clear()
		_clear_all_highlights()
		for n in part_nodes:
			_highlight_node(n, false)
		if preview_node and is_instance_valid(preview_node):
			preview_node.material_overlay = null
			_remove_outline(preview_node)
		selected_preview = false
	if index >= 0 and index < part_nodes.size():
		if not selected_indices.has(index):
			selected_indices.append(index)
		selected_index = index
		_highlight_node(part_nodes[index], true)
		gizmo_root.visible = true
		gizmo_root.position = part_nodes[index].position
		_scale_gizmo_to_node(part_nodes[index])
		emit_signal("part_selected", index)
	else:
		selected_index = -1
		gizmo_root.visible = false

func deselect():
	_clear_all_highlights()
	for n in part_nodes:
		_highlight_node(n, false)
	if preview_node and is_instance_valid(preview_node):
		preview_node.material_overlay = null
		_remove_outline(preview_node)
	selected_index = -1
	selected_indices.clear()
	selected_preview = false
	gizmo_root.visible = false
	emit_signal("part_selected", -1)

func select_all():
	_clear_all_highlights()
	selected_indices.clear()
	for i in range(part_nodes.size()):
		var n = part_nodes[i]
		if is_instance_valid(n):
			selected_indices.append(i)
			_highlight_node(n, true)
	if selected_indices.size() > 0:
		selected_index = selected_indices[0]
		gizmo_root.visible = true
		gizmo_root.position = part_nodes[selected_index].position
		_scale_gizmo_to_node(part_nodes[selected_index])
		emit_signal("part_selected", selected_index)
	else:
		selected_index = -1

func move_selected_by(delta: Vector3):
	for i in selected_indices:
		if i < 0 or i >= part_nodes.size():
			continue
		var n = part_nodes[i]
		if is_instance_valid(n):
			n.position += delta
			emit_signal("part_moved", i, n.transform)
	if selected_preview and preview_node and is_instance_valid(preview_node):
		preview_node.position += delta

func get_selected_transform() -> Transform3D:
	if selected_index >= 0 and selected_index < part_nodes.size():
		var node = part_nodes[selected_index]
		if is_instance_valid(node):
			return node.transform
	return Transform3D.IDENTITY

func get_preview_transform() -> Transform3D:
	if preview_node and is_instance_valid(preview_node):
		return preview_node.transform
	return Transform3D.IDENTITY

# Legacy single-mesh API
func set_mesh(mesh: ArrayMesh):
	current_mesh = mesh
	if mesh_instance == null:
		mesh_instance = MeshInstance3D.new()
		scene_root.add_child(mesh_instance)
	mesh_instance.mesh = mesh
	if current_material:
		mesh_instance.material_override = current_material
	if wireframe_enabled:
		mesh_instance.material_override = wireframe_material
	_apply_mesh()

func _apply_mesh():
	if mesh_instance == null:
		return
	mesh_instance.mesh = current_mesh
	if current_material:
		mesh_instance.material_override = current_material
	if wireframe_enabled:
		mesh_instance.material_override = wireframe_material

func apply_material(mat: Material):
	current_material = mat
	_apply_mesh()

func set_wireframe(enabled: bool):
	wireframe_enabled = enabled
	# store/restore materials
	for n in part_nodes:
		if not is_instance_valid(n) or not (n is MeshInstance3D):
			continue
		if enabled:
			if not n.has_meta("orig_material"):
				n.set_meta("orig_material", n.material_override)
			n.material_override = wireframe_material
		else:
			var om = n.get_meta("orig_material") if n.has_meta("orig_material") else null
			if om != null:
				n.material_override = om
	if preview_node and is_instance_valid(preview_node):
		if enabled:
			if not preview_node.has_meta("orig_material"):
				preview_node.set_meta("orig_material", preview_node.material_override)
			preview_node.material_override = wireframe_material
		else:
			var om = preview_node.get_meta("orig_material") if preview_node.has_meta("orig_material") else null
			if om != null:
				preview_node.material_override = om
	_apply_mesh()

func set_flat_shaded(enabled: bool):
	flat_shaded = enabled
	for i in range(part_nodes.size()):
		var n = part_nodes[i]
		if not is_instance_valid(n) or not (n is MeshInstance3D) or (n as MeshInstance3D).mesh == null:
			continue
		if enabled:
			if not n.has_meta("orig_mesh"):
				n.set_meta("orig_mesh", n.mesh)
			n.mesh = MeshyMeshUtils.recalculate_normals(n.mesh, false)
		else:
			var om = n.get_meta("orig_mesh") if n.has_meta("orig_mesh") else null
			if om != null:
				n.mesh = om
	if preview_node and is_instance_valid(preview_node) and preview_node.mesh:
		if enabled:
			if not preview_node.has_meta("orig_mesh"):
				preview_node.set_meta("orig_mesh", preview_node.mesh)
			preview_node.mesh = MeshyMeshUtils.recalculate_normals(preview_node.mesh, false)
		else:
			var om = preview_node.get_meta("orig_mesh") if preview_node.has_meta("orig_mesh") else null
			if om != null:
				preview_node.mesh = om
	if current_mesh:
		var smooth := not enabled
		current_mesh = MeshyMeshUtils.recalculate_normals(current_mesh, smooth)
		_apply_mesh()

func set_grid(enabled: bool):
	grid_enabled = enabled
	if grid_instance:
		grid_instance.visible = enabled

func set_lighting_preset(preset_name: String):
	if env == null or light == null:
		return
	var e := env.environment
	match preset_name:
		"daylight":
			light.light_color = Color(1.0, 0.95, 0.85)
			light.light_energy = 1.2
			e.ambient_light_color = Color(0.5, 0.55, 0.6)
			e.ambient_light_energy = 0.5
			e.background_color = Color(0.35, 0.45, 0.6)
		"overcast":
			light.light_color = Color(0.8, 0.85, 0.9)
			light.light_energy = 0.7
			e.ambient_light_color = Color(0.45, 0.5, 0.5)
			e.ambient_light_energy = 0.7
			e.background_color = Color(0.3, 0.32, 0.35)
		"forge":
			light.light_color = Color(1.0, 0.6, 0.3)
			light.light_energy = 0.6
			e.ambient_light_color = Color(0.25, 0.2, 0.18)
			e.ambient_light_energy = 0.4
			e.background_color = Color(0.15, 0.12, 0.1)
			for pl in point_lights:
				pl.visible = true
				pl.light_color = Color(1.0, 0.5, 0.2)
				pl.light_energy = 2.0
				pl.position = Vector3(0, 1, 1)
		_:
			pass
	if preset_name != "forge":
		for pl in point_lights:
			pl.visible = false

# Update gizmo position in process
func _snap_vec(v: Vector3) -> Vector3:
	if not snap_enabled:
		return v
	return Vector3(
		round(v.x / snap_size) * snap_size,
		round(v.y / snap_size) * snap_size,
		round(v.z / snap_size) * snap_size
	)

func _add_outline(node: MeshInstance3D):
	_remove_outline(node)
	if node.mesh == null:
		return
	var outline := MeshInstance3D.new()
	outline.name = "Outline"
	outline.mesh = node.mesh
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.85, 0.1, 0.35)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.no_depth_test = false
	outline.material_override = mat
	outline.scale = Vector3.ONE * 1.02
	node.add_child(outline)

func _remove_outline(node: MeshInstance3D):
	var to_free := []
	for c in node.get_children():
		if str(c.name).begins_with("Outline"):
			c.visible = false
			to_free.append(c)
	for c in to_free:
		c.free()

func _drag_snap(v: Vector3) -> Vector3:
	if Input.is_key_pressed(KEY_SHIFT) and Input.is_key_pressed(KEY_CTRL):
		var s := 5.0
		return Vector3(round(v.x / s) * s, round(v.y / s) * s, round(v.z / s) * s)
	if Input.is_key_pressed(KEY_SHIFT):
		var s := 1.0
		return Vector3(round(v.x / s) * s, round(v.y / s) * s, round(v.z / s) * s)
	return _snap_vec(v)

func _clear_all_highlights():
	gizmo_root.visible = false
	_clear_highlights_recursive(scene_root)

func _clear_highlights_recursive(node: Node):
	var to_free := []
	for c in node.get_children():
		if c is MeshInstance3D and str(c.name).begins_with("Outline"):
				c.visible = false
				to_free.append(c)
		_clear_highlights_recursive(c)
	for c in to_free:
		c.free()

func _scale_gizmo_to_node(node: Node3D):
	if node == null or not is_instance_valid(node):
		return
	var aabb := AABB()
	if node is MeshInstance3D:
		aabb = (node as MeshInstance3D).get_aabb()
	else:
		var picker := node.get_node_or_null("Picker")
		if picker is MeshInstance3D:
			aabb = (picker as MeshInstance3D).get_aabb()
	var max_dim: float = max(aabb.size.x, max(aabb.size.y, aabb.size.z))
	var giz_scale: float = clamp(max_dim * 1.2 + 0.8, 1.0, 6.0)
	gizmo_root.scale = Vector3.ONE * giz_scale

func set_grid_size(new_size: int):
	grid_size = clampi(new_size, 2, 200)
	_build_grid()

func set_custom_lighting(p_dir: Color, p_amb: Color, p_bg: Color, p_dir_energy: float, p_amb_energy: float):
	dir_color = p_dir
	amb_color = p_amb
	bg_color = p_bg
	dir_energy = p_dir_energy
	amb_energy = p_amb_energy
	if light:
		light.light_color = dir_color
		light.light_energy = dir_energy
	if env and env.environment:
		env.environment.ambient_light_color = amb_color
		env.environment.ambient_light_energy = amb_energy
		env.environment.background_color = bg_color

func _process(_delta):
	if grid_follow and grid_instance:
		var gx: float = round(pan_offset.x) * 1.0
		var gz: float = round(pan_offset.z) * 1.0
		grid_instance.position = Vector3(gx, 0, gz)
	if gizmo_root.visible:
		if selected_index >= 0 and selected_index < part_nodes.size():
			var node = part_nodes[selected_index]
			if is_instance_valid(node):
				gizmo_root.position = node.position
				_scale_gizmo_to_node(node)
		elif selected_preview and preview_node and is_instance_valid(preview_node):
			gizmo_root.position = preview_node.position
			_scale_gizmo_to_node(preview_node)