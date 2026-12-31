extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = preload("res://game/main.tscn").instantiate()
	root.add_child(game)
	game.start_game()
	game.state.stage = 3
	game.state.cash = 100
	game.handle_action(KEY_T)
	assert(game.journal.visible and game.journal.body.text.contains("$150 cash") and game.journal.body.text.contains("$300 cash"))
	assert(game.state.cash == 100 and game.state.events.is_empty())
	game.close_journal()
	game.state.choose("community")
	game.state.advance("viewed_future")
	for pick in 2:
		game.campaign = game.Campaign.new()
		game.state.cash = 500
		for i in game.campaign.CHAPTERS.size():
			game.campaign.step = 2
			var before = game.city.snapshot()
			var story = game.state.snapshot()
			var report = game.Future.report(game)
			assert(report.contains(game.Future.SITES[i][1]) and report.contains(game.Future.SITES[i][2]))
			assert(before == game.city.snapshot() and story == game.state.snapshot() and game.campaign.index == i)
			assert(game.campaign.select(pick,game.state,game.city))
			game.echo = true
			game.update_world()
			var labels = game.future_props.find_children("*","Label3D",true,false)
			assert(labels[i].text == game.Future.SITES[i][pick+1])
			assert(labels[i].global_position.is_equal_approx(game.Future.SITES[i][0]+Vector3.UP*4.6))
			game.echo = false
			game.update_world()
			assert(game.future_props.get_child_count() == 0)
	game.queue_free()
	await process_frame
	print("Decision previews and 14 future landmark variants passed")
	quit()
