class_name MeshyAssetData
extends Resource

@export var asset_name: String = "Untitled"
@export var parts: Array = []
@export var material_slots: Array = []

func add_part(part: MeshyPartData) -> void:
	parts.append(part)

func add_material_slot(slot: MeshyMaterialSlot) -> MeshyMaterialSlot:
	material_slots.append(slot)
	return slot

func get_material_slot(index: int) -> MeshyMaterialSlot:
	if index >= 0 and index < material_slots.size():
		return material_slots[index]
	return null
