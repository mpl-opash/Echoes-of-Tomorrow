extends RefCounted

const MODELS := [
	{
		"id": "sedan",
		"name": "Meridian Sedan",
		"top_speed": 22.0,
		"accel": 5.0,
		"turn_mult": 1.0,
		"damage_mult": 1.0,
		"scale": Vector3(1.0, 1.0, 1.0),
		"default_color": Color("b74c38"),
		"siren": false,
		"use_glb": true
	},
	{
		"id": "coupe",
		"name": "Vector Coupe",
		"top_speed": 28.0,
		"accel": 6.8,
		"turn_mult": 1.18,
		"damage_mult": 1.1,
		"scale": Vector3(0.98, 0.88, 1.05),
		"default_color": Color("1e88a8"),
		"siren": false,
		"use_glb": true
	},
	{
		"id": "van",
		"name": "Meridian Utility Van",
		"top_speed": 18.0,
		"accel": 3.8,
		"turn_mult": 0.82,
		"damage_mult": 0.65,
		"scale": Vector3(1.06, 1.32, 1.08),
		"default_color": Color("d5d8d6"),
		"siren": false,
		"use_glb": false
	},
	{
		"id": "cruiser",
		"name": "Patrol Cruiser",
		"top_speed": 25.5,
		"accel": 6.1,
		"turn_mult": 1.08,
		"damage_mult": 0.8,
		"scale": Vector3(1.0, 1.02, 1.02),
		"default_color": Color("1f2b3a"),
		"siren": true,
		"use_glb": true
	}
]

static func spec(index: int) -> Dictionary:
	return MODELS[posmod(index, MODELS.size())]

static func clamp_index(value: Variant) -> int:
	if (value is int or value is float) and is_finite(float(value)):
		return clampi(int(value), 0, MODELS.size() - 1)
	return 0

static func drain_fuel(current_fuel: float, speed: float, delta: float) -> float:
	if absf(speed) < 0.4:
		return clampf(current_fuel, 0.0, 100.0)
	return clampf(current_fuel - absf(speed) * delta * 0.045, 0.0, 100.0)

static func effective_top_speed(index: int, current_fuel: float) -> float:
	if current_fuel <= 0.1:
		return 4.0 # Emergency limp mode prevents soft-lock.
	return float(spec(index).top_speed)

static func refuel_cost(current_fuel: float) -> int:
	var missing := maxf(0.0, 100.0 - clampf(current_fuel, 0.0, 100.0))
	if missing < 1.0:
		return 0
	return maxi(1, int(ceil(missing * 0.25)))

static func build_van_shell(game: Node, body: Node3D, color: Color) -> void:
	var lower = game.box(body, Vector3(0, 0.78, 0), Vector3(1.9, 1.05, 3.65), color)
	lower.add_to_group("body_paint")
	lower.material_override = game.paint_finish(color)
	var cargo = game.box(body, Vector3(0, 1.62, 0.35), Vector3(1.88, 0.92, 2.75), color)
	cargo.add_to_group("body_paint")
	cargo.material_override = game.paint_finish(color)
	var stripe = game.box(body, Vector3(0, 1.08, 0.1), Vector3(1.92, 0.14, 3.1), Color("e5a336"))
	stripe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var glass_mat := StandardMaterial3D.new()
	glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass_mat.albedo_color = Color(0.16, 0.28, 0.36, 0.48)
	glass_mat.roughness = 0.12
	var windshield = game.box(body, Vector3(0, 1.56, -1.16), Vector3(1.66, 0.56, 0.08), Color("28475c"))
	windshield.material_override = glass_mat
	var hood = game.box(body, Vector3(0, 1.18, -1.52), Vector3(1.84, 0.22, 0.62), color)
	hood.add_to_group("body_paint")
	hood.material_override = game.paint_finish(color)
	for side in [-1, 1]:
		var w = game.box(body, Vector3(side * 0.95, 1.56, -0.78), Vector3(0.05, 0.46, 0.76), Color("28475c"))
		w.material_override = glass_mat
	var rack = game.box(body, Vector3(0, 2.13, 0.35), Vector3(1.5, 0.08, 2.2), Color("2a3038"))
	rack.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

static func attach_lightbar(game: Node, body: Node3D) -> void:
	var bar_root := Node3D.new()
	bar_root.name = "SirenBar"
	bar_root.position = Vector3(0, 1.82, 0.05)
	body.add_child(bar_root)
	game.box(bar_root, Vector3.ZERO, Vector3(1.06, 0.11, 0.24), Color("181d22"))
	var red_mat := StandardMaterial3D.new()
	red_mat.albedo_color = Color("ff2e38")
	red_mat.emission_enabled = true
	red_mat.emission = Color("ff1e28")
	red_mat.emission_energy_multiplier = 2.8
	var blue_mat := StandardMaterial3D.new()
	blue_mat.albedo_color = Color("2a8dff")
	blue_mat.emission_enabled = true
	blue_mat.emission = Color("1e78ff")
	blue_mat.emission_energy_multiplier = 2.8
	var red: MeshInstance3D = game.box(bar_root, Vector3(-0.32, 0.02, 0), Vector3(0.36, 0.12, 0.2), Color("ff2e38"))
	red.material_override = red_mat
	var blue: MeshInstance3D = game.box(bar_root, Vector3(0.32, 0.02, 0), Vector3(0.36, 0.12, 0.2), Color("2a8dff"))
	blue.material_override = blue_mat
	bar_root.set_meta("red_mat", red_mat)
	bar_root.set_meta("blue_mat", blue_mat)
	var pulse := OmniLight3D.new()
	pulse.name = "SirenLight"
	pulse.position = Vector3(0, 0.35, 0)
	pulse.omni_range = 9.0
	pulse.light_energy = 0.0
	pulse.shadow_enabled = false
	bar_root.add_child(pulse)

static func pulse_lightbar(vehicle: Node3D, time: float, active: bool) -> void:
	var bar := vehicle.find_child("SirenBar", true, false) as Node3D
	if bar == null:
		return
	var red_mat := bar.get_meta("red_mat", null) as StandardMaterial3D
	var blue_mat := bar.get_meta("blue_mat", null) as StandardMaterial3D
	var light := bar.get_node_or_null("SirenLight") as OmniLight3D
	if not active:
		if red_mat: red_mat.emission_energy_multiplier = 0.25
		if blue_mat: blue_mat.emission_energy_multiplier = 0.25
		if light: light.light_energy = 0.0
		return
	var swap := fposmod(time * 5.0, 2.0) < 1.0
	if red_mat: red_mat.emission_energy_multiplier = 4.2 if swap else 0.15
	if blue_mat: blue_mat.emission_energy_multiplier = 0.15 if swap else 4.2
	if light:
		light.light_color = Color("ff3040") if swap else Color("2b8dff")
		light.light_energy = 2.4
