extends RefCounted
# Conservative following speed, reduced grip in rain and corner approach.
static func desired_speed(clearance: float, corner_distance: float, wet: bool) -> float:
	var braking := 3.0 if wet else 5.0
	var limit := 4.0 if wet else 6.0
	var following := sqrt(2.0 * braking * maxf(0.0, clearance - 3.0))
	var corner := sqrt(4.0 + 2.0 * braking * maxf(0.0, corner_distance - 2.0))
	return minf(limit, minf(following, corner))

# Predict a crossing up to 1.5 seconds ahead, keeping the current lane test too.
static func crossing_gap(offset: Vector3, direction: Vector3, motion: Vector3, speed: float) -> float:
	offset.y = 0
	motion.y = 0
	var ahead := offset.dot(direction)
	if ahead <= 0 or ahead > 18:
		return 100.0
	var side := Vector3(-direction.z,0,direction.x)
	var across := offset.dot(side)
	if absf(across) <= 1.45:
		return ahead
	var approach := speed - motion.dot(direction)
	if approach <= 0.1:
		return 100.0
	var horizon := minf(1.5,ahead/approach)
	return ahead if absf(across+motion.dot(side)*horizon) <= 1.45 else 100.0
