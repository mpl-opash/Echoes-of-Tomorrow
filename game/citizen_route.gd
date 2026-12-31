extends RefCounted
# Separate outbound and inbound lanes reduce head-on pedestrian conflicts.
static func route(id: int, employed: bool) -> Array[Vector3]:
	var side: float = 1.0 if id % 2 == 0 else -1.0
	var end: float = 33.0 if employed else 17.0
	return [Vector3(side*5.05,0,-end), Vector3(side*5.05,0,end), Vector3(side*5.95,0,end), Vector3(side*5.95,0,-end)]

static func position_at(id: int, employed: bool, seconds: float) -> Vector3:
	var points: Array[Vector3] = route(id, employed)
	var perimeter: float = 0.0
	for i in range(points.size()):
		perimeter += points[i].distance_to(points[(i+1)%points.size()])
	var distance: float = fposmod(seconds*1.2 + float(id)*7.3, perimeter)
	for i in range(points.size()):
		var a: Vector3 = points[i]
		var b: Vector3 = points[(i+1)%points.size()]
		var length: float = a.distance_to(b)
		if distance <= length:
			return a.lerp(b,distance/length)
		distance -= length
	return points[0]

static func activity(employed: bool, seconds: float) -> String:
	# Match the lighting cycle: noon at zero, midnight at 120 seconds.
	var hour: float = fposmod(seconds/10.0+12.0,24.0)
	if hour < 6.0 or hour >= 22.0:
		return "Returning home"
	if employed and hour >= 8.0 and hour < 17.0:
		return "Commuting / working"
	return "Running errands"
