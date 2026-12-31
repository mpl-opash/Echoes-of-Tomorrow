extends SceneTree
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = preload("res://game/main.tscn").instantiate()
	root.add_child(game)
	game._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	assert(game.starting and not game.paused)
	game.start_game()
	game._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	game._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	assert(game.paused and game.pause_panel.visible)
	game.toggle_pause()
	game.open_journal()
	game._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	game.close_journal()
	assert(game.paused and game.pause_panel.visible)
	game.queue_free()
	await process_frame
	print("Focus loss and journal pause passed")
	quit()
