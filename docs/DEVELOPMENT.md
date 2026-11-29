# Development Guide

## Running & Checking

```
# Run the app
godot --path /path/to/Meshy res://app/main.tscn

# Headless syntax check
godot --headless --check-only --script res://core/mesh_utils.gd

# Headless smoke test
godot --headless --path /path/to/Meshy --script res://tests/test_core.gd
```

## Adding a New Primitive

1. Implement a builder function returning `ArrayMesh` (use `SurfaceTool` or `ArrayMesh` arrays). Place in `core/mesh_builders/` (new file or `primitive_builders.gd`).
2. Add a `class_name` and register in `MeshyPrimitiveBuilders` if wrapping.
3. Add the type string to the `OptionButton` lists in `app/main.gd` (Tools dock and Properties shape dropdown).
4. Handle the new type in `_generate_part()` in `app/main.gd`.
5. Handle null-mesh (point) case if applicable.

## Adding a Mesh Builder

- Prefer `ArrayMesh` + `surface_add_arrays` with explicit index buffers.
- Normals: call `MeshyMeshUtils.recalculate_normals(mesh, smooth)` for flat/smooth control.
- UVs: planar mapping is acceptable; expose `uv1_scale` on the material for tiling.
- Keep builders pure (no SceneTree). Return `ArrayMesh`.

## Adding a Texture Mode

1. Add parameters to `MeshyTextureGenerator.Params`.
2. Implement pixel logic in `MeshyTextureGenerator.generate()`.
3. Expose controls in the Properties dock (or a texture window).
4. The generator must return a Dictionary with keys `albedo`, `roughness`, `height`, `normal` (all `Image`).

## Adding an Exporter

1. Add a method to `MeshyExporters` (e.g., `export_xxx`).
2. Use `build_export_node()` or `_combine_asset_mesh()` to gather geometry.
3. Respect `MeshyExportOptions` (scale, embed, collision).
4. Wire a button in the Export window and/or menu.
5. For formats Godot cannot write natively, provide a hook (see `export_fbx_hook`).

## Adding a Dock

1. Create a builder function `func _build_xxx_dock(vbox: VBoxContainer)`.
2. Create the panel: `panel = _create_dock("Title", _build_xxx_dock)`.
3. Place it: `_place_dock(panel, region)` (left/right/bottom/center).
4. Add it to the Dock Layout window list if desired.

## Adding a Window

1. Create a `Window`, set size/title, add child controls anchored full rect.
2. Connect `close_requested` to `queue_free`.
3. Call `popup_centered()`.

## Gizmo

- Gizmo handles are `MeshInstance3D` children of `gizmo_root` in `app/viewport_3d.gd`.
- Each handle stores `axis` (0/1/2) and `mode` ("translate"/"scale"/"rotate") metadata.
- `_pick_gizmo()` returns a Dictionary or null.
- Drag logic lives in `_drag_axis()` / `_drag_scale()`.

## Picking

- `_pick_part()` raycasts against each part's AABB in local space.
- Empty/point parts are `Node3D` with an invisible `Picker` mesh child.

## Conventions

- `core/` scripts must not reference `SceneTree`/`EditorInterface`/UI.
- Use `class_name` for globally referenced types; one class per file.
- Annotate variable types explicitly (Godot 4.7 treats inference warnings as errors).
- Use tabs for indentation (Godot default).
- Prefer `Resource`/`RefCounted` base classes for core data.

## Testing

- Headless smoke tests live in `tests/`.
- Run with `godot --headless --path . --script res://tests/test_core.gd`.
- Add tests for new core logic; keep them free of UI dependencies.
## See Also

- [Architecture](ARCHITECTURE.md)
- [User Guide](USER_GUIDE.md)
- [API Reference](API_REFERENCE.md)
