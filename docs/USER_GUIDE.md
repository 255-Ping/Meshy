# User Guide

## Start Menu

On launch, a start menu offers New Project, Open Project, recent files, Continue Autosave, Settings, and Quit.

## Panels

Tools and Properties panels use foldable sections (click the header to expand/collapse).

Shift-click adds to the selection. Settings → Viewport controls translation, rotation, and scale snapping, grid size, and an infinite follow-grid.

## Console

The bottom **Console** dock logs status messages, warnings, and errors (with color-coded levels) and auto-scrolls to the newest line. Use **Clear Console** to empty it. Type commands in the input field; `help` lists them. Up/Down cycles command history, Tab autocompletes. Examples: `select all`, `generate plank`, `move 1 0 0`, `grid off`, `export glb`.

## Viewport Controls

| Action | Input |
|---|---|
| Orbit camera | Left-drag on empty space |
| Pan camera | Middle-drag |
| Zoom | Mouse wheel |
| Select part | Left-click on part / gizmo (clicking empty space keeps selection) |
| Add to selection | Shift-click a part or tree item |
| Move part (ground plane) | Left-drag on part |
| Move along axis | Left-drag on a gizmo arrow |
| Scale along axis | Left-drag on a yellow scale handle |
| Rotate along axis | Left-drag on a colored rotate ring |
| Snap while dragging | Hold Shift (1 unit) or Shift+Ctrl (5 units) |

## Hotkeys

| Key | Action |
|---|---|
| Arrow keys | Move selected part(s) relative to camera view |
| Ctrl + Arrow keys | Orbit camera (change view direction) |
| Ctrl + A | Select all parts |
| Ctrl + S | Save (Save As if never saved) |
| Ctrl + Shift + S | Save As |
| Ctrl + S (new file) | Save As fallback |
| Ctrl + Z / Ctrl + Y | Undo / redo |
| Delete / Backspace | Delete selected parts |
| Escape / Ctrl + D | Deselect |
| F | Frame selected parts |
| G | Toggle grid |
| W | Toggle wireframe |
| Shift + Arrow | Move 5× further |

When multiple parts are selected, the Properties dock only shows fields whose values are the same across all selected parts.

Hotkeys can be rebound in **Windows → Settings Window → Hotkeys** tab.

## Generating Parts

1. Open the **Tools** dock (left).
2. Choose a part type (Plank, Beam, Stone Block, Log, Post, Crate, Shield, Torch, Empty Point).
3. Set dimensions (Size X/Y/Z, Bevel, Segments, Radius, Length).
4. Click **Generate Part**. The part is added to the scene and selected.
5. Drag it to position it, or use the gizmo handles.
6. Generate more parts to build up the asset.

## Editing Parts

- Select a part (click in viewport or Hierarchy tree).
- The **Properties** dock shows transform (position, Rot X/Y/Z, Scale X/Y/Z), material (color, roughness, textures), and shape.
- Changing transform fields updates the part live.
- **Generate Texture** creates stylized albedo/roughness/normal maps; an imported mask image can modulate the grain.
- **Import Albedo / Import Normal / Import Mask** load custom PNG/JPG/WebP.

## Hierarchy

- The **Hierarchy** dock (left, tabbed with Tools) shows the part tree.
- Drag a part onto another part in the tree to make it a child; drop onto **Scene** to make it a root part.
- **Empty Point** parts are invisible pickable pivots useful for grouping children.

## Materials & Textures

- `MeshyMaterialSlot` holds albedo color, roughness, metallic, and optional albedo/roughness/normal/height textures.
- Textures generated or imported are applied live to the viewport.

## Exporting

Use **File → Export Window**:

- **GLB**: binary glTF 2.0 (textures embedded or extracted).
- **OBJ**: `.obj` + `.mtl` + texture PNGs.
- **TRES**: Godot `ArrayMesh` resource (+ optional collision `.res`).
- Options: scale factor, embed textures, collision type (trimesh or convex), export folder.

FBX is not natively writable; use the GLB export plus the external CLI hook in `MeshyExporters.export_fbx_hook`.

## Project Save/Load

- File → Save / Save As / Load Project stores the whole asset (parts, transforms, materials) as a Godot resource.
- Export folder is chosen in the Export window and remembered.

## Docks & Windows

Default layout: Tools (tabbed with Hierarchy) on the left, Viewport in the center, Properties on the right, Console at the bottom.

- Docks are resizable (drag split edges) and tabbable (drag tabs within a region).
- **Docks → Dock Layout Editor**: show/hide docks, move a dock to any region, save a preset.
- Windows: Export, Settings, Dock Layout. Close with the window's X button. Docks can be floated with the `□` button in their title bar.

## Viewport

- Lighting presets: daylight, overcast forest, forge/torch.
- Wireframe toggle, flat vs. smooth shading, grid toggle, snap-to-grid toggle + snap size.

## Troubleshooting

- **Nothing visible in viewport**: make sure a part was generated; orbit with left-drag on empty space and zoom with the wheel.
- **Cannot see all fields in a dock**: docks scroll vertically; use the scrollbar on the right edge of the dock.
- **Part looks too dark/bright**: adjust the lighting preset (daylight/overcast/forge) in the Tools dock or Settings → Viewport.
- **Hotkeys not doing anything**: click outside text fields first; while typing in a field, hotkeys are disabled.
- **Selection highlight stuck**: press Ctrl+D or Escape to deselect.
- **Export fails**: check the Console dock for the error code/path; ensure the target directory is writable.
- **Undo/redo missing an action**: not all settings changes are undoable (hotkeys, dock layout, window sizes); model edits are.

## See Also

- [Architecture](ARCHITECTURE.md)
- [Development Guide](DEVELOPMENT.md)
- [API Reference](API_REFERENCE.md)
- [README](../README.md)
