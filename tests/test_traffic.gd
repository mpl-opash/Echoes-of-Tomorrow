extends SceneTree
const Policy = preload("res://game/traffic_policy.gd")
func _initialize() -> void:
	if Policy.desired_speed(2.0, 30.0, false) != 0.0 or Policy.desired_speed(18.0, 30.0, true) >= Policy.desired_speed(18.0, 30.0, false) or Policy.desired_speed(18.0, 1.0, false) > 2.0:
		push_error("Traffic policy regression")
		quit(1)
		return
	assert(Policy.crossing_gap(Vector3(2.5,0,-6),Vector3.FORWARD,Vector3.LEFT*1.5,6)==6)
	assert(Policy.crossing_gap(Vector3(2.5,0,-6),Vector3.FORWARD,Vector3.RIGHT*1.5,6)==100)
	assert(Policy.crossing_gap(Vector3(0,0,3),Vector3.FORWARD,Vector3.ZERO,6)==100)
	print("Traffic policy passed")
	quit(0)
