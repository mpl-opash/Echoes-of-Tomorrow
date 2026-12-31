extends Node

# Launch with -- --benchmark. Never open or write a player save.
func run(game: Node) -> void:
	var dry := DisplayServer.get_name() == "headless"
	var tree := get_tree()
	game.start_game()
	var results := []
	for quality in range(3):
		game.graphics_quality = quality
		game.apply_graphics_quality()
		for wet in [false,true]:
			game.weather = wet
			game.clock = 110.0 if wet else 0.0
			game.yaw = 0.0
			for frame in range(3 if dry else 45):
				await tree.process_frame
			var samples := PackedFloat64Array()
			var start := Time.get_ticks_usec()
			var previous := start
			var duration := 100000 if dry else 10000000
			while previous - start < duration:
				game.yaw = TAU * float(previous - start) / duration
				await tree.process_frame
				var now := Time.get_ticks_usec()
				samples.append((now - previous) / 1000.0)
				previous = now
			if dry:
				continue
			samples.sort()
			var label := "%s_%s" % [["low","medium","high"][quality],"rain" if wet else "clear"]
			var shot := game.get_viewport().get_texture().get_image()
			if shot == null or shot.save_png("user://"+label+".png") != OK:
				push_error("Capture failed for " + label)
				tree.quit(1)
				return
			results.append({"scene":label,"frames":samples.size(),"mean_fps":samples.size()*1000000.0/(previous-start),"p99_ms":samples[ceili(samples.size()*0.99)-1],"max_ms":samples[-1]})
	game.weather = false
	for stage in [0,2,4]:
		game.state.stage = stage
		game.player.position = game.locations[stage]+Vector3.BACK*2 if stage != 4 else game.guard_home[0]+Vector3.BACK*3
		game.yaw = 0
		if stage != 4:
			game.show_cinematic("ARJUN" if stage == 0 else "MAYA","Dialogue framing test")
		await tree.create_timer(.08 if dry else 1.2).timeout
		if not dry:
			var capture := game.get_viewport().get_texture().get_image()
			if capture == null or capture.save_png("user://encounter_%d.png" % stage) != OK:
				tree.quit(1)
				return
		game.handle_action(KEY_ENTER)
	if dry:
		print("Benchmark flow verified. Headless mode supplies no graphics measurements.")
	else:
		var file := FileAccess.open("user://benchmark.json",FileAccess.WRITE)
		if file == null:
			tree.quit(1)
			return
		file.store_string(JSON.stringify({"os":OS.get_name(),"gpu":RenderingServer.get_video_adapter_name(),"cpu":OS.get_processor_name(),"resolution":str(game.get_viewport().size),"vsync":DisplayServer.window_get_vsync_mode(),"results":results},"  "))
		file.close()
	tree.quit()
