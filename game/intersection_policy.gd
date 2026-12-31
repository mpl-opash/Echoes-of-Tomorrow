extends RefCounted
# Alternating road phases with an all-red clearance interval.
static func green(axis_x: bool, elapsed: float) -> bool:
	var phase := fposmod(elapsed, 24.0)
	return (phase < 10.0) if axis_x else (phase >= 12.0 and phase < 22.0)

static func limit_speed(speed: float, distance: float, allowed: bool) -> float:
	if allowed or distance < 1.5:
		return speed
	return minf(speed, sqrt(6.0 * maxf(0.0, distance - 3.0)))
