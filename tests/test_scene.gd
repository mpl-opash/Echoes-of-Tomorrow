extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = preload("res://game/main.tscn").instantiate()
	root.add_child(game)
	game.save_path = "user://test_campaign_%d.json" % OS.get_process_id()
	game.start_game()
	await physics_frame
	var rims = game.car.find_children("Rim","Node3D",true,false)
	assert(rims.size() == 4)
	var before = rims[0].global_transform.basis
	game.roll_wheels(game.car,5.0,0.1)
	assert(not before.is_equal_approx(rims[0].global_transform.basis))
	game.set_brakes(game.car,true)
	assert(game.car.get_meta("lamps")[0].material_override.emission_enabled)
	game.set_brakes(game.car,false)
	assert(not game.car.get_meta("lamps")[0].material_override.emission_enabled)
	game.paint_index = 3
	game.apply_car_paint()
	var painted := 0
	for part in game.car.find_children("*","MeshInstance3D",true,false):
		if part.is_in_group("body_paint"):
			assert(part.material_override.albedo_color == game.PAINTS[3])
			painted += 1
	assert(painted >= 4)
	game.player.set_meta("stride_phase",0.0)
	game.animate_humanoid(game.player,4.0)
	assert(game.player.get_node("LegL/Knee").rotation.x < -0.5)
	game.animate_humanoid(game.player,0.0)
	assert(is_zero_approx(game.player.get_node("LegL/Knee").rotation.x))
	game.player.position = game.car.position + Vector3.RIGHT * 2
	game.toggle_vehicle()
	assert(game.driving)
	game.toggle_vehicle()
	assert(not game.driving)
	for step in range(5):
		game.player.position = game.locations[step]
		game.interact()
		if step == 3:
			game.select_option(0)
		assert(game.state.stage == step + 1)
		await physics_frame
	assert(game.echo)
	assert(game.future_props.get_child_count() == 3)
	assert(game.future_props.find_children("*","StaticBody3D",true,false).is_empty())
	assert(game.camera.far >= 270.0)
	game.property.owned = [0,2]
	game.jobs.active = 1
	game.jobs.checkpoint = 1
	game.save_game()
	var paths = {"0000000":"The New Civilization", "1111010":"The Liberator", "1111111":"The Emperor", "1111100":"The Ordinary Life"}
	for path in paths:
		game.load_game()
		assert(game.notice == "Story and district restored.")
		assert(game.campaign.index == 0)
		for digit in path:
			for task in game.campaign.OPS[game.campaign.index]:
				assert(game.campaign_marker.position == task[1])
				game.echo = task[2]
				if task[3] != game.driving:
					game.player.position = game.car.position + Vector3.RIGHT*2
					game.toggle_vehicle()
				assert(game.driving == task[3])
				if game.driving:
					game.car.position = task[1]
					game.speed = 0
				else:
					game.player.position = task[1]
				game.interact()
				assert(game.notice.begins_with(task[5]) and game.notice.ends_with("Checkpoint saved"))
				assert(game.campaign.case_notes().contains(task[5]))
				if game.campaign.index == 0 and game.campaign.step == 1:
					var original = game.save_path
					game.save_path += ".mid"
					game.save_game()
					game.campaign.step = 0
					game.load_game()
					assert(game.campaign.step == 1)
					DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
					game.save_path = original
			if game.driving:
				game.toggle_vehicle()
			game.player.position = game.campaign.current().location
			game.interact()
			assert(game.briefing)
			game.select_option(int(digit))
			await physics_frame
		assert(game.campaign.ending() == paths[path])
		assert(game.cinematic_panel.visible and game.cinematic_caption.text.contains(game.campaign.epilogue()))
	game.save_game()
	game.load_game()
	assert(game.campaign.ending() == "The Ordinary Life")
	var broken = FileAccess.open(game.save_path, FileAccess.WRITE)
	broken.store_string("{}")
	broken.close()
	game.load_game()
	assert(game.notice == "Recovered progress from backup.")
	assert(game.campaign.index == 0 and game.jobs.checkpoint == 1 and game.property.owned == [0,2])
	game.save_game()
	assert(JSON.parse_string(FileAccess.get_file_as_string(game.save_path + ".bak")).version == 5)
	for suffix in ["", ".bak", ".auto", ".auto.bak"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path + suffix))
	game.queue_free()
	await process_frame
	await create_timer(0.2).timeout
	print("Scene campaign and vehicle tests passed")
	quit()
