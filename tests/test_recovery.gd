extends SceneTree
const Recovery = preload("res://game/recovery.gd")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = preload("res://game/main.tscn").instantiate()
	root.add_child(game)
	game.start_game()
	game.set_physics_process(false)
	await physics_frame
	await physics_frame
	for bay in Recovery.BAYS:
		var selected := Recovery.nearest(game,bay[1])
		assert(selected.get("point") == bay[1],str(bay))
	game.box(game,Vector3(-12,1,-2),Vector3(1,2,1),Color.WHITE,true)
	await physics_frame
	await physics_frame
	assert(Recovery.nearest(game,Vector3(-12,0,-2)).point != Vector3(-12,0,-2))
	game.state.stage = 5
	game.state.decision = "community"
	game.state.cash = 125
	game.jobs.active = 1
	game.jobs.checkpoint = 1
	game.campaign.step = 1
	game.player.position = game.car.position + Vector3.RIGHT*2
	game.toggle_vehicle()
	assert(game.driving)
	game.health = 0
	game.speed = 12
	game.guard_windups[0] = 0.2
	game.show_cinematic("Test","Test")
	game._physics_process(1.0/60)
	assert(not game.driving and game.health == 100 and game.speed == 0)
	assert(game.player.visible and game.player.collision_layer == 1)
	assert(game.guard_windups[0] == 0 and not game.cinematic_panel.visible)
	assert(game.player.position.distance_to(game.car.position) < 4)
	game.toggle_vehicle()
	assert(game.driving)
	game.health = 38
	game.toggle_pause()
	game.request_recovery()
	game._physics_process(1.0/60)
	assert(not game.paused and not game.driving and game.health == 38)
	game.player.position = Vector3(105,0,0)
	game._physics_process(1.0/60)
	assert(game.player.position.x < 98 and game.health == 38)
	assert(game.state.cash == 125 and game.state.stage == 5)
	assert(game.jobs.active == 1 and game.jobs.checkpoint == 1 and game.campaign.step == 1)
	game.queue_free()
	await process_frame
	print("Recovery bays, defeat, boundaries and manual towing passed")
	quit()
