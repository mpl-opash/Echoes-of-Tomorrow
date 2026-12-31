extends RefCounted

# Parking bays run east-west. Leave a clear strip beside the passenger door.
const BAYS = [
	["Arjun's garage",Vector3(-12,0,-2)],
	["Market approach",Vector3(13,0,2)],
	["Northern park",Vector3(0,0,-62)],
	["South market",Vector3(0,0,62)],
	["East depot",Vector3(59,0,0)],
	["West apartments",Vector3(-59,0,0)]
]

static func nearest(game: Node, origin: Vector3) -> Dictionary:
	var space = game.get_world_3d().direct_space_state
	var query := PhysicsShapeQueryParameters3D.new()
	query.exclude = [game.car.get_rid(),game.player.get_rid()]
	var bounds := BoxShape3D.new()
	bounds.size = Vector3(4.6,2.0,6.4)
	query.shape = bounds
	var best := INF
	var result := {}
	for bay in BAYS:
		var point: Vector3 = bay[1]
		var cost := origin.distance_squared_to(point)
		if cost >= best:
			continue
		query.transform = Transform3D(Basis.IDENTITY,point+Vector3.UP*1.04)
		if not space.intersect_shape(query,1).is_empty():
			continue
		var safe := true
		for guard in game.guards:
			if guard.visible and guard.position.distance_squared_to(point) < 16.0*16.0:
				safe = false
				break
		if not safe:
			continue
		for person in game.pedestrians:
			if person.position.distance_squared_to(point) < 4.0*4.0:
				safe = false
				break
		if safe:
			best = cost
			result = {"name":bay[0],"point":point}
	return result
