extends RefCounted

# Tactical non-lethal EMP pulse (X on foot): stuns visible nearby officers with visual shockwave.
const STAMINA_COST := 35.0
const COOLDOWN_SEC := 10.0
const RANGE_M := 6.0
const STUN_SEC := 2.5

var cooldown := 0.0
var ring_mesh: MeshInstance3D
var ring_age := 1.0

func tick(delta: float) -> void:
	cooldown = maxf(0.0, cooldown - delta)
	if is_instance_valid(ring_mesh):
		ring_age += delta * 2.5
		if ring_age >= 1.0:
			ring_mesh.queue_free()
			ring_mesh = null
		else:
			var s := lerpf(0.6, RANGE_M * 1.15, ring_age)
			ring_mesh.scale = Vector3(s, 1.0, s)
			var mat := ring_mesh.material_override as StandardMaterial3D
			if mat != null:
				mat.albedo_color.a = (1.0 - ring_age) * 0.85

func trigger(game: Node) -> int:
	if game.driving or game.state.stage < 4:
		return 0
	if cooldown > 0.0:
		game.say("EMP recharging (%ds)" % ceili(cooldown))
		return 0
	if game.stamina < STAMINA_COST:
		game.say("Need 35% stamina for EMP pulse.")
		return 0
	game.stamina = maxf(0.0, game.stamina - STAMINA_COST)
	cooldown = COOLDOWN_SEC
	game.clearance_time = 0.0
	spawn_ring(game, game.player.position)
	game.sound.play_effect("impact")
	var stunned := 0
	for i in range(game.guards.size()):
		if game.guard_hp[i] <= 0:
			continue
		if game.player.position.distance_to(game.guards[i].position) <= RANGE_M and game.guard_can_see(game.guards[i]):
			game.guard_stun[i] = maxf(game.guard_stun[i], STUN_SEC)
			game.guard_windups[i] = 0.0
			game.guard_strikes[i] = 0.0
			stunned += 1
	if stunned > 0:
		game.wanted.escalate(8.0)
		game.say("EMP pulse · %d officer(s) disrupted for 2.5s" % stunned)
	else:
		game.say("EMP pulse discharged · no targets in range")
	return stunned

func spawn_ring(game: Node, pos: Vector3) -> void:
	if is_instance_valid(ring_mesh):
		ring_mesh.queue_free()
	ring_mesh = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.86
	torus.outer_radius = 1.0
	torus.rings = 24
	torus.ring_segments = 8
	ring_mesh.mesh = torus
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.28, 0.92, 1.0, 0.85)
	ring_mesh.material_override = mat
	ring_mesh.position = pos + Vector3.UP * 0.45
	ring_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	game.add_child(ring_mesh)
	ring_age = 0.0
