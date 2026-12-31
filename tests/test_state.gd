extends SceneTree
const State = preload("res://game/world_state.gd")
func _initialize() -> void:
	var s = State.new()
	s.choose("community")
	assert(s.stage == 0)
	for i in range(3):
		s.advance(str(i))
	s.choose("community")
	assert(s.stage == 4 and s.trust == 20 and s.cash == 50)
	s.choose("corporate")
	assert(s.decision == "community")
	var copy = State.new()
	assert(copy.restore(JSON.parse_string(JSON.stringify(s.snapshot()))))
	assert(copy.stage == 4 and copy.events.size() == 4)
	assert(not copy.restore({"version":2}))
	print("World state tests passed")
	quit()
