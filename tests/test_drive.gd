extends SceneTree
const Drive = preload("res://game/drive_model.gd")
func _initialize() -> void:
	if Drive.next_speed(0,1,false,false,1) != 5 or Drive.next_speed(22,1,false,false,1) != 22 or Drive.next_speed(10,0,true,false,1) != 0 or Drive.next_speed(20,0,true,true,1) != 8 or Drive.turn_rate(0,1,false) != 0 or Drive.turn_rate(-5,1,false) >= 0 or Drive.turn_rate(5,1,true) >= Drive.turn_rate(5,1,false):
		push_error("Drive model regression")
		quit(1)
		return
	if Drive.wheel_angle(0, 1) <= Drive.wheel_angle(20, 1) or Drive.wheel_angle(0, -1) >= 0 or Drive.wheel_angle(0, 0) != 0:
		push_error("Wheel steering regression")
		quit(1)
		return
	if Drive.body_lean(0, 0, 0) != Vector2.ZERO or Drive.body_lean(5, 10, 1).x <= 0 or Drive.body_lean(-5, 10, 1).x >= 0 or absf(Drive.body_lean(100, 100, 1).y) > 0.121:
		push_error("Body lean regression")
		quit(1)
		return
	if Drive.collision_damage(20, 0) != 0 or Drive.collision_damage(20, 1) != 24 or Drive.collision_damage(20, -1) != 24 or Drive.collision_damage(100, 1) != 40:
		push_error("Collision damage regression")
		quit(1)
		return
	print("Drive model passed")
	quit(0)
