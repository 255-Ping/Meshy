# Roadmap / Known Gaps

Current release: **v0.4.0**. This file tracks what is still open.

## Editor Integration
- `addons/meshy_editor/` is a thin stub; not validated inside the Godot editor.

## Modeling & Materials
- Shape regeneration button is a no-op.
- Bevel is corner truncation, not a true edge chamfer.
- UVs are planar only; no triplanar/box mapping or per-part UV scale/offset.
- No extrude/extend or MeshDataTool-style vertex operations.
- Multi-material sub-mesh slots are partial.
- Texture stamp/mask layers are not implemented.
- Collision export is trimesh only (convex option unused).
- Y-up/forward axis conversion documented but not implemented.
- No LOD/performance tooling.

## Selection & Viewport
- No shift-click additive selection.
- Snap applies to translation only.
- Fixed-size grid; no grid size control or infinite grid.
- Empty points are pickable invisible boxes rather than true `Node3D` pivots.
- Fixed lighting presets; no custom presets/HDRI.

## Workflow & Persistence
- No autosave, dirty indicator, recent files, or remembered Save As path.
- Dock presets save region/visibility, not split sizes or tab order; no floating docks.
- Custom window sizes/positions are not persisted.
- Console commands have no history or autocomplete.

## CI & Testing
- CI runs only on release tags; no lint/tests on normal pushes.
- Windows/Linux binaries are built but not executed in CI; no macOS export.
- Tests are core-only smoke tests; no UI automation.

## Docs
- No GIF/video walkthrough or dedicated troubleshooting page yet.
- API reference should be revisited after major new subsystems.

See [User Guide](USER_GUIDE.md) / [API Reference](API_REFERENCE.md).
