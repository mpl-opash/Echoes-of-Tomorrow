extends SceneTree
const Talk = preload("res://game/conversations.gd")
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = preload("res://game/main.tscn").instantiate()
	game.save_path = "user://training_%d.json" % OS.get_process_id()
	root.add_child(game)
	game.start_game()
	await physics_frame
	game.city.witness("redevelopment:community",20)
	assert(Talk.words(game.city.residents[0],0).begins_with("I was there"))
	assert(not Talk.words(game.city.residents[5],0).contains("Arjun"))
	game.city.tick("community")
	assert(Talk.words(game.city.residents[5],0).contains("Word around"))
	game.city.witness("The Truth: Confess",20)
	assert(Talk.words(game.city.residents[0],0).contains("admitted"))
	assert(Talk.words(game.city.residents[0],1).contains("keys"))
	game.player.position = Vector3(12,0,0)
	game.pedestrians[24].position = Vector3(13,0,0)
	game.inspect_resident()
	assert(game.speaker == 24 and game.notice.contains("Diya"))
	game.state.cash = 29
	game.sponsor_resident()
	assert(game.state.cash == 29 and game.city.jobs == 10)
	game.state.cash = 60
	game.inspect_resident()
	game.sponsor_resident()
	assert(game.state.cash == 30 and game.city.jobs == 11)
	game.sponsor_resident()
	assert(game.state.cash == 30)
	game.load_checkpoint()
	assert(game.city.residents[24].employed)
	assert(game.city.residents[24].trust == 15)
	game.city.tick("community")
	assert(game.city.jobs == 13 and game.city.residents[24].employed)
	assert(game.city.residents[11].employed and not game.city.residents[12].employed)
	assert(game.city.forecast("community",20).jobs == 25)
	var bad = game.city.snapshot()
	bad.jobs += 1
	assert(not game.city.restore(bad))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path + ".auto"))
	game.queue_free()
	await process_frame
	print("Conversations, training and persistent employment passed")
	quit()
