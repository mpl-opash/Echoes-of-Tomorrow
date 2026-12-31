extends RefCounted

const DISTANCES := [7.0,5.2,9.0]
var mode := 0
var hold := 0.0
var reach := 5.0
var shot := 0
var probe := SphereShape3D.new()
var query := PhysicsShapeQueryParameters3D.new()

func _init() -> void:
	probe.radius = 0.19
	query.shape = probe

func follow(angle: float, heading: float, velocity: float, delta: float) -> float:
	hold = maxf(0.0,hold-delta)
	if hold > 0 or velocity < 1.0:
		return angle
	return lerp_angle(angle,heading,1.0-exp(-4.2*delta))

func frame(camera: Camera3D, actor: CharacterBody3D, yaw: float, pitch: float,
		driving: bool, velocity: float, rear: bool, progress: float, delta: float) -> void:
	var focus := actor.global_position + Vector3.UP*(1.65 if driving else 1.45)
	var fast := clampf(absf(velocity)/22.0,0.0,1.0) if driving else 0.0
	var length: float = DISTANCES[mode] + fast*0.7 if driving else 5.0
	var fov := 75.0 + fast*6.0
	if driving and rear:
		yaw = actor.rotation.y + PI
		pitch = -0.22
	elif progress >= 0.0:
		# Ease both ends back to gameplay without cutting through the subject.
		var weight := smoothstep(0.0,0.22,progress)*(1.0-smoothstep(0.78,1.0,progress))
		var pan := progress-0.5
		var orbit := 0.0
		var elevation := -0.18
		var radius := 3.1
		match shot:
			0:
				orbit = 0.85+pan*0.4
				radius = 3.7-progress
			1:
				orbit = -1.2+pan*0.65
				elevation = -0.38
				radius = 4.0
			2:
				orbit = pan*1.8
				elevation = -0.25-progress*0.5
				radius = 4.0+progress*6.0
			3:
				orbit = -2.15*pan
				elevation = -.74+.6*progress
				radius = 7.5-4*progress
			4:
				orbit = .18
				elevation = -.18-.97*progress
				radius = 3.4+progress*5.5
			5:
				orbit = -.55+progress*.36
				elevation = -.09
				radius = 2.9+smoothstep(.45,.96,progress)*3.1
		yaw += weight * orbit
		pitch = lerpf(pitch,elevation,weight)
		length = lerpf(length,radius,weight)
		fov = lerpf(fov,58.0,weight)
	var axis := Vector3(sin(yaw)*cos(pitch),-sin(pitch),cos(yaw)*cos(pitch))
	query.transform = Transform3D(Basis.IDENTITY,focus)
	query.motion = axis*length
	query.exclude = [actor.get_rid()]
	var space := actor.get_world_3d().direct_space_state
	var safe := length*space.cast_motion(query)[0]
	# Sweeps ignore shapes containing the starting point.
	if safe >= length and not space.intersect_shape(query,1).is_empty():
		var ray := PhysicsRayQueryParameters3D.create(focus,focus+axis*length,0xffffffff,[actor.get_rid()])
		var hit := space.intersect_ray(ray)
		if not hit.is_empty():
			safe = maxf(0.06,focus.distance_to(hit.position)-probe.radius)
	reach = minf(safe,lerpf(reach,length,1.0-exp(-6.0*delta)))
	camera.global_position = focus + axis*maxf(0.06,reach)
	camera.look_at(focus)
	camera.fov = lerpf(camera.fov,fov,1.0-exp(-8.0*delta))
