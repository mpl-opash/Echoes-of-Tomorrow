extends Node3D
# Procedural rain streaks, dynamic day/night grading, and glow-enabled atmosphere.
var rain: GPUParticles3D
var lamps: Array[MeshInstance3D] = []
var lamp_material := StandardMaterial3D.new()

func _ready() -> void:
	lamp_material.albedo_color = Color("ffe6b0")
	lamp_material.emission_enabled = true
	lamp_material.emission = Color("ffd591")
	rain = GPUParticles3D.new()
	rain.amount = 900
	rain.lifetime = 1.2
	rain.local_coords = true
	rain.visibility_aabb = AABB(Vector3(-22, -16, -22), Vector3(44, 32, 44))
	var motion := ParticleProcessMaterial.new()
	motion.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	motion.emission_box_extents = Vector3(18, 0.4, 18)
	motion.direction = Vector3(0.16, -1.0, 0.04)
	motion.spread = 2.0
	motion.initial_velocity_min = 16.0
	motion.initial_velocity_max = 22.0
	motion.gravity = Vector3(0, -4, 0)
	rain.process_material = motion
	var drop := BoxMesh.new()
	drop.size = Vector3(0.012, 0.72, 0.012)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.76, 0.87, 0.96, 0.34)
	drop.material = mat
	rain.draw_pass_1 = drop
	rain.emitting = false
	add_child(rain)

func register_lamp(mesh: MeshInstance3D) -> void:
	lamps.append(mesh)
	mesh.material_override = lamp_material

func update_atmosphere(seconds: float, wet: bool, target: Vector3, sun: DirectionalLight3D, env: Environment) -> float:
	var daylight := clampf(0.5 + 0.5 * cos(seconds * TAU / 240.0), 0.0, 1.0)
	var night_amount := clampf(1.0 - daylight * 1.45, 0.0, 1.0)
	var dusk := sin(clampf(daylight, 0.0, 1.0) * PI) * 0.42
	sun.rotation_degrees.x = -12.0 - 52.0 * daylight
	sun.light_energy = lerpf(0.28, 0.84, daylight) * (0.68 if wet else 1.0)
	sun.light_color = Color("b2c8f5").lerp(Color("ffd3a1"), dusk).lerp(Color("fff4de"), daylight)
	var day_sky := Color("7ca7cf").lerp(Color("e6b891"), dusk * 0.55)
	var night_sky := Color("162642")
	var sky := night_sky.lerp(day_sky, daylight)
	if wet:
		sky = sky.lerp(Color("3c4c5c"), 0.58)
	var dome := env.sky.sky_material as ProceduralSkyMaterial
	env.fog_density = 0.0052 if wet else lerpf(0.0038, 0.0020, daylight)
	if absf(dome.sky_horizon_color.r - sky.r) > 0.006 or dome.sky_horizon_color == Color.WHITE:
		dome.sky_top_color = sky.darkened(0.48) if not wet else sky.darkened(0.32)
		dome.sky_horizon_color = sky.lightened(0.08 * dusk)
		dome.ground_horizon_color = sky.darkened(0.18)
		dome.ground_bottom_color = sky.darkened(0.55)
		env.fog_light_color = sky.lerp(Color("ffd7aa"), dusk * 0.3)
	env.ambient_light_color = Color("465e88").lerp(Color("dce6f5"), daylight)
	env.ambient_light_energy = lerpf(0.58, 0.56, daylight)
	env.tonemap_exposure = lerpf(1.16, 0.88, daylight)
	lamp_material.emission_energy_multiplier = lerpf(0.15, 3.2, night_amount)
	rain.position = target + Vector3(0, 12, 0)
	rain.emitting = wet
	return night_amount

func set_quality(quality: int) -> void:
	if is_instance_valid(rain):
		rain.amount = [250, 550, 950, 1400][clampi(quality, 0, 3)]
