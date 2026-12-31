extends SceneTree
const Route = preload("res://game/citizen_route.gd")
func _initialize() -> void:
	for id in range(25):
		for employed in [true,false]:
			for t in range(240):
				var p := Route.position_at(id,employed,float(t))
				if absf(p.x)<5.0 or absf(p.x)>6.0 or absf(p.z)>33.01:
					push_error("Citizen route outside corridor")
					quit(1)
					return
	if Route.route(0,true).size() != 4 or Route.position_at(0,true,0.0).distance_to(Route.position_at(0,true,133.8/1.2)) > 0.01:
		push_error("Citizen loop continuity failed")
		quit(1)
		return
	if Route.activity(true,0.0) != "Commuting / working" or Route.activity(true,120.0) != "Returning home":
		push_error("Citizen activity clock mismatch")
		quit(1)
		return
	print("Citizen routes passed")
	quit(0)
