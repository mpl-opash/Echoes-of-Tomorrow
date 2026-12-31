extends RefCounted

const RealAssets = preload("res://game/real_assets.gd")

# Visual enrichment for Nova Meridian: neon signage, real CC0 PBR street props,
# soft contact shadows, headlights, beacons, and night-lit illumination.
const SIGNS := [
	["AION CORP", Color("4fe3ff")],
	["MERIDIAN", Color("ffaa4f")],
	["RAMEN 24H", Color("ff627b")],
	["CLINIC +", Color("5bffb8")],
	["SOLAR HUB", Color("ffe168")],
	["CYBER LAB", Color("92a8ff")],
	["METRO", Color("5ee8df")],
	["ARCADE", Color("ff7be6")]
]

static var shadow_texture: GradientTexture2D
static var shadow_material: StandardMaterial3D
static var window_night_mat: StandardMaterial3D

static func get_shadow_material() -> StandardMaterial3D:
	if shadow_material != null:
		return shadow_material
	var grad := Gradient.new()
	grad.set_color(0, Color(0.02, 0.03, 0.05, 0.58))
	grad.set_color(1, Color(0.02, 0.03, 0.05, 0.0))
	shadow_texture = GradientTexture2D.new()
	shadow_texture.gradient = grad
	shadow_texture.fill = GradientTexture2D.FILL_RADIAL
	shadow_texture.fill_from = Vector2(0.5, 0.5)
	shadow_texture.fill_to = Vector2(0.5, 0.0)
	shadow_texture.width = 64
	shadow_texture.height = 64
	shadow_material = StandardMaterial3D.new()
	shadow_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shadow_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shadow_material.albedo_texture = shadow_texture
	shadow_material.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	return shadow_material

static func add_contact_shadow(parent: Node3D, radius_x: float, radius_z: float) -> MeshInstance3D:
	var quad := PlaneMesh.new()
	quad.size = Vector2(radius_x * 2.0, radius_z * 2.0)
	var disc := MeshInstance3D.new()
	disc.name = "ContactShadow"
	disc.mesh = quad
	disc.material_override = get_shadow_material()
	disc.position = Vector3(0, 0.045, 0)
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(disc)
	return disc

static func get_night_window_material() -> StandardMaterial3D:
	if window_night_mat != null:
		return window_night_mat
	window_night_mat = StandardMaterial3D.new()
	window_night_mat.albedo_color = Color("5a7e96")
	window_night_mat.roughness = 0.16
	window_night_mat.metallic = 0.48
	window_night_mat.emission_enabled = true
	window_night_mat.emission = Color("ffdca0")
	window_night_mat.emission_energy_multiplier = 0.0
	return window_night_mat

static func update_night_materials(night_amount: float, wet: bool, quality: int, asphalt_mat: StandardMaterial3D, lamp_lights: Array[OmniLight3D], car_lights: Array[SpotLight3D]) -> void:
	if window_night_mat != null:
		window_night_mat.emission_energy_multiplier = lerpf(0.0, 1.35, night_amount)
		window_night_mat.albedo_color = Color("45677c").lerp(Color("ffe2a8"), night_amount * 0.65)
	if asphalt_mat != null:
		asphalt_mat.roughness = 0.22 if wet else 0.84
		asphalt_mat.metallic = 0.22 if wet else 0.05
	var enable_pools := quality >= 1 and (night_amount > 0.25 or wet)
	for lamp in lamp_lights:
		lamp.visible = enable_pools
		lamp.light_energy = lerpf(0.45, 2.4, night_amount) if enable_pools else 0.0
	var enable_beams := quality >= 1 and (night_amount > 0.2 or wet)
	for beam in car_lights:
		beam.visible = enable_beams
		beam.light_energy = lerpf(1.6, 4.4, night_amount) if enable_beams else 0.0

static func dress_building_facade(game: Node, p: Vector3, width: float, _height: float, depth: float, index: int) -> void:
	var front: float = p.z + depth * 0.5
	var sign_info: Array = SIGNS[posmod(index, SIGNS.size())]
	var glow := StandardMaterial3D.new()
	glow.albedo_color = sign_info[1]
	glow.emission_enabled = true
	glow.emission = sign_info[1]
	glow.emission_energy_multiplier = 1.9
	var bar: MeshInstance3D = game.box(game, Vector3(p.x, 3.05, front + 0.35), Vector3(width * 0.56, 0.38, 0.12), Color("161c22"))
	bar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var neon: MeshInstance3D = game.box(game, Vector3(p.x, 2.85, front + 0.40), Vector3(width * 0.54, 0.06, 0.06), sign_info[1])
	neon.material_override = glow
	neon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var label := Label3D.new()
	label.text = str(sign_info[0])
	label.font_size = 38
	label.pixel_size = 0.0085
	label.modulate = sign_info[1]
	label.outline_size = 8
	label.position = Vector3(p.x, 3.08, front + 0.43)
	game.add_child(label)

