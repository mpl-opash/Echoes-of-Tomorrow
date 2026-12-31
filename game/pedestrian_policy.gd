extends RefCounted
# Local yielding policy; all distances are horizontal metres.
static func pace(clearance: float, vehicle_clearance: float) -> float:
	return minf(1.5, minf(clampf((clearance-0.55)*2.0,0.0,1.5),clampf((vehicle_clearance-1.8)*1.2,0.0,1.5)))

static func ahead_distance(origin: Vector3, direction: Vector3, other: Vector3, width: float) -> float:
	var offset := other-origin
	offset.y = 0.0
	var forward := offset.dot(direction)
	if forward <= 0.0 or (offset-direction*forward).length() > width:
		return 100.0
	return forward
