extends SceneTree
const Jobs = preload("res://game/district_jobs.gd")
const State = preload("res://game/world_state.gd")
func _initialize() -> void:
	var jobs = Jobs.new()
	var state = State.new()
	jobs.interact(Jobs.JOBS[0].start,state)
	jobs.interact(Vector3.ZERO,state)
	if jobs.active != 0 or state.cash != 0:
		quit(1)
		return
	var restored = Jobs.new()
	if not restored.restore(jobs.snapshot()):
		quit(1)
		return
	restored.interact(Jobs.JOBS[0].end,state)
	if state.cash != 0:
		quit(1)
		return
	restored.interact(restored.target(),state)
	var resumed = Jobs.new()
	if not resumed.restore(restored.snapshot()) or resumed.checkpoint != 1:
		quit(1)
		return
	resumed.interact(Jobs.JOBS[0].end,state)
	resumed.interact(Jobs.JOBS[0].end,state)
	restored = resumed
	if state.cash != 45 or restored.completed != 1 or restored.restore({"active":9,"completed":0}):
		quit(1)
		return
	quit(0)
