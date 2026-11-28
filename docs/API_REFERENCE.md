# API Reference (Core)

## Data

### `MeshyAssetData` (`core/data/asset_data.gd`)
- `asset_name: String`
- `parts: Array` of `MeshyPartData`
- `material_slots: Array` of `MeshyMaterialSlot`
- `add_part(part)`, `add_material_slot(slot)`, `get_material_slot(index)`

### `MeshyPartData` (`core/data/part_data.gd`)
- `part_name: String`
- `mesh: ArrayMesh`
- `transform: Transform3D`
- `material_slot: int`
- `visible: bool`
- `parent_index: int`
- `generator_params: Dictionary`

### `MeshyMaterialSlot` (`core/data/material_slot.gd`)
- `albedo_color`, `roughness`, `metallic`
- `albedo_texture`, `roughness_texture`, `normal_texture`, `height_texture`
- `build_material() -> StandardMaterial3D`

### `MeshyExportOptions` (`core/data/export_options.gd`)
- `scale_factor`, `y_up`, `embed_textures`, `separate_textures`, `generate_collision`, `collision_type`, `output_name`

## Mesh

### `MeshyMeshUtils` (`core/mesh_utils.gd`)
- `recalculate_normals(mesh, smooth) -> ArrayMesh`
- `combine_parts(parts) -> ArrayMesh`
- `apply_transform(mesh, xf) -> ArrayMesh`

### `MeshyBoxBuilder` (`core/mesh_builders/box_builder.gd`)
- `build(size: Vector3, bevel: float) -> ArrayMesh` (truncated box)

### `MeshyLogBuilder` (`core/mesh_builders/log_builder.gd`)
- `build(length, radius, segments, taper) -> ArrayMesh`

### `MeshyPrimitiveBuilders` (`core/mesh_builders/primitive_builders.gd`)
- `plank/beam/stone_block/crate(size, bevel)`
- `log/post/torch(length, radius, segments)`
- `shield(radius, thickness)`

## Texture

### `MeshyTextureGenerator` (`core/texture/texture_generator.gd`)
- Nested `Params` class with all texture controls.
- `generate(params) -> Dictionary` keys: `albedo`, `roughness`, `height`, `normal` (Images).

### `MeshyTextureImporter` (`core/texture/texture_importer.gd`)
- `import_image(path) -> Texture2D`

## Export

### `MeshyExporters` (`core/export/exporters.gd`)
- `build_export_node(asset, opts) -> Node3D`
- `export_gltf(asset, opts, path) -> int`
- `export_tres(asset, opts, path) -> int`
- `export_obj(asset, opts, path) -> int`
- `export_fbx_hook(asset, opts, glb_path, cli_command) -> int`

## UI

### `MeshyViewport` (`app/viewport_3d.gd`)
- `set_asset(asset)`, `clear_parts()`, `set_preview_mesh(mesh, mat)`, `clear_preview()`
- `select_part(index)`, `deselect()`, `get_selected_transform()`, `get_preview_transform()`
- `set_wireframe`, `set_flat_shaded`, `set_grid`, `set_lighting_preset`, `apply_material`
- Properties: `snap_enabled`, `snap_size`, `selected_index`, `selected_preview`
- Signals: `part_selected(index)`, `part_moved(index, transform)`

### `DockRegion` (`app/dock_region.gd`)
- Extends `TabContainer`; drag-and-drop dock reparenting.

### `HierarchyTree` (`app/hierarchy_tree.gd`)
- Extends `Tree`; drag-and-drop reparenting.
- Signal: `reparent_requested(child_index, new_parent_index)`
## See Also

- [Architecture](ARCHITECTURE.md)
- [Development Guide](DEVELOPMENT.md)
