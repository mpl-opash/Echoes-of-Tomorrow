extends SceneTree
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = preload("res://game/main.tscn").instantiate()
	root.add_child(game)
	game.start_game()
	game.set_physics_process(false)
	var unit = game.rescue
	assert(get_nodes_in_group("furnished").size()==3)
	assert(game.sound.ambient.stream.get_length() >= 17.9)
	game.health = 0
	unit.tick(game,.1)
	assert(game.health == 0)
	game.health = 24
	game.driving = true
	unit.tick(game,.1)
	assert(game.health == 24 and not unit.visible)
	game.driving = false
	unit.tick(game,.1)
	assert(game.health == 54 and unit.cooldown == 60)
	game.handle_action(KEY_F7)
	assert(unit.manual)
	unit.treat(game)
	assert(game.health == 54)
	unit.cooldown = 0
	unit.offset = Vector3(3,0,0)
	unit.treat(game)
	assert(game.health == 54)
	unit.offset = Vector3.ZERO
	unit.treat(game)
	assert(game.health == 84)
	unit.cooldown = 0
	game.state.stage = 4
	game.guards[0].position = game.player.position + Vector3.FORWARD*1.6
	game.guard_windups[0] = .3
	var wall = game.box(game,game.player.position+Vector3(0,1.5,-.8),Vector3(2,3,.1),Color.WHITE,true)
	await physics_frame
	await physics_frame
	unit.tick(game,.01)
	unit.pulse(game)
	assert(game.guard_stun[0] == 0)
	wall.queue_free()
	await physics_frame
	await physics_frame
	unit.pulse(game)
	assert(game.guard_stun[0] == 3 and game.guard_windups[0] == 0 and unit.cooldown == 12)
	game.queue_free()
	await create_timer(.25).timeout
	print("Rescue drone checks passed")
	quit()
