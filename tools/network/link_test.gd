extends SceneTree
func _initialize() -> void:
	run.call_deferred()
func run() -> void:
	var game = preload("res://game/main.tscn").instantiate()
	root.add_child(game)
	var link = game.uplink
	if link.host:
		game.start_game()
		game.health = 48
		game.paused = true
	else:
		link.set_process(false)
	for i in 160:
		await create_timer(.05).timeout
		if link.host:
			if link.partner != 0 and not link.approved and link.waiting < 29.6:
				assert(not link.linked and game.health == 48)
				link.admit()
				print("HOST APPROVAL PASS")
			if game.paused and link.linked:
				assert(game.health == 48 and link.command == 0)
				game.paused = false
			if game.health == 78 and game.rescue.cooldown > 0 and not link.linked and not game.rescue.manual:
				print("HOST PAUSE, HEAL AND RELEASE PASS")
				await create_timer(.5).timeout
				quit()
				return
		elif link.partner != 0:
			link.pilot.rpc_id(1,0 if link.telemetry.size() == 17 and link.telemetry[4] == 2 else 16)
			if link.telemetry.size() == 17 and link.telemetry[0] == 78:
				print("PILOT RADAR PASS")
				link.multiplayer.multiplayer_peer.close()
				quit()
				return
	push_error("Connection test failed")
	quit(1)
