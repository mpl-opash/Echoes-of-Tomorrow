extends SceneTree
const Legacy = preload("res://game/aftermath.gd")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var paths := ["0000000", "0000010", "1111010", "0000001", "1111111", "1111101", "1111100"]
	for path in paths:
		var game = preload("res://game/main.tscn").instantiate()
		game.save_path = "user://aftermath_%d.json" % OS.get_process_id()
		root.add_child(game)
		game.start_game()
		game.state.stage = 5
		game.state.decision = "community"
		var choices := []
		for digit in path:
			choices.append(int(digit))
		assert(game.campaign.restore(choices))
		var data: Array = Legacy.PROJECTS[game.campaign.ending()]
		game.update_world()
		assert(game.campaign_marker.position == data[2])
		game.player.position = data[2]
		game.interact()
		assert(Legacy.stage(game.campaign,game.state) == 0)
		game.echo = true
		game.interact()
		game.load_checkpoint()
		assert(game.campaign_marker.position == data[3])
		game.player.position = data[3]
		game.echo = false
		game.interact()
		game.load_checkpoint()
		assert(Legacy.active(game.campaign,game.state,data[0]))
		assert(not game.campaign_marker.visible)
		game.echo = true
		game.update_world()
		assert(game.future_props.find_children("InterventionStatus","Label3D",true,false)[0].text.contains("RESTORED"))
		assert(game.future_props.find_children("InterventionStatus","Label3D",true,false)[0].global_position.is_equal_approx(data[2]+Vector3.UP*4.4))
		game.interact()
		assert(game.state.trust == 5 and game.city.rumors.size() == 1)
		match data[0]:
			"grid", "journal":
				game.player.position = game.VENUES[0].pos
				game.health = 10
				game.venue_action()
				assert(game.health == 100)
			"press":
				var key := InputEventKey.new()
				key.physical_keycode = KEY_K
				key.pressed = true
				game.player.position = game.jobs.JOBS[0].start
				for i in 3:
					game._unhandled_input(key)
					game.player.position = game.jobs.target()
				assert(game.state.cash == 60)
			"vault", "tower":
				game.sim_elapsed = 29.99
				game._physics_process(0.02)
				assert(game.state.cash == 10)
			"tools":
				game.player.position = game.GARAGE
				game.car.position = game.GARAGE + Vector3.RIGHT*3
				game.customize_car()
				assert(game.paint_index == 1 and game.state.cash == 0)
			"mesh":
				game.business.owned = true
				game.business.stock = 1
				game.player.position = game.CUSTOMER
				game.business_action()
				assert(game.state.cash == 55)
		for suffix in [".auto",".auto.bak"]:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path+suffix))
		game.queue_free()
		await process_frame
	print("All seven aftermath missions and benefits passed")
	quit()
