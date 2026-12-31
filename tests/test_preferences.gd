extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = preload("res://game/main.tscn").instantiate()
	game.prefs.path = "user://prefs_test_%d.cfg" % OS.get_process_id()
	root.add_child(game)
	game.open_settings()
	var panel = game.prefs
	assert(panel.visible and not game.title_panel.visible)
	panel.rows.get_child(1).item_selected.emit(3) # Ultra preset
	panel.rows.get_child(3).value = 150
	panel.rows.get_child(5).value = 0
	panel.rows.get_child(6).button_pressed = false
	panel.rows.get_child(7).button_pressed = true
	panel.rows.get_child(8).button_pressed = true
	assert(game.graphics_quality == 3 and AudioServer.is_bus_mute(0))
	panel.rows.get_child(9).item_selected.emit(1) # Hindi
	assert(game.prefs.language == "hi")
	panel.close()
	assert(game.title_panel.visible)
	game.start_game()
	game.toggle_pause()
	game.open_settings()
	panel.close()
	assert(game.paused and game.pause_panel.visible)
	var copy = preload("res://game/preferences.gd").new()
	copy.path = panel.path
	root.add_child(copy)
	assert(copy.invert and copy.reduced_motion and not copy.follow_car)
	assert(copy.volume == 0 and copy.sensitivity == 150 and copy.quality == 3 and copy.language == "hi")
	var config := ConfigFile.new()
	config.set_value("settings","quality",99)
	config.set_value("settings","sensitivity","bad")
	config.set_value("settings","volume",-200)
	config.set_value("settings","language","xx")
	config.save(copy.path)
	copy.load_values()
	assert(copy.quality == 3 and copy.sensitivity == 150 and copy.volume == 0 and copy.language == "en")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(panel.path))
	copy.queue_free()
	game.queue_free()
	await process_frame
	print("Settings menu, Ultra preset, language and saved preferences passed")
	quit()
