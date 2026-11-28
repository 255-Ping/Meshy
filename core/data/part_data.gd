class_name MeshyPartData
extends Resource

@export var part_name: String = "Part"
@export var mesh: ArrayMesh
@export var transform: Transform3D = Transform3D.IDENTITY
@export var material_slot: int = -1
@export var visible: bool = true
@export var tags: PackedStringArray = PackedStringArray()
@export var parent_index: int = -1
@export var generator_params: Dictionary = {}
