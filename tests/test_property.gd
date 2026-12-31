extends SceneTree
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = preload("res://game/main.tscn").instantiate()
	root.add_child(game)
	game.start_game()
	game.save_path = "user://property_test_%d.json" % OS.get_process_id()
	await physics_frame
	var state = game.state
	var sites = game.property
	var origin: Vector3 = sites.SITES[0].pos
	sites.interact(origin,state)
	assert(sites.owned.is_empty() and state.cash == 0)
	state.cash = 2000
	sites.interact(origin,state,true)
	assert(state.cash == 2000)
	for site in sites.SITES:
		sites.interact(site.pos,state)
		var balance: int = state.cash
		sites.interact(site.pos,state)
		assert(state.cash == balance)
	assert(sites.daily() == 89 and state.cash == 990)
	sites.interact(origin,state,true)
	sites.interact(origin,state,true)
	assert(state.cash == 918 and sites.daily() == 101)
	assert(not sites.restore([0],[1]) and sites.daily() == 101)
	assert(not sites.restore([1,1]) and not sites.restore([0.5]))
	game.player.position = game.GARAGE
	game.business_action()
	game.player.position = game.DEPOT
	game.business_action()
	assert(state.cash == 806)
	game.player.position = game.CUSTOMER
	game.business_action()
	assert(state.cash == 861)
	game.health = 15
	game.player.position = sites.SITES[4].pos
	game.venue_action()
	assert(game.health == 100 and state.cash == 861)
	game.stamina = 0
	game.player.position = sites.SITES[3].pos
	game.venue_action()
	assert(game.stamina == 100)
	game.sim_elapsed = 29.99
	game.save_game()
	game.load_game()
	assert(game.property.daily() == 101)
	game._physics_process(0.02)
	assert(game.state.cash == 962)
	game._physics_process(0.02)
	assert(game.state.cash == 962)
	var legacy = JSON.parse_string(FileAccess.get_file_as_string(game.save_path))
	legacy.erase("elapsed")
	legacy.erase("improvements")
	legacy.properties = [0,2]
	assert(game.restore_snapshot(legacy))
	assert(game.property.daily() == 37 and game.sim_elapsed == 0)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	game.queue_free()
	await process_frame
	print("Property economy and migration passed")
	quit()
