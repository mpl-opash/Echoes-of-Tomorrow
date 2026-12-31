extends RefCounted
# Save IDs are array indices. Append sites without reordering existing entries.
const SITES = [
	{"name":"Market stall","pos":Vector3(0,0,65),"price":120,"income":12,"perk":"Workshop deliveries pay $55"},
	{"name":"Residential apartment","pos":Vector3(-60,0,40),"price":180,"income":18,"perk":"Rental income"},
	{"name":"Industrial warehouse","pos":Vector3(60,0,-40),"price":250,"income":25,"perk":"Workshop supplies cost $12"},
	{"name":"Meridian Cafe","pos":Vector3(-49,0,-12),"price":160,"income":14,"perk":"V here restores stamina"},
	{"name":"Clinic partnership","pos":Vector3(-49,0,12),"price":300,"income":20,"perk":"Free clinic treatment"}
]
var owned: Array = []
var upgraded: Array = []

func describe(i: int) -> String:
	var site: Dictionary = SITES[i]
	var action := "P buy $%d" % site.price
	if owned.has(i):
		action = "Improved" if upgraded.has(i) else "U upgrade $%d" % (site.income*6)
	return "%s · %s · $%d/shift · %s" % [site.name,action,site.income*(2 if upgraded.has(i) else 1),site.perk]

func interact(pos: Vector3, state, upgrade := false) -> String:
	for i in SITES.size():
		var site: Dictionary = SITES[i]
		if pos.distance_to(site.pos) > 5:
			continue
		if upgraded.has(i) or upgrade != owned.has(i):
			return describe(i)
		var price: int = site.income*6 if upgrade else site.price
		if state.cash < price:
			return "Need $%d more · " % (price-state.cash) + describe(i)
		state.cash -= price
		if upgrade:
			upgraded.append(i)
		else:
			owned.append(i)
		return ("Improved " if upgrade else "Purchased ") + site.name + " · $" + str(daily()) + "/shift total"
	return "Press O to cycle property routes."

func daily() -> int:
	var total := 0
	for i in owned:
		total += SITES[i].income*(2 if upgraded.has(i) else 1)
	return total

func income(state) -> void:
	state.cash += daily()

func restore(data: Variant, improvements: Variant = []) -> bool:
	if not data is Array or not improvements is Array:
		return false
	var parsed := [[],[]]
	for group in 2:
		for value in (data if group == 0 else improvements):
			if not (value is int or value is float) or not is_finite(value) or value < 0 or value >= SITES.size() or int(value) != value:
				return false
			var id := int(value)
			if parsed[group].has(id) or (group == 1 and not parsed[0].has(id)):
				return false
			parsed[group].append(id)
	owned = parsed[0]
	upgraded = parsed[1]
	return true
