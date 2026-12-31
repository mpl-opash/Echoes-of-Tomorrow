extends RefCounted

# Caches, normalizes, and grounds curated CC0 PBR GLB assets from assets/realistic/.
static var scene_cache: Dictionary = {}
static var normal_cache: Dictionary = {}

static func load_scene(name: String) -> PackedScene:
	if DisplayServer.get_name() == "headless":
		return null
	var path := "res://assets/realistic/%s.glb" % name
	if scene_cache.has(path):
		return scene_cache[path]
	if not ResourceLoader.exists(path):
		return null
	var packed := load(path) as PackedScene
	if packed != null:
		scene_cache[path] = packed
	return packed

static func compute_bounds(root: Node3D) -> AABB:
	var meshes := root.find_children("*", "MeshInstance3D", true, false)
	var first := true
	var merged := AABB()
	var inv_root := root.transform.affine_inverse()
	for node in meshes:
		var mi := node as MeshInstance3D
		if mi.mesh == null:
			continue
		var local_box := mi.mesh.get_aabb()
		var xform := inv_root * _relative_transform(root, mi)
		for corner: Vector3 in [
			Vector3(0,0,0), Vector3(1,0,0), Vector3(0,1,0), Vector3(0,0,1),
			Vector3(1,1,0), Vector3(1,0,1), Vector3(0,1,1), Vector3(1,1,1)
		]:
			var pt: Vector3 = xform * (local_box.position + local_box.size * corner)
			if first:
				merged = AABB(pt, Vector3.ZERO)
				first = false
			else:
				merged = merged.expand(pt)
	return merged if not first else AABB(Vector3(-0.5, 0, -0.5), Vector3(1, 1, 1))

static func _relative_transform(ancestor: Node3D, node: Node3D) -> Transform3D:
	var xform := Transform3D.IDENTITY
	var cur: Node = node
	while cur != null and cur != ancestor:
		if cur is Node3D:
			xform = (cur as Node3D).transform * xform
		cur = cur.get_parent()
	return xform

# Returns a wrapper Node3D whose origin sits at bottom-center (y = 0) and longest horizontal
# or vertical axis matches target constraints.
static func spawn(name: String, target_height: float = 0.0, target_box: Vector3 = Vector3.ZERO, yaw: float = 0.0, cast_shadows: bool = true, gloss_clearcoat: bool = false) -> Node3D:
	var packed := load_scene(name)
	if packed == null:
		return null
	var wrapper := Node3D.new()
	wrapper.name = "GLB_" + name
	var instance := packed.instantiate() as Node3D
	wrapper.add_child(instance)
	instance.rotation.y = yaw
	var bounds := compute_bounds(wrapper)
	var factor := Vector3.ONE
	if target_box != Vector3.ZERO:
		var sx := target_box.x / maxf(0.01, bounds.size.x)
		var sy := target_box.y / maxf(0.01, bounds.size.y)
		var sz := target_box.z / maxf(0.01, bounds.size.z)
		var uni := minf(sx, minf(sy, sz))
		factor = Vector3(sx, sy, sz) if target_height < 0.0 else Vector3(uni, uni, uni)
	elif target_height > 0.0:
		var u := target_height / maxf(0.01, bounds.size.y)
		factor = Vector3(u, u, u)
	instance.scale = factor
	var scaled := compute_bounds(wrapper)
	var center_x := scaled.position.x + scaled.size.x * 0.5
	var center_z := scaled.position.z + scaled.size.z * 0.5
	instance.position = Vector3(-center_x, -scaled.position.y, -center_z)
	if not cast_shadows or gloss_clearcoat:
		for node in instance.find_children("*", "MeshInstance3D", true, false):
			var mi := node as MeshInstance3D
			if not cast_shadows:
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if gloss_clearcoat:
				_enhance_car_materials(mi)
	return wrapper

static func _enhance_car_materials(mi: MeshInstance3D) -> void:
	if mi.mesh == null:
		return
	for s in mi.mesh.get_surface_count():
		var mat := mi.get_active_material(s)
		if mat is StandardMaterial3D:
			var std := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
			std.clearcoat_enabled = true
			std.clearcoat = 0.65
			std.clearcoat_roughness = 0.14
			std.roughness = minf(std.roughness, 0.35)
			mi.set_surface_override_material(s, std)

static func normal_from_albedo(texture: Texture2D, strength: float = 2.8) -> ImageTexture:
	if texture == null:
		return null
	var key := texture.resource_path + ":" + str(strength)
	if normal_cache.has(key):
		return normal_cache[key]
	var img := texture.get_image()
	if img == null:
		return null
	var copy := img.duplicate() as Image
	if copy.is_compressed():
		copy.decompress()
	copy.bump_map_to_normal_map(strength)
	copy.generate_mipmaps()
	var ntex := ImageTexture.create_from_image(copy)
	normal_cache[key] = ntex
	return ntex
