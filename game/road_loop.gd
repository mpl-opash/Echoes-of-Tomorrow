extends RefCounted

# Concentric quarter circles join the right-hand lanes around the district.
const STEPS := 8
const CENTER := 34.5
static func points(clockwise: bool) -> Array[Vector3]:
	var result: Array[Vector3] = []
	var radius := 3.0 if clockwise else 8.0
	for corner in range(4):
		var turn := Basis(Vector3.UP,-corner * PI / 2.0)
		for step in range(STEPS + 1):
			var angle := step * PI / (2.0 * STEPS)
			var radial := Vector3(sin(angle),0,-cos(angle))
			result.append(turn * (Vector3(CENTER,0,-CENTER) + radial * radius))
	if not clockwise:
		result.reverse()
	return result

# Only straight segments approach signals. Once committed, clear the crossing.
static func approach(pos: Vector3, target: Vector3, axis_x: bool) -> float:
	var along := pos.x if axis_x else pos.z
	var finish := target.x if axis_x else target.z
	if absf(finish) < CENTER - 0.01:
		return INF
	var remaining := (finish-along) * signf(finish)
	if remaining < 2.5:
		return INF
	var middle := remaining - CENTER
	return middle - 6.5 if middle >= 8.0 else remaining - 1.0

static func snapshot(cars: Array, indices: Array, speeds: Array) -> Array:
	var rows := []
	for i in cars.size():
		var car: CharacterBody3D = cars[i]
		rows.append([car.position.x,car.position.z,car.rotation.y,indices[i],speeds[i]])
	return rows

static func valid(rows: Variant, routes: Array) -> bool:
	if not rows is Array or rows.size() != routes.size():
		return false
	for i in routes.size():
		var row = rows[i]
		if not row is Array or row.size() != 5:
			return false
		for v in row:
			if not (v is int or v is float) or not is_finite(v):
				return false
		if row[3] < 0 or row[3] >= routes[i].size() or row[3] != int(row[3]) or row[4] < 0 or row[4] > 6 or absf(row[2]) > TAU:
			return false
		var index := int(row[3])
		var point := Vector3(row[0],0,row[1])
		var on_lane := Geometry3D.get_closest_point_to_segment(point,routes[i][index-1],routes[i][index])
		if not point.is_finite() or point.distance_to(on_lane) > 2.0:
			return false
	return true
