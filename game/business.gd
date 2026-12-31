extends RefCounted
const PRICE = 100
var owned := false
var stock := 0
var deliveries := 0
func buy(state) -> bool:
	if owned or state.cash < PRICE:
		return false
	state.cash -= PRICE
	owned = true
	return true
func supply(state, warehouse := false) -> bool:
	if not owned or stock >= 3 or state.cash < (12 if warehouse else 20):
		return false
	state.cash -= 12 if warehouse else 20
	stock += 1
	return true
func deliver(state, city, market := false) -> bool:
	if not owned or stock == 0:
		return false
	stock -= 1
	deliveries += 1
	state.cash += 55 if market else 45
	state.trust += 2
	city.witness("Workshop delivery",2)
	return true
func snapshot() -> Dictionary:
	return {"owned":owned,"stock":stock,"deliveries":deliveries}
func restore(data: Variant) -> bool:
	if not data is Dictionary or not data.get("owned") is bool:
		return false
	for field in ["stock","deliveries"]:
		var value = data.get(field)
		if not (value is int or value is float) or value < 0 or value > 1000000 or int(value) != value:
			return false
	if data.stock > 3 or (not data.owned and (data.stock != 0 or data.deliveries != 0)):
		return false
	owned = data.owned
	stock = int(data.stock)
	deliveries = int(data.deliveries)
	return true
