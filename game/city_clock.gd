extends RefCounted

const SHIFT := 30.0
const DAY := 240.0

static func display(seconds: float) -> String:
	var minutes := floori(fposmod(seconds+DAY/2,DAY)*1440.0/DAY)
	return "%02d:%02d" % [floori(minutes/60.0),minutes%60]

static func valid(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(value) and value >= 0 and value <= 1.0e12

static func snapshot(people: Array) -> Array:
	var records := []
	for npc in people:
		records.append([npc.position.x,npc.position.y,npc.position.z,npc.rotation.y])
	return records

static func restore_people(people: Array, residents: Array, seconds: float, records: Variant) -> void:
	for i in people.size():
		var npc: Node3D = people[i]
		npc.position = preload("res://game/citizen_route.gd").position_at(i,residents[i].employed,seconds)
		npc.rotation.y = 0
		if not records is Array or records.size() != people.size():
			continue
		var row = records[i]
		if not row is Array or row.size() != 4:
			continue
		var ok := true
		for n in row:
			if not (n is int or n is float) or not is_finite(n):
				ok = false
				break
		if ok and absf(row[0]) <= 6.1 and absf(row[0]) >= 4.9 and absf(row[2]) <= 33.1 and absf(row[1]) <= 0.2 and absf(row[3]) <= TAU:
			npc.position = Vector3(row[0],row[1],row[2])
			npc.rotation.y = row[3]
