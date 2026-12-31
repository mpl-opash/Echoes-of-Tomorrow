extends RefCounted
const RELAY = 4
const JOBS = [
 {"name":"Industrial inspection","start":Vector3(60,0,-40),"end":Vector3(60,0,40),"reward":45},
 {"name":"Residential courier","start":Vector3(-60,0,40),"end":Vector3(-60,0,-40),"reward":40},
 {"name":"Park survey","start":Vector3(0,0,-65),"end":Vector3(40,0,-85),"reward":35},
 {"name":"Market delivery","start":Vector3(0,0,65),"end":Vector3(40,0,85),"reward":50},
 {"name":"The missing manifest","start":Vector3(-40,0,0),"end":Vector3(40,0,0),"reward":85}
]
var active := -1
var completed := 0
var checkpoint := 0
func target() -> Vector3:
	if active < 0: return Vector3.ZERO
	var job: Dictionary = JOBS[active]
	return job.start.lerp(job.end, 0.5) if checkpoint == 0 else job.end
func interact(pos: Vector3, state, bonus := 0, echo := false) -> String:
	if active >= 0:
		var job: Dictionary = JOBS[active]
		if pos.distance_to(target()) > 5.0:
			return "Reach the orange delivery marker."
		if active == RELAY and echo != (checkpoint == 0):
			return relay_hint()
		if checkpoint == 0:
			checkpoint = 1
			if active == RELAY:
				return "Maya found the missing names. " + relay_hint()
			return "Checkpoint verified. Proceed to final destination."
		state.cash += job.reward + bonus
		state.trust += 1
		completed += 1
		active = -1
		checkpoint = 0
		return "Job completed: $%d earned." % (job.reward + bonus)
	for i in range(JOBS.size()):
		if pos.distance_to(JOBS[i].start) <= 5.0:
			if i == RELAY and state.stage != 5:
				return "Restore the Future Echo link in the main story first."
			active = i
			if i == RELAY:
				return "The missing manifest. " + relay_hint()
			return "Accepted: " + JOBS[i].name
	return "Find a purple district job marker."
func snapshot() -> Dictionary:
	return {"active":active,"completed":completed,"checkpoint":checkpoint}
func restore(data: Variant) -> bool:
	if not data is Dictionary:
		return false
	var a = data.get("active")
	var c = data.get("completed")
	var step = data.get("checkpoint", 0)
	for v in [a,c,step]:
		if not (v is int or v is float) or not is_finite(float(v)) or float(v) != floor(float(v)):
			return false
	if a < -1 or a >= JOBS.size() or c < 0 or c > 1000000 or int(step) not in [0,1] or (a == -1 and step != 0):
		return false
	active = int(a)
	completed = int(c)
	checkpoint = int(step)
	return true

func relay_hint() -> String:
	return "Y change year · K scan at city centre in 2065" if checkpoint == 0 else "Y change year · K deliver in the east in 2045"
