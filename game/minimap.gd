extends Control
var jobs: Array[Vector3] = []
var job_active := false
var job_target := Vector3.ZERO
var location := Vector3.ZERO
var heading := 0.0
var objective := Vector3.ZERO
var has_objective := false
var venues: Array[Vector3] = []
var vehicles: Array[Vector3] = []
var personal_car := Vector3.ZERO
var driving := false
var collect_car := false
var property_target := Vector3.INF
var prefer_job := false

func tracking_job() -> bool:
	return job_active and (prefer_job or not has_objective)

func destination() -> Vector3:
	if property_target.is_finite():
		return property_target
	if tracking_job():
		return job_target
	return personal_car if collect_car and not driving else objective

func map_point(p: Vector3) -> Vector2:
	return (Vector2(100,100)+Vector2(p.x,p.z)*0.95).clamp(Vector2(7,7),Vector2(193,193))
var routes = preload("res://game/city_routes.gd").new()
var cached_key := []
var cached_route := PackedVector2Array()

func road_route(start: Vector3, finish: Vector3) -> PackedVector2Array:
	var key := [routes.cell(start),routes.cell(finish),driving]
	if key != cached_key:
		cached_route = routes.path(start,finish,driving)
		cached_key = key
	return cached_route

func _draw() -> void:
	draw_rect(Rect2(0,0,200,200),Color(0.06,0.09,0.12,0.9))
	for axis in [-40,0,40]:
		var p = 100+axis*0.95
		draw_line(Vector2(p,5),Vector2(p,195),Color("65727c"),8)
		draw_line(Vector2(5,p),Vector2(195,p),Color("65727c"),8)
	if job_active:
		draw_circle(map_point(job_target),5,Color("ff8735"))
	else:
		for job in jobs:
			draw_circle(map_point(job),4,Color("a778e8"))
	for venue in venues:
		draw_circle(map_point(venue),4,Color("53b7ef"))
	for v in vehicles:
		draw_circle(map_point(v),3,Color("a5c7db"))
	if has_objective:
		draw_circle(map_point(objective),5,Color("f4b942"))
	var center = map_point(location)
	if not driving:
		draw_rect(Rect2(map_point(personal_car)-Vector2(4,3),Vector2(8,6)),Color("55e0b0"))
	if property_target.is_finite():
		draw_arc(map_point(property_target),7,0,TAU,24,Color("78efad"),2)
	if job_active or has_objective or property_target.is_finite():
		var route := road_route(location,destination())
		var gap := 0.0
		for i in range(1,route.size()):
			gap += route[i-1].distance_to(route[i])
			if gap >= 5.0 and i < route.size()-2:
				draw_circle(map_point(Vector3(route[i].x,0,route[i].y)),1.5,Color("78efad") if property_target.is_finite() else Color("ff8735") if tracking_job() else Color("ffcc66"))
				gap = 0.0
	var forward = Vector2(-sin(heading),-cos(heading))
	draw_circle(center,5,Color.WHITE)
	draw_line(center,center+forward*12,Color.WHITE,3)
	draw_rect(Rect2(0,0,200,200),Color("8295a5"),false,2)
