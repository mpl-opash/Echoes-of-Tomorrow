extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var scene = preload("res://game/main.tscn")
	var game = scene.instantiate()
	root.add_child(game)
	var path := "user://checkpoint_%d_%d.json" % [OS.get_process_id(),Time.get_ticks_usec()]
	game.save_path = path
	game.continue_game()
	assert(game.starting and game.title_status.text.contains("No valid manual"))
	game.load_checkpoint()
	assert(game.starting and game.title_status.text.contains("No valid checkpoint"))
	game.start_game()
	game.save_game()
	var manual := FileAccess.get_file_as_string(path)
	for stage in range(2):
		game.player.position = game.locations[stage]
		game.interact()
	assert(FileAccess.get_file_as_string(path) == manual)
	game.queue_free()
	await process_frame
	game = scene.instantiate()
	root.add_child(game)
	game.save_path = path
	game.load_checkpoint()
	assert(not game.starting and game.state.stage == 2)
	game.load_game()
	assert(game.state.stage == 0)
	var broken := FileAccess.open(path+".auto",FileAccess.WRITE)
	broken.store_string("{}")
	broken.close()
	game.load_checkpoint()
	assert(game.state.stage == 1 and game.notice.contains("backup"))
	game.save_game()
	game.player.position = game.locations[1]
	game.interact()
	assert(JSON.parse_string(FileAccess.get_file_as_string(path+".auto.bak")).story.stage == 1)
	game.load_checkpoint()
	assert(game.state.stage == 2)
	game.load_game()
	assert(game.state.stage == 1)
	for suffix in ["",".bak",".auto",".auto.bak"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	game.queue_free()
	await process_frame
	print("Independent checkpoints and backup recovery passed")
	quit()
