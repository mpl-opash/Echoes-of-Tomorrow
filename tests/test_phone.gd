extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = preload("res://game/main.tscn").instantiate()
	root.add_child(game)
	game.start_game()
	game.handle_action(KEY_QUOTELEFT)
	assert(game.phone.visible and game.paused)
	assert(game.phone.body.text.contains("ARJUN"))
	var right := InputEventAction.new()
	right.action = "ui_right"
	right.pressed = true
	game._unhandled_input(right)
	assert(game.phone.tab == 1 and game.phone.body.text.contains("Maya Chen"))
	game._unhandled_input(right)
	assert(game.phone.tab == 2 and game.phone.body.text.contains("MERIDIAN CREDIT UNION"))
	game._unhandled_input(right)
	assert(game.phone.tab == 3 and game.phone.body.text.contains("EMP Pulse"))
	var close_key := InputEventKey.new()
	close_key.pressed = true
	close_key.physical_keycode = KEY_QUOTELEFT
	game._unhandled_input(close_key)
	assert(not game.phone.visible and not game.paused)
	game.queue_free()
	await process_frame
	print("In-game smartphone tabs, messages, bank and tools passed")
	quit()
