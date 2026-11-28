class_name MeshyPrimitiveBuilders
extends RefCounted

static func plank(size: Vector3, bevel: float) -> ArrayMesh:
	return MeshyBoxBuilder.build(size, bevel)

static func beam(size: Vector3, bevel: float) -> ArrayMesh:
	return MeshyBoxBuilder.build(size, bevel)

static func stone_block(size: Vector3, bevel: float) -> ArrayMesh:
	return MeshyBoxBuilder.build(size, bevel)

static func log(length: float, radius: float, segments: int = 8) -> ArrayMesh:
	return MeshyLogBuilder.build(length, radius, segments, 0.05)

static func post(length: float, radius: float, segments: int = 6) -> ArrayMesh:
	return MeshyLogBuilder.build(length, radius, segments, 0.0)

static func crate(size: Vector3, bevel: float) -> ArrayMesh:
	return MeshyBoxBuilder.build(size, bevel)

static func shield(radius: float, thickness: float) -> ArrayMesh:
	# Simple disc as flattened cylinder
	return MeshyLogBuilder.build(thickness, radius, 12, 0.0)

static func torch(length: float, radius: float) -> ArrayMesh:
	return MeshyLogBuilder.build(length, radius, 6, 0.1)