extends SceneTree
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = preload("res://game/main.tscn").instantiate()
	root.add_child(game)
	game.start_game()
	game.set_physics_process(false)
	var link = game.uplink
	link.game = game
	link.host = true
	link.approved = true
	link.linked = true
	link.age = 0
	link.apply_command(1)
	assert(link.command == 1)
	link._process(.36)
	assert(link.require_release and link.command == 0)
	link.apply_command(16)
	assert(link.command == 0)
	link.apply_command(0)
	link.apply_command(16)
	assert(link.command == 16)
	game.driving = true
	link.apply_command(32)
	assert(link.command == 0 and link.require_release)
	game.driving = false
	link._process(2.1)
	assert(not link.linked)
	link.host = false
	var data := PackedFloat32Array()
	data.resize(17)
	data[1] = NAN
	link.radar(data)
	assert(link.telemetry.is_empty())
	data[1] = 0
	link.radar(data)
	assert(link.telemetry.size()==17)
	game.animate_humanoid(game.player,0)
	assert(is_zero_approx(game.player.get_node("LegL/Knee/Ankle").rotation.x))
	game.player.set_meta("stride_phase",1.5)
	game.animate_humanoid(game.player,4)
	assert(absf(game.player.get_node("LegL/Knee/Ankle").rotation.x)>.2)
	game.queue_free()
	await create_timer(.2).timeout
	print("Pilot input gating, radar validation and ankle poses passed")
	quit()
