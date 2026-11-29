class_name MeshyTextureGenerator
extends RefCounted

class Params:
	var texture_size: int = 256
	var style: String = "wood"  # wood / stone
	var base_color: Color = Color(0.45, 0.28, 0.15)
	var accent_color: Color = Color(0.25, 0.16, 0.08)
	var moss_color: Color = Color(0.25, 0.35, 0.18)
	var dirt_color: Color = Color(0.2, 0.18, 0.15)
	var grain_scale: float = 6.0
	var band_scale: float = 4.0
	var wear_amount: float = 0.35
	var moss_amount: float = 0.25
	var dirt_amount: float = 0.2
	var pixelate: bool = false
	var pixel_size: int = 4
	var quantize_steps: int = 0  # 0 = off
	var mask_image: Image
	var mask_strength: float = 0.5
	var rng_seed: int = 1

static func generate(p: Params) -> Dictionary:
	var size := p.texture_size
	var albedo := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var roughness := Image.create(size, size, false, Image.FORMAT_L8)
	var height := Image.create(size, size, false, Image.FORMAT_L8)
	for y in range(size):
		for x in range(size):
			var uv := Vector2(float(x) / size, float(y) / size)
			var n1 := _noise(uv * p.grain_scale + Vector2(p.rng_seed * 13.7, p.rng_seed * 7.3))
			var n2 := _noise(uv * p.band_scale * 2.0 + Vector2(p.rng_seed * 3.1, p.rng_seed * 9.9))
			var grain: float = 0.5 + 0.5 * sin((uv.x + n1 * 0.3) * p.grain_scale * TAU + n2 * 2.0)
			# edge wear: based on distance to image border + noise
			var edge_dist: float = min(min(uv.x, 1.0 - uv.x), min(uv.y, 1.0 - uv.y))
			var wear_mask: float = clamp((0.15 - edge_dist) / 0.15, 0.0, 1.0) * p.wear_amount
			wear_mask *= 0.5 + 0.5 * _noise(uv * 12.0 + Vector2(99.0, 11.0))
			# moss/dirt
			var moss_mask: float = clamp((_noise(uv * 3.0 + Vector2(5.0, 5.0)) - 0.4) * 2.0, 0.0, 1.0) * p.moss_amount
			moss_mask *= smoothstep(0.6, 1.0, uv.y)  # lower areas? arbitrary
			var dirt_mask: float = clamp((_noise(uv * 5.0 + Vector2(21.0, 3.0)) - 0.5) * 2.0, 0.0, 1.0) * p.dirt_amount
			var mask_val := 1.0
			if p.mask_image != null and p.mask_strength > 0.0:
				var mx: int = clamp(int(uv.x * p.mask_image.get_width()), 0, p.mask_image.get_width() - 1)
				var my: int = clamp(int(uv.y * p.mask_image.get_height()), 0, p.mask_image.get_height() - 1)
				mask_val = lerp(1.0, p.mask_image.get_pixel(mx, my).r, p.mask_strength)

			var col := p.base_color
			if p.style == "wood":
				col = col.lerp(p.accent_color, grain * 0.6)
			else:
				# stone bands
				var band: float = 0.5 + 0.5 * sin((uv.y + n2 * 0.2) * p.band_scale * TAU)
				col = col.lerp(p.accent_color, band * 0.5)
			# wear lightens
			col = col.lerp(Color(0.55, 0.5, 0.45), wear_mask * 0.35)
			# moss
			col = col.lerp(p.moss_color, moss_mask)
			# dirt
			col = col.lerp(p.dirt_color, dirt_mask)

			grain *= mask_val
			var h: float = grain * 0.4 + n1 * 0.2 + (1.0 - wear_mask) * 0.2
			h = clamp(h, 0.0, 1.0)
			var rgh: float = 0.7 + grain * 0.2 - wear_mask * 0.3 + moss_mask * 0.1
			rgh = clamp(rgh, 0.0, 1.0)

			# quantize
			if p.quantize_steps > 1:
				var steps := float(p.quantize_steps)
				col.r = round(col.r * steps) / steps
				col.g = round(col.g * steps) / steps
				col.b = round(col.b * steps) / steps

			albedo.set_pixel(x, y, col)
			roughness.set_pixel(x, y, Color(rgh, rgh, rgh, 1.0))
			height.set_pixel(x, y, Color(h, h, h, 1.0))

	# pixelation
	if p.pixelate and p.pixel_size > 1:
		var ps := p.pixel_size
		var small_w: int = int(float(size) / float(ps))
		var small_h: int = int(float(size) / float(ps))
		var small_a := Image.create(small_w, small_h, false, Image.FORMAT_RGBA8)
		var small_r := Image.create(small_w, small_h, false, Image.FORMAT_L8)
		var small_hh := Image.create(small_w, small_h, false, Image.FORMAT_L8)
		for y in range(small_h):
			for x in range(small_w):
				small_a.set_pixel(x, y, albedo.get_pixel(x * ps, y * ps))
				small_r.set_pixel(x, y, roughness.get_pixel(x * ps, y * ps))
				small_hh.set_pixel(x, y, height.get_pixel(x * ps, y * ps))
		albedo = small_a
		roughness = small_r
		height = small_hh
		# resize back with nearest
		albedo.resize(size, size, Image.INTERPOLATE_NEAREST)
		roughness.resize(size, size, Image.INTERPOLATE_NEAREST)
		height.resize(size, size, Image.INTERPOLATE_NEAREST)

	# normal from height
	var normal := _height_to_normal(height)

	return {
		"albedo": albedo,
		"roughness": roughness,
		"height": height,
		"normal": normal,
	}

static func _noise(p: Vector2) -> float:
	# simple value noise
	var i := Vector2(floor(p.x), floor(p.y))
	var f := p - i
	var a := _hash(i)
	var b := _hash(i + Vector2(1, 0))
	var c := _hash(i + Vector2(0, 1))
	var d := _hash(i + Vector2(1, 1))
	var ux := f.x * f.x * (3.0 - 2.0 * f.x)
	var uy := f.y * f.y * (3.0 - 2.0 * f.y)
	return lerp(lerp(a, b, ux), lerp(c, d, ux), uy)

static func _hash(v: Vector2) -> float:
	var x := int(v.x * 374761393 + v.y * 668265263) & 0x7fffffff
	x = (x ^ (x >> 13)) * 1274126177
	return float(x & 0xffff) / 65535.0 * 2.0 - 1.0

static func _height_to_normal(img: Image) -> Image:
	var w := img.get_width()
	var h := img.get_height()
	var out := Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y in range(h):
		for x in range(w):
			var hl := img.get_pixel((x - 1 + w) % w, y).r
			var hr := img.get_pixel((x + 1) % w, y).r
			var hu := img.get_pixel(x, (y - 1 + h) % h).r
			var hd := img.get_pixel(x, (y + 1) % h).r
			var dx := (hr - hl) * 2.0
			var dy := (hd - hu) * 2.0
			var n := Vector3(-dx, -dy, 1.0).normalized()
			out.set_pixel(x, y, Color(n.x * 0.5 + 0.5, n.y * 0.5 + 0.5, n.z * 0.5 + 0.5, 1.0))
	return out