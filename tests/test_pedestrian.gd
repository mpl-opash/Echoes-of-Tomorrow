extends SceneTree
const Policy = preload("res://game/pedestrian_policy.gd")
func _initialize() -> void:
	if Policy.pace(100,100) != 1.5 or Policy.pace(0.4,100) != 0.0 or Policy.pace(100,1.0) != 0.0:
		push_error("Pedestrian pace policy failed")
		quit(1)
		return
	if Policy.ahead_distance(Vector3.ZERO,Vector3.FORWARD,Vector3(0,0,-2),0.5) != 2.0 or Policy.ahead_distance(Vector3.ZERO,Vector3.FORWARD,Vector3(2,0,-2),0.5) != 100.0:
		push_error("Pedestrian clearance policy failed")
		quit(1)
		return
	print("Pedestrian policy passed")
	quit(0)
