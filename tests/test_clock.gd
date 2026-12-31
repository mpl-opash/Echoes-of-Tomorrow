extends SceneTree
const Clock = preload("res://game/city_clock.gd")
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	assert(Clock.display(0) == "12:00")
	assert(Clock.display(120) == "00:00")
	assert(Clock.display(240) == "12:00")
	var game = preload("res://game/main.tscn").instantiate()
	game.save_path = "user://clock_%d.json" % OS.get_process_id()
	root.add_child(game)
	game.start_game()
	game.set_physics_process(false)
	await physics_frame
	game.clock = 120
	game.intersection_clock = 15
	game.weather = true
	game.pedestrians[7].position = Vector3(-5.05,0.16,22)
	game.pedestrians[7].rotation.y = 1.4
	for step in 15:
		game.update_traffic(1.0/60.0)
	game.intersection_clock = 15
	var saved: Vector3 = game.traffic[0].position
	var speed: float = game.traffic_speed[0]
	game.save_game()
	game.traffic[0].position = Vector3.ZERO
	game.traffic_speed[0] = 0
	game.clock = 12
	game.weather = false
	game.intersection_clock = 3
	game.pedestrians[7].position = Vector3.ZERO
	game.load_game()
	assert(game.traffic[0].position.distance_to(saved) < 0.01)
	assert(speed > 0 and is_equal_approx(game.traffic_speed[0],speed))
	assert(game.clock == 120 and game.intersection_clock == 15)
	assert(game.weather and game.atmosphere.rain.emitting)
	assert(game.sun.light_energy < 0.25 and game.last_signal_phase == 2)
	assert(game.pedestrians[7].position.is_equal_approx(Vector3(-5.05,0.16,22)))
	assert(is_equal_approx(game.pedestrians[7].rotation.y,1.4))
	var data = JSON.parse_string(FileAccess.get_file_as_string(game.save_path))
	data.traffic[0][3] = 999
	assert(not game.restore_snapshot(data))
	data.erase("traffic")
	data.city_time = -1
	assert(not game.restore_snapshot(data) and game.clock == 120)
	for field in ["city_time","signals","walkers"]:
		data.erase(field)
	data.city.day = 8
	data.elapsed = 9.5
	assert(game.restore_snapshot(data))
	assert(game.clock == 249.5 and game.intersection_clock == 249.5)
	assert(game.pedestrians[7].position.is_equal_approx(game.CitizenRoute.position_at(7,true,249.5)))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	game.queue_free()
	await process_frame
	print("Midnight reload, signals, pedestrians and legacy time passed")
	quit()
