extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = preload("res://game/main.tscn").instantiate()
	root.add_child(game)
	await physics_frame
	await physics_frame
	var exclusions: Array[RID] = []
	for actor in game.find_children("*","CharacterBody3D",true,false):
		exclusions.append(actor.get_rid())
	var query := PhysicsShapeQueryParameters3D.new()
	query.exclude = exclusions
	var shape := BoxShape3D.new()
	query.shape = shape
	var space = game.get_world_3d().direct_space_state
	var position: Vector3 = game.player.position
	var car: Vector3 = game.car.position
	var destinations := []
	for point in game.locations:
		destinations.append([point,false])
	for chapter in game.campaign.CHAPTERS.size():
		for task in game.campaign.OPS[chapter]:
			destinations.append([task[1],task[3]])
		destinations.append([game.campaign.CHAPTERS[chapter].location,false])
	for project in game.Aftermath.PROJECTS.values():
		destinations.append([project[2],false])
		destinations.append([project[3],false])
	var map = game.minimap
	map.has_objective = true
	map.objective = Vector3(40,0,-23)
	map.personal_car = car
	map.collect_car = true
	assert(map.destination() == car)
	map.driving = true
	assert(map.destination() == map.objective)
	map.job_active = true
	map.prefer_job = true
	map.job_target = Vector3(-60,0,40)
	assert(map.destination() == map.job_target)
	map.prefer_job = false
	assert(map.destination() == map.objective)
	var checked := 0
	for stop in destinations:
		var legs := [[car,false],stop] if stop[1] else [stop]
		for leg in legs:
			var target: Vector3 = leg[0]
			var driving: bool = leg[1]
			game.minimap.driving = driving
			var route: PackedVector2Array = game.minimap.road_route(position,target)
			if route.is_empty() or route[-1].distance_to(Vector2(target.x,target.z)) >= 4:
				push_error("Unreachable destination %s" % target)
				quit(1)
				return
			shape.size = Vector3(3.86,1.28,3.86) if driving else Vector3(0.85,1.78,0.85)
			for i in range(route.size()):
				var point := route[i]
				query.transform = Transform3D(Basis.IDENTITY,Vector3(point.x,shape.size.y/2+0.02,point.y))
				var motion := route[mini(i+1,route.size()-1)]-point
				query.motion = Vector3(motion.x,0,motion.y)
				if not space.intersect_shape(query,1).is_empty() or space.cast_motion(query)[0] < 1.0:
					push_error("Blocked at %s on route to %s" % [point,target])
					quit(1)
					return
				checked += 1
			position = Vector3(route[-1].x,0,route[-1].y)
			if driving:
				car = position
	print("Campaign access passed across %d samples" % checked)
	game.queue_free()
	await process_frame
	quit()
