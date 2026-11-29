# Roadmap / Known Gaps

Last tagged release: **v0.4.0** (with additional commits after the tag). This file tracks what is still open.

## Editor Integration
- `addons/meshy_editor/` is a thin stub; not validated inside the Godot editor.

## Modeling & Materials
- Bevel is corner truncation, not a true edge chamfer.
- UVs are planar per part; triplanar is a material toggle, but no per-part UV scale/offset or full box mapping.
- No extrude/extend or MeshDataTool-style vertex operations; no true edge chamfer or LOD.
- Multi-material sub-mesh slots are partial.
- Y-up/forward axis conversion documented but not implemented.
- No LOD/performance tooling.

## Selection & Viewport

## CI & Testing
- Tests are core-only smoke tests; no UI automation.

## Docs
- No GIF/video walkthrough yet (troubleshooting is in the User Guide).
- API reference should be revisited after major new subsystems.

See [User Guide](USER_GUIDE.md) / [API Reference](API_REFERENCE.md).
