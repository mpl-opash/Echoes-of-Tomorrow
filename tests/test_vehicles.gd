extends SceneTree
const Vehicles = preload("res://game/vehicle_catalog.gd")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	assert(Vehicles.MODELS.size() == 4)
	assert(Vehicles.clamp_index(-5) == 0 and Vehicles.clamp_index(99) == 3 and Vehicles.clamp_index("bad") == 0)
	var game = preload("res://game/main.tscn").instantiate()
	game.save_path = "user://vehicles_test_%d.json" % OS.get_process_id()
	root.add_child(game)
	game.start_game()
	game.player.position = game.GARAGE
	game.car.position = game.GARAGE + Vector3.RIGHT * 3.0
	for expected in [1, 2, 3, 0]:
		game.cycle_vehicle()
		assert(game.vehicle_index == expected)
		if expected == 3:
			assert(game.car.find_child("SirenBar", true, false) != null)
	game.cycle_vehicle()
	game.cycle_vehicle()
	assert(game.vehicle_index == 2) # Utility Van
	game.save_game()
	game.vehicle_index = 0
	game.load_game()
	assert(game.vehicle_index == 2)
	for suffix in ["", ".bak"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path + suffix))
	game.queue_free()
	await process_frame
	print("Vehicle catalog, garage swap, cruiser siren and persistence passed")
	quit()
