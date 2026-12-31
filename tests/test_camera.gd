extends SceneTree
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = preload("res://game/main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	var rig = game.rig
	var camera: Camera3D = game.camera
	var car: CharacterBody3D = game.car
	car.position = Vector3(0,0,20)
	var wall = game.box(game,Vector3(0,1.5,23),Vector3(5,3,0.3),Color.WHITE,true)
	await physics_frame
	await physics_frame
	rig.frame(camera,car,0.0,-0.2,true,0,false,-1,0.1)
	assert(camera.position.z > 20 and camera.position.z < 22.8)
	var short_reach: float = rig.reach
	wall.queue_free()
	await process_frame
	await physics_frame
	rig.frame(camera,car,0,-0.2,true,22,false,-1,0.016)
	assert(rig.reach > short_reach and rig.reach < 7 and camera.fov > 75)
	rig.frame(camera,car,0,-0.2,true,0,true,-1,0.016)
	assert(camera.position.z < 20 and camera.global_basis.z.z < 0)
	rig.hold = 2
	assert(rig.follow(0,1,15,1) == 0)
	assert(rig.follow(0,1,15,1.1) > 0.9)
	assert(rig.follow(0,1,-5,1) == 0)
	assert(rig.follow(3.1,-3.1,15,0.1) > 3.1)
	for shot in 3:
		rig.shot = shot
		for frame in 61:
			rig.frame(camera,car,0,-0.2,false,0,false,frame/60.0,1.0/60.0)
			assert(camera.global_transform.is_finite())
		assert(absf(camera.position.x) < 0.001)
	game.save_path = "user://camera_%d.json" % OS.get_process_id()
	game.player.position = car.position + Vector3.RIGHT*2
	game.toggle_vehicle()
	assert(game.driving)
	game.yaw = 1.7
	game.pitch = -0.6
	rig.mode = 2
	game.save_game()
	game.yaw = 0
	game.pitch = -0.1
	rig.mode = 0
	game.load_game()
	assert(game.driving and rig.mode == 2)
	assert(is_equal_approx(game.yaw,1.7) and is_equal_approx(game.pitch,-0.6))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	game.queue_free()
	await process_frame
	print("Camera clearance, chase, rear view and cinematic paths passed")
	quit()
