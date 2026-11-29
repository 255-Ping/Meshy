# Meshy

**Meshy** is a standalone Godot 4 desktop application for building stylized, low-poly, modular 3D props and structures in a Valheim-inspired chunky silhouette / weathered material style.

It is designed with a **decoupled core** so that all domain logic (asset data model, mesh builders, texture generators/importers, exporters) lives in `core/` and can be reused later by an in-editor `EditorPlugin` wrapper without duplicating logic.

---

## Features

- **Standalone desktop app** with a dockable panel layout, project save/load, and responsive window behavior.
- **3D viewport** with orbit/pan/zoom camera, grid, wireframe toggle, flat vs. smooth shading, and lighting presets (daylight, overcast forest, forge/torch).
- **Modular primitives**: plank, beam, stone block, log, post, crate, shield, torch, empty point (grouping node).
- **Part hierarchy**: parts can be parented to other parts; transforms are world-space and preserved on export.
- **Selection & gizmo**: click to select, drag to move on the ground plane; X/Y/Z translation, scale, and rotate handles; move snapping to grid.
- **Stylized texture generator**: paired albedo / roughness / height-normal maps with wood grain, stone bands, edge wear, moss/dirt tinting, pixelation, and quantized shading.
- **Custom texture import**: PNG/JPG/WebP into albedo, roughness, or normal slots.
- **Export pipeline**: glTF 2.0 (`.glb`/`.gltf`), Godot native (`.tres`/`.res`), custom Wavefront (`.obj` + `.mtl` + textures), collision mesh (ConcavePolygonShape3D), and an FBX hook (GLB + optional external CLI).
- **Docks & windows**: movable/resizable/tabbed docks (drag title bars to tab/reposition), dock layout editor with saveable presets, Export/Settings/Dock Layout windows.
- **Undo/redo** for transforms, generation, deletion, parenting, properties, and textures.
- **Project save/load** (`.tres`/`.res`), start menu with recent files, autosave, and dirty indicator.
- **Grid snapping** (toggle + size; Shift = 1 unit, Shift+Ctrl = 5 units).
- **Hierarchy** with parent/child parts and empty-point pivots.
- **Selection outline** (yellow) and transform gizmo (translate, scale, rotate).

---

## Requirements

- **Godot 4.2+** (developed and tested on 4.7.2).
- Desktop platform (Linux/Windows/macOS). Uses the Forward+ renderer.

The engine binary used during development:
```
Godot_v4.7.2-stable_linux.x86_64
```

---

## Quick Start

1. Open this folder as a project in the Godot editor (`project.godot`).
2. Press **F5** (or run the main scene `res://app/main.tscn`).
3. The standalone app window opens.

Headless syntax check of a script:
```
godot --headless --check-only --script res://core/mesh_utils.gd
```

---

## Version

The current project version (from `project.godot`) is shown in the bottom-right of the status bar.

## Basic Usage

1. **Generate** a part in the *Tools* dock (choose type, set dimensions, click **Generate Part**).
2. The part is added to the scene and selected automatically. Repeat for more parts.
3. **Select** parts by clicking them in the viewport or the *Hierarchy* tree.
4. **Move** parts with the mouse (ground-plane drag) or the X/Y/Z gizmo handles; scale via the yellow scale handles.
5. **Edit properties** in the *Properties* dock (transform, material color, roughness, textures, shape).
6. **Generate Texture** in the Properties dock to create stylized maps; use **Import Albedo/Normal** for custom images.
7. **Export** via *File → Export Window* (GLB, OBJ, TRES) with scale/embed/collision options.
8. **Save** with Ctrl+S / File → Save, or **Save As...** / **Load Project** via the File menu.

### Viewport controls

| Action | Input |
|---|---|
| Orbit | Left-drag on empty space |
| Pan | Middle-drag |
| Zoom | Mouse wheel |
| Select part | Left-click on part (empty click keeps selection) |
| Add to selection | Shift-click part or tree item |
| Move part | Left-drag on part / gizmo arrow |
| Scale / Rotate | Yellow cubes / colored rings on gizmo |
| Snap | Shift = 1 unit, Shift+Ctrl = 5 units; Settings has rotation/scale snap |

### Dock layout

- Docks are resizable by dragging their split edges.
- *Docks → Dock Layout Editor* lets you show/hide docks, move a dock to any region (Left/Right/Bottom/Center), and save/load presets.
- Multiple docks in one region become tabs.

---

## Export Notes

- **GLB/GLTF**: written with `GLTFDocument`/`GLTFState`; textures embedded or extracted based on options.
- **TRES**: saves the `ArrayMesh` (plus optional separate collision `.res`).
- **OBJ**: writes `.obj`, `.mtl`, and texture PNGs.
- **FBX**: Godot cannot write FBX natively; use *Export GLB* plus the optional external CLI hook in `MeshyExporters.export_fbx_hook`.
- **Axis/scale**: scale factor option; geometry is authored Y-up.

---

## Limitations & Edge Cases

- Bevel is implemented as **corner truncation** (truncated box), not a full edge chamfer.
- UV mapping is **basic planar**; complex assets may need manual UVs.
- Empty point parts are `Node3D` pivots with an invisible picker child.
- Undo/redo covers model edits (not hotkey/dock/window settings).
- Single material override per part; multi-material sub-mesh slots are partial.
- The in-editor `EditorPlugin` adapter is a thin stub and not yet validated in-editor.

---

## Documentation

- [Architecture](docs/ARCHITECTURE.md) — folder layout, module boundaries, data flow.
- [User Guide](docs/USER_GUIDE.md) — detailed usage walkthrough.
- [Development](docs/DEVELOPMENT.md) — extending the project.
- [API Reference](docs/API_REFERENCE.md) — core classes and methods.
- [Roadmap](docs/ROADMAP.md) — known gaps and next steps.
- [Screenshots](docs/screenshots/) — historical UI snapshots.
- GitHub wiki: https://github.com/255-Ping/Meshy/wiki

---

## Font

UI uses **Chakra Petch** (SIL OFL 1.1), bundled in `assets/fonts/`.

## License

This project is licensed under the **PolyForm Noncommercial License 1.0.0** — a software-focused noncommercial license. You may use, modify, and redistribute it for noncommercial purposes; selling copies or modified versions is not permitted. See `LICENSE`.