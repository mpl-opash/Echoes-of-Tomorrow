extends SceneTree
const City = preload("res://game/city_sim.gd")
func _initialize() -> void:
	var city = City.new()
	city.witness("redevelopment:community",20)
	city.tick("community")
	var saved = JSON.parse_string(JSON.stringify(city.snapshot()))
	var restored = City.new()
	assert(restored.restore(saved))
	assert(restored.snapshot() == city.snapshot())
	restored.tick("community")
	city.tick("community")
	assert(restored.snapshot() == city.snapshot())
	var before = restored.snapshot()
	saved.jobs = 100
	assert(not restored.restore(saved))
	assert(restored.snapshot() == before)
	print("Persistence tests passed")
	quit()
