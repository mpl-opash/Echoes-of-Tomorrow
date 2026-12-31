extends SceneTree
const Sense = preload("res://game/perception.gd")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	assert(Sense.detects(11,1,false,false,false))
	assert(not Sense.detects(11,1,false,false,true))
	assert(not Sense.detects(7,1,true,false,false))
	assert(Sense.detects(7,-1,true,true,true))
	assert(not Sense.detects(1.7,-1,true,false,false))
	var game = preload("res://game/main.tscn").instantiate()
	root.add_child(game)
	game.start_game()
	game.set_physics_process(false)
	assert(game.player.has_node("CourierPack"))
	assert(get_nodes_in_group("lindens").size() == 12)
	game.state.stage = 4
	game.player.position = Vector3(0,0,8)
	game.guards[0].position = Vector3(0,0,6.3)
	game.guard_home[0] = game.guards[0].position
	game.guards[0].rotation.y = 0
	game.quiet = true
	await physics_frame
	await physics_frame
	game.update_guards(0.01)
	assert(game.guard_memory[0] == 0)
	game.attack()
	assert(game.guard_hp[0] == 0 and game.defeated == 1)
	game.queue_free()
	await create_timer(0.25).timeout
	print("Perception tests passed")
	quit()
