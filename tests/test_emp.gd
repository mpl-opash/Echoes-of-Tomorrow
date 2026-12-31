extends SceneTree
const Vehicles = preload("res://game/vehicle_catalog.gd")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	assert(Vehicles.drain_fuel(100.0, 20.0, 10.0) < 100.0)
	assert(Vehicles.effective_top_speed(0, 0.0) == 4.0)
	assert(Vehicles.refuel_cost(100.0) == 0 and Vehicles.refuel_cost(60.0) > 0)
	var game = preload("res://game/main.tscn").instantiate()
	game.save_path = "user://emp_test_%d.json" % OS.get_process_id()
	root.add_child(game)
	game.start_game()
	game.state.stage = 4
	game.state.decision = "community"
	game.guards[0].position = game.player.position + Vector3.FORWARD * 3.0
	await physics_frame
	await physics_frame
	var hits: int = game.emp.trigger(game)
	assert(hits == 1 and game.guard_stun[0] > 2.0 and game.stamina < 100.0)
	assert(game.emp.trigger(game) == 0) # On cooldown
	game.fuel = 42.5
	game.save_game()
	game.fuel = 10.0
	game.load_game()
	assert(is_equal_approx(game.fuel, 42.5))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	game.queue_free()
	await process_frame
	print("EMP pulse stun, cooldown, fuel drain/limp and persistence passed")
	quit()
