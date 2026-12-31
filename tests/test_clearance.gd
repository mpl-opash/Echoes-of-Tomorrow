extends SceneTree
func _initialize() -> void:
	run.call_deferred()
func run() -> void:
	var game = preload("res://game/main.tscn").instantiate()
	game.save_path = "user://clearance_%d.json" % OS.get_process_id()
	root.add_child(game)
	game.start_game()
	game.set_physics_process(false)
	game.state.stage = 4
	game.state.decision = "community"
	game.guards[0].position = game.player.position+Vector3.FORWARD*1.5
	await physics_frame
	await physics_frame
	game.update_guards(.01)
	game.present_record()
	assert(game.clearance_time == 0)
	game.state.events.append("found_record")
	game.handle_action(KEY_BACKSPACE)
	assert(game.clearance_time == 25 and game.guard_memory.max()==0 and game.guard_windups.max()==0)
	game.update_guards(1)
	assert(game.health == 100 and game.clearance_time == 24)
	game.save_game()
	game.clearance_time = 0
	game.load_game()
	assert(game.clearance_time == 24 and game.clearance_cooldown == 89)
	game.attack()
	assert(game.clearance_time == 0)
	game.present_record()
	assert(game.clearance_time == 0)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	var i := 0
	for title in game.Aftermath.PROJECTS:
		game.show_cinematic(title,"",10)
		assert(game.rig.shot == i+2)
		assert(game.cinematic_duration >= 11.5 and game.sound.speech.stream.resource_path.ends_with("legacy%d.wav" % i))
		var project = game.Aftermath.PROJECTS[title]
		for j in 2:
			game.show_cinematic(project[1],project[4+j],9)
			assert(game.sound.speech.stream.resource_path.ends_with("legacy%d.wav" % (4+i*2+j)))
		i += 1
	game.queue_free()
	await create_timer(.25).timeout
	print("Evidence clearance and all 12 legacy recordings passed")
	quit()
