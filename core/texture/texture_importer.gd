class_name MeshyTextureImporter
extends RefCounted

static func import_image(path: String) -> Texture2D:
	if path.is_empty():
		return null
	var img: Image = null
	var err: int = -1
	img = Image.load_from_file(path)
	if img == null:
		var fallback := Image.new()
		err = fallback.load(path)
		if err == OK:
			img = fallback
	if img == null:
		return null
	var tex := ImageTexture.create_from_image(img)
	return tex