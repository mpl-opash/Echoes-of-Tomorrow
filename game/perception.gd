extends RefCounted

static func detects(distance: float, alignment: float, quiet: bool, alerted: bool, rain: bool) -> bool:
	if distance <= (1.1 if quiet and not alerted else 2.5):
		return true
	if alerted:
		return distance < 12.0
	var radius := 6.0 if quiet else 12.0
	if rain:
		radius *= 0.8
	return distance < radius and alignment >= (0.5 if quiet else -0.15)
