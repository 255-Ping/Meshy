class_name MeshyMaterialSlot
extends Resource

@export var slot_name: String = "Material"
@export var albedo_color: Color = Color(0.6, 0.45, 0.3, 1.0)
@export var roughness: float = 0.85
@export var metallic: float = 0.0
@export var albedo_texture: Texture2D
@export var roughness_texture: Texture2D
@export var normal_texture: Texture2D
@export var height_texture: Texture2D
@export var mask_texture: Texture2D
@export var mask_strength: float = 0.5
@export var use_triplanar: bool = false

func build_material() -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = albedo_color
	mat.roughness = roughness
	mat.metallic = metallic
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	if albedo_texture:
		mat.albedo_texture = albedo_texture
	if roughness_texture:
		mat.roughness_texture = roughness_texture
	if normal_texture:
		mat.normal_enabled = true
		mat.normal_texture = normal_texture
	if use_triplanar:
		mat.uv1_triplanar = true
	return mat
