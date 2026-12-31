extends SceneTree
const Drive = preload("res://game/drive_model.gd")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = preload("res://game/main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.start_game()
	var car: CharacterBody3D = game.car
	car.position = Vector3(0,0,8)
	game.player.position = car.position + Vector3.RIGHT * 2.5
	game.pedestrians[0].position = Vector3(0,0,10.25)
	assert(game.parking_status().contains("Rear STOP"))
	game.pedestrians[0].position = Vector3.ZERO
	# A low obstruction below the old ray height must block both entry and exit.
	var barrier = game.box(game,Vector3(1.3,0.2,8),Vector3(0.2,0.4,3),Color.WHITE,true)
	var backstop = game.box(game,Vector3(0,1,5.7),Vector3(6,2,1),Color.WHITE,true)
	await physics_frame
	await physics_frame
	assert(game.parking_status().contains("Front STOP"))
	game.toggle_vehicle()
	assert(not game.driving)
	game.player.position = car.position + Vector3.LEFT*2.5
	game.toggle_vehicle()
	assert(game.driving)
	game.speed = 3
	game.toggle_vehicle()
	assert(game.driving)
	game.speed = 0
	game.pedestrians[0].position = Vector3(-2.1,0,8)
	game.toggle_vehicle()
	assert(game.driving)
	game.pedestrians[0].position = Vector3.ZERO
	game.toggle_vehicle()
	assert(not game.driving and game.player.position.x < 0)
	game.toggle_vehicle()
	assert(game.driving)
	game.speed = 15
	for i in range(12):
		car.velocity = Vector3.FORWARD * game.speed
		car.move_and_slide()
		game.resolve_car_contact(absf(game.speed))
		if game.speed < 0.01:
			break
		await physics_frame
	assert(is_zero_approx(game.speed))
	assert(is_equal_approx(game.health,83.5))
	assert(Drive.retained_speed(20,0.5) == 15)
	assert(Drive.retained_speed(-5,1) == 0)
	assert(Drive.retained_speed(10,-1) == 10)
	barrier.queue_free()
	backstop.queue_free()
	game.queue_free()
	await process_frame
	print("Parking and collision tests passed")
	quit()
