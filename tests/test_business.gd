extends SceneTree
const Business = preload("res://game/business.gd")
const State = preload("res://game/world_state.gd")
const City = preload("res://game/city_sim.gd")
func _initialize() -> void:
	var b = Business.new()
	var s = State.new()
	var c = City.new()
	s.cash = 150
	if not b.buy(s) or b.buy(s) or not b.supply(s) or not b.deliver(s,c) or s.cash != 75 or b.deliver(s,c):
		quit(1)
		return
	var restored = Business.new()
	if not restored.restore(b.snapshot()) or restored.deliveries != 1 or restored.restore({"owned":false,"stock":1,"deliveries":0}):
		quit(1)
		return
	print("Business test passed")
	quit(0)
