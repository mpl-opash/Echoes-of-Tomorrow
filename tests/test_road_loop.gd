extends SceneTree
const Loop = preload("res://game/road_loop.gd")

func _initialize() -> void:
	Engine.physics_ticks_per_second = 30
	run.call_deferred()

func run() -> void:
	var inner := Loop.points(true)
	var outer := Loop.points(false)
	for a in inner:
		for b in outer:
			assert(a.distance_to(b) > 4.99)
	assert(Loop.approach(Vector3(-9.5,0,0),Vector3(34.5,0,0),true) == 3.0)
	assert(Loop.approach(Vector3(0,0,30.5),Vector3(0,0,34.5),false) == 3.0)
	var game = preload("res://game/main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	await physics_frame
	var walker = game.pedestrians[0]
	var first = game.traffic[0]
	walker.position = first.position + Vector3.RIGHT * 2.5
	game.update_traffic(1.0/30.0)
	assert(game.traffic_speed[0] == 0.0)
	walker.position = Vector3.ZERO
	var changes := [0,0,0,0]
	for tick in range(3900):
		var before = game.traffic_index.duplicate()
		game.update_traffic(1.0/30.0)
		assert(Loop.valid(Loop.snapshot(game.traffic,game.traffic_index,game.traffic_speed),game.traffic_routes))
		await physics_frame
		for i in range(4):
			if before[i] != game.traffic_index[i]:
				changes[i] += 1
	print("Waypoints reached ", changes)
	for count in changes:
		assert(count >= inner.size())
	game.queue_free()
	await process_frame
	print("Road loop passed")
	quit()
