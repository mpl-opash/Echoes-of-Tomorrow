extends RefCounted
# Arcade bicycle model, speeds in metres per second.
const WHEELBASE := 2.7
static func next_speed(current: float, throttle: float, brake: bool, wet: bool, delta: float) -> float:
	var target := clampf(throttle, -1.0, 1.0) * (22.0 if throttle >= 0 else 7.0)
	var rate := 5.0 if absf(throttle) > 0.01 else 2.0
	if brake:
		target = 0.0
		rate = 12.0 if wet else 20.0
	elif current * target < 0.0:
		target = 0.0
		rate = 8.0
	return move_toward(current, target, rate * maxf(delta, 0.0))
static func turn_rate(speed: float, steering: float, wet: bool) -> float:
	var angle := wheel_angle(speed, steering)
	return clampf(speed / WHEELBASE * tan(angle), -1.8, 1.8) * (0.65 if wet else 1.0)

static func wheel_angle(speed: float, steering: float) -> float:
	return clampf(steering, -1.0, 1.0) * 0.48 / (1.0 + absf(speed) * 0.08)

# Cosmetic suspension response; does not change collision or tire forces.
static func body_lean(acceleration: float, speed: float, steering: float) -> Vector2:
	return Vector2(clampf(acceleration * 0.008, -0.09, 0.09), clampf(-steering * absf(speed) * 0.006, -0.12, 0.12))

# Glancing impacts transfer less energy than head-on impacts.
static func collision_damage(speed: float, alignment: float) -> float:
	var normal_speed := absf(speed) * clampf(absf(alignment), 0.0, 1.0)
	return clampf((normal_speed - 4.0) * 1.5, 0.0, 40.0)

static func retained_speed(speed: float, alignment: float) -> float:
	var inward := clampf(alignment,0.0,1.0)
	# Project the sliding velocity back onto the wheels' forward axis.
	return speed * (1.0 - inward * inward)
