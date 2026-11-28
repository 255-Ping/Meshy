# User Guide

## Panels

Tools and Properties panels use foldable sections (click the header to expand/collapse).

## Viewport Controls

| Action | Input |
|---|---|
| Orbit camera | Left-drag on empty space |
| Pan camera | Middle-drag |
| Zoom | Mouse wheel |
| Select part | Left-click on part / gizmo |
| Move part (ground plane) | Left-drag on part |
| Move along axis | Left-drag on a gizmo arrow |
| Scale along axis | Left-drag on a yellow scale handle |
| Snap while dragging | Hold Shift (1 unit) or Shift+Ctrl (5 units) |

## Generating Parts

1. Open the **Tools** dock (left).
2. Choose a part type (Plank, Beam, Stone Block, Log, Post, Crate, Shield, Torch, Empty Point).
3. Set dimensions (Size X/Y/Z, Bevel, Segments, Radius, Length).
4. Click **Generate Part**. A preview appears in the viewport.
5. Drag the preview to position it.
6. The part is added automatically; generate more to build up the asset.

## Editing Parts

- Select a part (click in viewport or Hierarchy tree).
- The **Properties** dock shows transform (position/rotation/scale), material (color, roughness, textures), and shape.
- Changing transform fields updates the part live.
- **Generate Texture** creates stylized albedo/roughness/normal maps.
- **Import Albedo / Import Normal** load custom PNG/JPG/WebP.

## Hierarchy

- Empty Point parts are invisible pickable pivots for grouping.
- Select a part, then Properties → Hierarchy to set a parent.

- Parts can be parented: select a part, then in Properties → Hierarchy choose a parent (or None for root).
- **Empty Point** parts are invisible markers useful as grouping pivots.
- The **Parts** dock (bottom) shows an asset part list and a Hierarchy tree.

## Materials & Textures

- `MeshyMaterialSlot` holds albedo color, roughness, metallic, and optional albedo/roughness/normal/height textures.
- Textures generated or imported are applied live to the viewport.

## Exporting

Use **File → Export Window**:

- **GLB**: binary glTF 2.0 (textures embedded or extracted).
- **OBJ**: `.obj` + `.mtl` + texture PNGs.
- **TRES**: Godot `ArrayMesh` resource (+ optional collision `.res`).
- Options: scale factor, embed textures, generate collision (ConcavePolygonShape3D).

FBX is not natively writable; use the GLB export plus the external CLI hook in `MeshyExporters.export_fbx_hook`.

## Project Save/Load

- File → Save Project / Load Project stores the whole asset (parts, transforms, materials) as a Godot resource.

## Docks & Windows

Default layout: Tools (tabbed with Hierarchy) on the left, Viewport in the center, Properties on the right, Asset Parts at the bottom.

- Docks are resizable (drag split edges) and tabbable (drag tabs within a region).
- **Docks → Dock Layout Editor**: show/hide docks, move a dock to any region, save a preset.
- Windows: Export, Settings, Dock Layout. Close with the window's X button.

## Project Save/Load

- **File → Save Project / Load Project** stores the whole `MeshyAssetData` (parts, transforms, materials) as a Godot resource (`.tres`/`.res`).

## Viewport

- Lighting presets: daylight, overcast forest, forge/torch.
- Wireframe toggle, flat vs. smooth shading, grid toggle, snap-to-grid toggle + snap size.
## See Also

- [Architecture](ARCHITECTURE.md)
- [Development Guide](DEVELOPMENT.md)
- [API Reference](API_REFERENCE.md)
- [README](../README.md)
