extends SceneTree
const Campaign = preload("res://game/campaign.gd")
const State = preload("res://game/world_state.gd")
const City = preload("res://game/city_sim.gd")

func _initialize() -> void:
	var campaign = Campaign.new()
	var state = State.new()
	var city = City.new()
	state.cash = 500
	for i in range(7):
		assert(not campaign.select(0, state, city))
		for task in Campaign.OPS[i]:
			var before = campaign.step
			campaign.investigate(task[1], not task[2], task[3], 0, state)
			campaign.investigate(task[1], task[2], not task[3], 0, state)
			campaign.investigate(task[1] + Vector3.RIGHT * 8, task[2], task[3], 0, state)
			if task[3]:
				campaign.investigate(task[1], task[2], true, 5, state)
			assert(campaign.step == before)
			campaign.investigate(task[1], task[2], task[3], 0, state)
			assert(campaign.step == before + 1)
			assert(state.events.back() == "operation:" + task[0])
		if not campaign.select(0, state, city):
			quit(1)
			return
	var restored = Campaign.new()
	if not campaign.complete() or campaign.ending() != "The New Civilization" or not restored.restore(campaign.choices) or restored.ending() != campaign.ending() or campaign.select(0, state, city):
		quit(1)
		return
	# Verify all 7 endings map cleanly
	var cases := {
		"0000000": "The New Civilization",
		"0000010": "The Architect",
		"1111010": "The Liberator",
		"0000001": "The Forgotten",
		"1111111": "The Emperor",
		"1111101": "The Collapse",
		"1111100": "The Ordinary Life"
	}
	for path in cases:
		var c = Campaign.new()
		var arr := []
		for ch in path:
			arr.append(int(ch))
		assert(c.restore(arr))
		assert(c.ending() == cases[path])
		assert(not c.epilogue().is_empty())
	# Verify legacy 6-choice save stays loadable and ready for Chapter 7
	var legacy = Campaign.new()
	assert(legacy.restore([0, 0, 0, 0, 0, 0]))
	assert(not legacy.complete() and legacy.index == 6 and legacy.ending() == "The Architect")
	print("Campaign 7-chapter and 7-ending test passed")
	quit(0)
