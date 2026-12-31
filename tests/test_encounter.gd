extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = preload("res://game/main.tscn").instantiate()
	game.save_path = "user://encounter_%d.json" % OS.get_process_id()
	root.add_child(game)
	game.start_game()
	game.set_physics_process(false)
	game.state.stage = 4
	game.state.decision = "community"
	game.player.position = Vector3(0,0,8)
	game.guards[0].position = Vector3(0,0,6.6)
	game.guards[1].position = Vector3(0,0,-6)
	await physics_frame
	await physics_frame
	game.update_guards(0.01)
	assert(game.guard_windups[0] > 0)
	game.guard_stun[1] = 3.0
	game.guard_hp[2] = 0
	game.stamina = 9.0
	game.sprint_exhausted = true
	game.save_game()
	game.stamina = 100
	game.guards[0].position = game.guard_home[0]
	game.guard_memory.fill(0)
	game.load_game()
	assert(game.guards[0].position.distance_to(game.player.position) < 1.7)
	assert(game.guard_memory[0] > 4 and game.guard_memory[1] > 2)
	assert(game.guard_last_seen[1].is_equal_approx(game.player.position))
	assert(game.guard_stun[1] > 0 and not game.guards[2].visible)
	assert(game.stamina == 9 and game.sprint_exhausted)
	assert(game.guard_windups[0] == 0 and game.guard_cooldowns[0] > 1)
	game.update_guards(0.4)
	assert(game.health == 100)
	var data = JSON.parse_string(FileAccess.get_file_as_string(game.save_path))
	data.encounter.patrols[0][0] = 900
	assert(not game.restore_snapshot(data))
	assert(game.stamina == 9)
	data.erase("encounter")
	assert(game.restore_snapshot(data))
	assert(game.guards[0].position == game.guard_home[0] and game.stamina == 100)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	game.queue_free()
	await process_frame
	print("Encounter reload, pending strikes and legacy recovery passed")
	quit()
