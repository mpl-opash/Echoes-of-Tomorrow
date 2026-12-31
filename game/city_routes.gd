extends RefCounted

# One metre cells. Inflate buildings by the actor's turning clearance.
var walk := AStarGrid2D.new()
var drive := AStarGrid2D.new()

func build(world: Node3D) -> void:
	for grid in [walk,drive]:
		grid.region = Rect2i(-97,-97,195,195)
		grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
		grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
		grid.update()
	for x in range(-97,98):
		for z in range(-97,98):
			if mini(absi(x),absi(absi(x)-40)) > 3 and mini(absi(z),absi(absi(z)-40)) > 3:
				drive.set_point_weight_scale(Vector2i(x,z),3.0)
	for node in world.find_children("*","CollisionShape3D",true,false):
		if not node.get_parent() is StaticBody3D or not node.shape is BoxShape3D:
			continue
		var half: Vector3 = node.shape.size * 0.5
		var p: Vector3 = node.global_position
		if p.y + half.y <= 0.01 or p.y - half.y > 1.8:
			continue
		for grid in [walk,drive]:
			var margin := 2.0 if grid == drive else 0.5
			var low := Vector2i(ceili(p.x-half.x-margin),ceili(p.z-half.z-margin))
			var high := Vector2i(floori(p.x+half.x+margin),floori(p.z+half.z+margin))
			grid.fill_solid_region(Rect2i(low,high-low+Vector2i.ONE))

func cell(point: Vector3) -> Vector2i:
	return Vector2i(clampi(roundi(point.x),-97,97),clampi(roundi(point.z),-97,97))

func nearest(grid: AStarGrid2D, point: Vector2i) -> Vector2i:
	if not grid.is_point_solid(point):
		return point
	var best := point
	var score := INF
	for x in range(-6,7):
		for z in range(-6,7):
			var candidate := point + Vector2i(x,z)
			if x*x+z*z < score and grid.is_in_boundsv(candidate) and not grid.is_point_solid(candidate):
				score = x*x+z*z
				best = candidate
	return best

func path(origin: Vector3, destination: Vector3, driving: bool) -> PackedVector2Array:
	var grid := drive if driving else walk
	var start := nearest(grid,cell(origin))
	var end := nearest(grid,cell(destination))
	if grid.is_point_solid(start) or grid.is_point_solid(end):
		return PackedVector2Array()
	return grid.get_point_path(start,end)
