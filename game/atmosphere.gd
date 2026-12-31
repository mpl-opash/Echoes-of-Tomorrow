extends Node3D
# Local procedural rain and continuous lighting; no external assets.
var rain: GPUParticles3D
var lamps: Array[MeshInstance3D] = []
var lamp_material := StandardMaterial3D.new()
func _ready() -> void:
	lamp_material.albedo_color = Color("e6d8a0")
	lamp_material.emission_enabled = true
	lamp_material.emission = Color("ffd79a")
	rain = GPUParticles3D.new()
	rain.amount = 900
	rain.lifetime = 1.5
	rain.local_coords = true
	rain.visibility_aabb = AABB(Vector3(-20,-15,-20),Vector3(40,30,40))
	var motion := ParticleProcessMaterial.new()
	motion.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	motion.emission_box_extents = Vector3(16,0.2,16)
	motion.direction = Vector3(0.15,-1,0)
	motion.spread = 0.0
	motion.initial_velocity_min = 9.0
	motion.initial_velocity_max = 12.0
	motion.gravity = Vector3(0,-3,0)
	rain.process_material = motion
	var drop := BoxMesh.new()
	drop.size = Vector3(0.025,0.45,0.025)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color("a9c9df")
	drop.material = mat
	rain.draw_pass_1 = drop
	rain.emitting = false
	add_child(rain)
func register_lamp(mesh: MeshInstance3D) -> void:
	lamps.append(mesh)
	mesh.material_override = lamp_material
func update_atmosphere(seconds: float, wet: bool, target: Vector3, sun: DirectionalLight3D, env: Environment) -> void:
	var daylight := clampf(0.5+0.5*cos(seconds*TAU/240.0),0.0,1.0)
	sun.rotation_degrees.x = -10.0-55.0*daylight
	sun.light_energy = lerpf(0.08,1.0,daylight)*(0.55 if wet else 1.0)
	sun.light_color = Color("a6b9ef").lerp(Color("fff0d4"),daylight)
	var sky := Color("17243c").lerp(Color("9db9cf"),daylight)
	if wet: sky = sky.lerp(Color("536575"),0.55)
	var dome := env.sky.sky_material as ProceduralSkyMaterial
	env.fog_density = 0.006 if wet else 0.0025
	if absf(dome.sky_horizon_color.r - sky.r) > 0.008 or dome.sky_horizon_color == Color.WHITE:
		dome.sky_top_color = sky.darkened(0.42)
		dome.sky_horizon_color = sky
		dome.ground_horizon_color = sky
		env.fog_light_color = sky
	env.ambient_light_energy = lerpf(0.22,0.65,daylight)
	lamp_material.emission_energy_multiplier = lerpf(2.0,0.05,daylight)
	rain.position = target + Vector3(0,12,0)
	rain.emitting = wet

func set_quality(quality: int) -> void:
	if is_instance_valid(rain):
		rain.amount = [250, 500, 900][clampi(quality, 0, 2)]
