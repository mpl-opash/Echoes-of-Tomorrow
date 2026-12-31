extends SceneTree
const Policy = preload("res://game/intersection_policy.gd")
func _initialize() -> void:
	for i in range(240):
		var t := float(i) / 10.0
		if Policy.green(true,t) and Policy.green(false,t):
			quit(1)
			return
	if Policy.limit_speed(6.0,3.0,false) != 0.0 or not Policy.green(false,15.0):
		quit(1)
		return
	quit(0)
