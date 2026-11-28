# Meshy

Standalone Godot 4 desktop app for building stylized low-poly modular Viking/survival props and structures.

## Open & Run

1. Install Godot 4.7+ (or 4.2+). Binary used for dev: `Godot_v4.7.2-stable_linux.x86_64`.
2. Open this folder as a project in Godot (project.godot).
3. Press Play (F5). Main scene: `res://app/main.tscn`.

Headless syntax check:
```
godot --headless --check-only --script res://core/mesh_utils.gd
```

## Architecture

- `core/` — domain logic, no SceneTree/EditorInterface dependencies. Reusable by EditorPlugin.
- `app/` — standalone desktop UI (panels, viewport, export UI).
- `addons/meshy_editor/` — thin EditorPlugin adapter (future).

## In-editor extension path

Enable the `Meshy Editor` plugin in Project Settings -> Plugins. It only wires core into editor docks; all generation/export logic lives in `core/`.

## Limitations

- FBX cannot be written natively by Godot; use Export GLB + optional external CLI hook.
- Bevel is implemented as corner truncation (truncated box) for closed geometry; full edge chamfer bevels are approximated.
- UV mapping is basic planar; complex assets may need manual UVs.
- Exported materials use a single material slot.
- Collision export produces ConcavePolygonShape3D resource.