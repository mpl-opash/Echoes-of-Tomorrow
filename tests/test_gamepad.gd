extends SceneTree
const Pad = preload("res://game/gamepad.gd")

func press(game: Node, button: JoyButton) -> void:
	var event := InputEventJoypadButton.new()
	event.device = 0
	event.button_index = button
	event.pressed = true
	game._unhandled_input(event)

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	assert(Pad.stick(Vector2(0.12,0.1)) == Vector2.ZERO)
	assert(Pad.stick(Vector2(0.5,0)).length() < 0.5)
	assert(is_equal_approx(Pad.stick(Vector2.ONE).length(),1))
	assert(Pad.trigger(0.02) == 0 and Pad.trigger(1) == 1)
	assert(Pad.command(JOY_BUTTON_DPAD_RIGHT,false,false,true) == KEY_2)
	assert(Pad.command(JOY_BUTTON_DPAD_RIGHT,true,false,false) == KEY_N)
	var game = preload("res://game/main.tscn").instantiate()
	game.save_path = "user://pad_%d.json" % OS.get_process_id()
	root.add_child(game)
	await process_frame
	assert(root.gui_get_focus_owner().text == "New game")
	game.start_game()
	game.player.position = game.locations[0]
	press(game,JOY_BUTTON_A)
	assert(game.state.stage == 1 and game.cinematic_time > 0)
	press(game,JOY_BUTTON_B)
	assert(game.cinematic_time == 0)
	game.player.position = game.car.position + Vector3.RIGHT*2
	press(game,JOY_BUTTON_Y)
	assert(game.driving)
	press(game,JOY_BUTTON_X)
	assert(game.rig.mode == 1)
	press(game,JOY_BUTTON_START)
	assert(game.paused and root.gui_get_focus_owner().text == "Resume")
	press(game,JOY_BUTTON_B)
	assert(not game.paused)
	game.controller_changed(0,false)
	assert(game.paused and game.pad.device == -1)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+".auto"))
	game.queue_free()
	await process_frame
	print("Controller mappings, focus and disconnect passed")
	quit()
