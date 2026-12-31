extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = preload("res://game/main.tscn").instantiate()
	root.add_child(game)
	game.start_game()
	game.set_physics_process(false)
	game.state.stage = 4
	game.player.position = Vector3(0,0,8)
	game.guards[0].position = Vector3(0,0,6.6)
	game.guards[1].position = Vector3(0,0,-6)
	await physics_frame
	await physics_frame
	game.update_guards(0.01)
	assert(game.guard_windups[0] > 0 and game.health == 100)
	assert(game.guard_memory[1] > 0 and game.guard_memory[2] == 0)
	assert(game.combat_hint().contains("Block now"))
	game.counter()
	assert(game.stamina == 80 and game.guard_stun[0] > 0)
	game.update_guards(0.4)
	assert(game.health == 100 and game.guard_windups[0] == 0)
	game.attack()
	assert(game.guard_hp[0] == 30)
	game.update_guards(2.0)
	game.update_guards(0.01)
	game.stamina = 19
	game.counter()
	game.update_guards(0.31)
	assert(game.health == 92 and game.stamina == 19)
	game.update_guards(2.0)
	assert(game.guard_windups[0] > 0)
	game.player.position.z += 4
	game.update_guards(0.35)
	assert(game.health == 92)
	game.queue_free()
	await create_timer(0.25).timeout
	print("Combat tests passed")
	quit()
