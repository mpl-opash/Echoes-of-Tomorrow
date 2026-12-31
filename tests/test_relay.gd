extends SceneTree
const Jobs = preload("res://game/district_jobs.gd")
const State = preload("res://game/world_state.gd")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = preload("res://game/main.tscn").instantiate()
	root.add_child(game)
	assert(game.car.has_node("VehicleBodyVisual/Cabin"))
	var glass = game.car.find_children("Glass*","MeshInstance3D",true,false)
	assert(glass.size() > 0 and glass[0].material_override.albedo_color.a < 1)
	var jobs = Jobs.new()
	var state = State.new()
	var route = Jobs.JOBS[Jobs.RELAY]
	jobs.interact(route.start,state)
	assert(jobs.active == -1)
	state.stage = 5
	jobs.interact(route.start,state)
	jobs.interact(jobs.target(),state)
	assert(jobs.checkpoint == 0)
	jobs.interact(jobs.target(),state,0,true)
	var resumed = Jobs.new()
	assert(resumed.restore(jobs.snapshot()) and resumed.checkpoint == 1)
	resumed.interact(route.end,state,0,true)
	assert(state.cash == 0)
	resumed.interact(route.end,state)
	resumed.interact(route.end,state)
	assert(state.cash == 85 and state.trust == 1 and resumed.active == -1)
	game.queue_free()
	await create_timer(0.25).timeout
	print("Cabin and relay passed")
	quit()
