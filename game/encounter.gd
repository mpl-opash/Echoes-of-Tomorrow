extends RefCounted

static func capture(game: Node) -> Dictionary:
	var patrols := []
	for i in game.guards.size():
		var guard: CharacterBody3D = game.guards[i]
		var pos := guard.position
		var seen: Vector3 = game.guard_last_seen[i]
		patrols.append([pos.x,pos.y,pos.z,guard.rotation.y,seen.x,seen.y,seen.z,
			game.guard_memory[i],game.guard_cooldowns[i],game.guard_stun[i]])
	return {"patrols":patrols,"stamina":game.stamina,"exhausted":game.sprint_exhausted,"delay":game.attack_delay}

static func bounded(value: Variant, low: float, high: float) -> bool:
	return (value is int or value is float) and is_finite(value) and value >= low and value <= high

static func valid(data: Variant, count: int) -> bool:
	if not data is Dictionary or not data.get("patrols") is Array or data.patrols.size() != count:
		return false
	if not bounded(data.get("stamina"),0,100) or not data.get("exhausted") is bool or not bounded(data.get("delay"),0,1):
		return false
	for row in data.patrols:
		if not row is Array or row.size() != 10:
			return false
		for i in [0,2,4,6]:
			if not bounded(row[i],-100,100):
				return false
		if not bounded(row[1],-1,4) or not bounded(row[5],-6,4) or not bounded(row[3],-TAU,TAU):
			return false
		if not bounded(row[7],0,5) or not bounded(row[8],0,1.8) or not bounded(row[9],0,3.0):
			return false
	return true

static func apply(game: Node, data: Dictionary) -> void:
	game.stamina = float(data.stamina)
	game.sprint_exhausted = data.exhausted
	game.attack_delay = float(data.delay)
	for i in game.guards.size():
		if game.guard_hp[i] <= 0:
			continue
		var row: Array = data.patrols[i]
		game.guards[i].position = Vector3(row[0],row[1],row[2])
		game.guards[i].rotation.y = row[3]
		game.guard_last_seen[i] = Vector3(row[4],row[5],row[6])
		game.guard_memory[i] = float(row[7])
		game.guard_cooldowns[i] = float(row[8])
		game.guard_stun[i] = float(row[9])
