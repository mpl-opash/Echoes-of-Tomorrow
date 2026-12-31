extends Node3D

var manual := false
var cooldown := 0.0
var offset := Vector3.ZERO
var rotors: Array[Node3D] = []
var elapsed := 0.0

func assemble(game) -> void:
	game.box(self,Vector3.ZERO,Vector3(.46,.16,.3),Color("e6efeb"))
	game.box(self,Vector3(0,0,.16),Vector3(.18,.045,.02),Color("e24436"))
	game.box(self,Vector3(0,0,.16),Vector3(.045,.14,.02),Color("e24436"))
	for x in [-.26,.26]:
		game.box(self,Vector3(x,0,0),Vector3(.08,.065,.52),Color("353f4a"))
		for z in [-.23,.23]:
			rotors.append(game.box(self,Vector3(x,.06,z),Vector3(.37,.02,.045),Color("353f4a")))
	hide()

func toggle(game) -> void:
	manual = not manual
	offset = Vector3.ZERO
	game.say("P2 rescue drone · Arrows fly · End heal · Delete stun" if manual else "Automatic emergency service")

func tick(game, delta: float) -> void:
	cooldown = maxf(0,cooldown-delta)
	visible = not game.driving and (manual or (game.health <= 25 and cooldown <= 0))
	if not visible:
		offset = Vector3.ZERO
		return
	elapsed += delta
	var input := Vector3(game.key(KEY_RIGHT)-game.key(KEY_LEFT),0,game.key(KEY_DOWN)-game.key(KEY_UP))
	var remote: bool = game.uplink.linked
	var bits: int = game.uplink.command
	if remote:
		input = Vector3((bits&1)-((bits>>1)&1),0,((bits>>2)&1)-((bits>>3)&1))
	if manual:
		offset = (offset + input.limit_length(1).rotated(Vector3.UP,0.0 if remote else game.yaw)*delta*5).limit_length(4)
	var anchor: Vector3 = game.player.position + Vector3.UP*(2.1+.07*sin(elapsed*4))
	var goal := anchor + offset
	if offset.length() > 0.01:
		var hit: Dictionary = game.get_world_3d().direct_space_state.intersect_ray(game.make_ray(anchor,goal,game.player.get_rid()))
		if not hit.is_empty():
			offset = offset.normalized()*maxf(0,anchor.distance_to(hit.position)-.48)
	position = anchor + offset
	for rotor in rotors:
		rotor.rotation.y += 33*delta
	if not manual or (bool(bits&16) if remote else Input.is_physical_key_pressed(KEY_END)):
		treat(game)
	elif (bool(bits&32) if remote else Input.is_physical_key_pressed(KEY_DELETE)):
		pulse(game)

func treat(game) -> void:
	if cooldown > 0 or offset.length() > 1.6 or game.health <= 0 or game.health >= 100 or game.driving:
		return
	game.health = minf(100,game.health+30)
	cooldown = 60
	game.sound.play_effect("heal")
	game.say("Rescue drone · First aid delivered")

func pulse(game) -> void:
	if cooldown > 0 or not manual or game.driving or game.state.stage < 4:
		return
	for i in range(game.guards.size()):
		var guard: CharacterBody3D = game.guards[i]
		var target := guard.position + Vector3.UP
		if game.guard_hp[i] <= 0 or position.distance_to(target) > 2.5:
			continue
		var hit: Dictionary = game.get_world_3d().direct_space_state.intersect_ray(game.make_ray(position,target,game.player.get_rid()))
		if not hit.is_empty() and hit.collider != guard:
			continue
		game.clearance_time = 0
		game.guard_stun[i] = 3.0
		game.guard_windups[i] = 0
		game.guard_strikes[i] = 0
		cooldown = 12
		game.say("Drone pulse · Guard stunned for three seconds")
		return