static func dress_streets(game: Node) -> Array[OmniLight3D]:
	var pools: Array[OmniLight3D] = []
	for x in [-40, 0, 40]:
		for z in [-40, 0, 40]:
			var light := OmniLight3D.new()
			light.position = Vector3(x + 6.2, 5.8, z + 6.2)
			light.light_color = Color("ffd296")
			light.omni_range = 20.0
			light.omni_attenuation = 1.6
			light.light_energy = 0.0
			light.shadow_enabled = false
			light.visible = false
			game.add_child(light)
			pools.append(light)
	var bollard_mat := StandardMaterial3D.new()
	bollard_mat.albedo_color = Color("62e8dc")
	bollard_mat.emission_enabled = true
	bollard_mat.emission = Color("4ee0d6")
	bollard_mat.emission_energy_multiplier = 1.6
	for x in [-32, -8, 8, 32]:
		for z in [-32, 32]:
			var planter := RealAssets.spawn("planter_cube", 0.95, Vector3.ZERO, 0.0, false)
			if planter != null:
				planter.position = Vector3(x, 0.0, z)
				game.add_child(planter)
			else:
				var fallback: MeshInstance3D = game.box(game, Vector3(x, 0.28, z), Vector3(1.1, 0.56, 1.1), Color("5b5f63"))
				fallback.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Real CC0 park benches & street trash bins placed cleanly off road & swept corridors.
	for spot in [Vector3(-12, 0, -68), Vector3(12, 0, -68), Vector3(-12, 0, -82), Vector3(12, 0, -82), Vector3(-28, 0, -24), Vector3(28, 0, 24)]:
		var bench := RealAssets.spawn("park_bench", 0.85, Vector3.ZERO, 0.0, false)
		if bench != null:
			bench.position = spot
			game.add_child(bench)
	for bin_spot in [Vector3(-7.4, 0, 12.2), Vector3(7.4, 0, -12.2), Vector3(-7.4, 0, -27.2), Vector3(7.4, 0, 27.2)]:
		var bin := RealAssets.spawn("trash_can", 0.92, Vector3.ZERO, 0.0, false)
		if bin != null:
			bin.position = bin_spot
			game.add_child(bin)
	for x in [-6.8, 6.8]:
		for z in [-6.8, 6.8]:
			game.box(game, Vector3(x, 0.36, z), Vector3(0.18, 0.72, 0.18), Color("293038"))
			var cap: MeshInstance3D = game.box(game, Vector3(x, 0.75, z), Vector3(0.2, 0.08, 0.2), Color("62e8dc"))
			cap.material_override = bollard_mat
			cap.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return pools

static func attach_headlights(car: Node3D) -> Array[SpotLight3D]:
	var beams: Array[SpotLight3D] = []
	for side in [-0.58, 0.58]:
		var spot := SpotLight3D.new()
		spot.position = Vector3(side, 0.85, -1.78)
		spot.light_color = Color("fff2cf")
		spot.spot_range = 30.0
		spot.spot_angle = 30.0
		spot.light_energy = 0.0
		spot.shadow_enabled = false
		spot.visible = false
		car.add_child(spot)
		beams.append(spot)
	return beams

static func make_beacon(parent: Node3D, tint: Color, height: float = 3.2) -> void:
	var pillar := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.08
	cyl.bottom_radius = 0.28
	cyl.height = height
	cyl.radial_segments = 16
	pillar.mesh = cyl
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(tint, 0.38)
	mat.emission_enabled = true
	mat.emission = tint
	mat.emission_energy_multiplier = 2.0
	pillar.material_override = mat
	pillar.position = Vector3(0, height * 0.5, 0)
	pillar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(pillar)
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.72
	torus.outer_radius = 0.92
	torus.rings = 20
	torus.ring_segments = 8
	ring.mesh = torus
	var rmat := StandardMaterial3D.new()
	rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rmat.albedo_color = Color(tint, 0.82)
	ring.material_override = rmat
	ring.position = Vector3(0, 0.08, 0)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(ring)
	var core := MeshInstance3D.new()
	var oct := BoxMesh.new()
	oct.size = Vector3(0.32, 0.32, 0.32)
	core.mesh = oct
	core.material_override = rmat
	core.position = Vector3(0, 1.35, 0)
	core.rotation_degrees = Vector3(45, 45, 0)
	core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(core)

static func apply_hud_glass(_hud: Label, minimap: Control) -> PanelContainer:
	var glass := PanelContainer.new()
	glass.name = "HudGlass"
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.04, 0.07, 0.11, 0.62)
	style.border_color = Color(0.39, 0.86, 0.78, 0.45)
	style.border_width_left = 3
	style.set_corner_radius_all(8)
	style.set_content_margin_all(12)
	glass.add_theme_stylebox_override("panel", style)
	glass.position = Vector2(14, 12)
	glass.mouse_filter = Control.MOUSE_FILTER_IGNORE
	minimap.tooltip_text = "Nova Meridian radar"
	return glass
