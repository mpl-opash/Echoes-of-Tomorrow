extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = preload("res://game/main.tscn").instantiate()
	root.add_child(game)
	game.start_game()
	var book = game.journal
	game.handle_action(KEY_TAB)
	assert(book.visible and game.paused and book.pages.size() == 2)
	var time: float = game.clock
	await physics_frame
	await physics_frame
	assert(game.clock == time)
	var key := InputEventKey.new()
	key.pressed = true
	key.physical_keycode = KEY_TAB
	game._unhandled_input(key)
	assert(not book.visible and not game.paused)
	game.state.stage = 5
	game.state.decision = "community"
	game.campaign.step = 1
	game.toggle_pause()
	game.open_journal()
	book.turn(-1)
	assert(book.pages.size() == 3 and book.page == 2)
	assert(book.body.text.contains(game.campaign.OPS[0][0][5]))
	assert(not book.body.text.contains(game.campaign.OPS[0][1][5]))
	assert(not book.body.text.contains(game.campaign.CHAPTERS[0].choices[0]))
	var action := InputEventAction.new()
	action.action = "ui_right"
	action.pressed = true
	game._unhandled_input(action)
	assert(book.page == 0)
	action.action = "ui_cancel"
	game._unhandled_input(action)
	assert(not book.visible and game.paused and game.pause_panel.visible)
	game.toggle_pause()
	assert(game.campaign.restore([0,0,0,0,0,1,0]))
	game.open_journal()
	assert(book.pages.size() == 10)
	book.turn(-1)
	assert(book.heading.text == "The Architect")
	assert(not book.body.text.contains("inverter"))
	book.turn(-1)
	assert(book.body.text.contains("Preserve living memory") and book.body.text.contains("Trust +20"))
	game.close_journal()
	game.queue_free()
	await process_frame
	print("Journal progression, hidden evidence and pause flow passed")
	quit()
