# Architecture

Meshy is split into three layers to keep domain logic reusable.

## Folder Layout

```
Meshy/
  project.godot
  icon.svg
  core/                      # Domain logic (no SceneTree/EditorInterface deps)
    data/
      asset_data.gd          # MeshyAssetData
      part_data.gd           # MeshyPartData (incl. parent_index)
      material_slot.gd       # MeshyMaterialSlot
      export_options.gd      # MeshyExportOptions
    mesh_builders/
      box_builder.gd         # MeshyBoxBuilder (truncated box)
      log_builder.gd         # MeshyLogBuilder (cylinder)
      primitive_builders.gd  # MeshyPrimitiveBuilders (plank/beam/.../empty)
    texture/
      texture_generator.gd   # MeshyTextureGenerator (+ Params)
      texture_importer.gd    # MeshyTextureImporter
    export/
      exporters.gd           # MeshyExporters
    mesh_utils.gd            # MeshyMeshUtils (normals, combine, transform)
  app/                       # Standalone desktop UI
    main.gd                  # App controller, docks, windows, menus
    main.tscn
    viewport_3d.gd           # MeshyViewport (3D view, picking, gizmo)
    dock_region.gd           # DockRegion (tabbed dock container)
    hierarchy_tree.gd        # HierarchyTree (drag-and-drop reparenting)
    start_menu.gd            # StartMenu (launch screen)
  addons/
    meshy_editor/            # Thin EditorPlugin adapter (future)
      plugin.cfg
      plugin.gd
      dock.gd
  docs/                      # Documentation (this folder)
  assets/fonts/              # Bundled Chakra Petch font
  .github/workflows/         # Release automation
  tests/                     # Headless smoke tests
```

## Layer Rules

- **`core/`** must not reference `SceneTree`, `EditorInterface`, or UI nodes. It operates on data and `Resource`/`ArrayMesh`/`Image`.
- **`app/`** owns all UI, input, windows, docks, and viewport nodes. It calls into `core/` for generation/export.
- **`addons/meshy_editor/`** is a thin adapter that reuses `core/` classes; it must not duplicate logic.

## Data Flow

```
User input (app/main.gd)
   -> MeshyPrimitiveBuilders / MeshyTextureGenerator (core)
   -> MeshyAssetData (parts + transforms + material slots)
   -> MeshyViewport (scene nodes, selection, gizmo)
   -> MeshyExporters (glTF/OBJ/TRES/collision)
```

## Key Classes

| Class | File | Purpose |
|---|---|---|
| `MeshyAssetData` | `core/data/asset_data.gd` | Asset container: parts + material slots |
| `MeshyPartData` | `core/data/part_data.gd` | Part: mesh, transform, material slot, parent index |
| `MeshyMaterialSlot` | `core/data/material_slot.gd` | Material params + texture refs; builds `StandardMaterial3D` |
| `MeshyExportOptions` | `core/data/export_options.gd` | Export settings |
| `MeshyMeshUtils` | `core/mesh_utils.gd` | Normal recalc, combine, transform |
| `MeshyBoxBuilder` | `core/mesh_builders/box_builder.gd` | Truncated (corner-beveled) box |
| `MeshyLogBuilder` | `core/mesh_builders/log_builder.gd` | Cylinder (logs/posts) |
| `MeshyPrimitiveBuilders` | `core/mesh_builders/primitive_builders.gd` | High-level part generators |
| `MeshyTextureGenerator` | `core/texture/texture_generator.gd` | Procedural stylized textures |
| `MeshyTextureImporter` | `core/texture/texture_importer.gd` | Load PNG/JPG/WebP from disk |
| `MeshyExporters` | `core/export/exporters.gd` | GLTF/OBJ/TRES/collision/FBX hook |
| `MeshyViewport` | `app/viewport_3d.gd` | 3D view, picking, gizmo, lighting |

## Hierarchy & Transforms

- `MeshyPartData.parent_index` (default -1) defines the parent part.
- Transforms are stored as **world-space** `Transform3D` for every part.
- The viewport and exporters rebuild the node tree from `parent_index` and apply `global_transform`, letting Godot compute locals.
## Related

The GitHub wiki mirrors these docs: https://github.com/255-Ping/Meshy/wiki

## See Also

- [User Guide](USER_GUIDE.md)
- [Development Guide](DEVELOPMENT.md)
- [API Reference](API_REFERENCE.md)
- [README](../README.md)
