extends RefCounted
class_name WorldState
var stage: int = 0
var cash: int = 0
var trust: int = 0
var decision: String = ""
var events: Array = []
func advance(event: String) -> void:
	events.append(event)
	stage += 1
func choose(value: String) -> void:
	if stage != 3 or value not in ["community", "corporate"]:
		return
	decision = value
	trust += 20 if value == "community" else -10
	cash += 50 if value == "community" else 200
	advance("choice:" + value)
func snapshot() -> Dictionary:
	return {"version":1,"stage":stage,"cash":cash,"trust":trust,"decision":decision,"events":events.duplicate()}
func restore(data: Dictionary) -> bool:
	if data.get("version") != 1 or not data.get("events") is Array:
		return false
	var s = data.get("stage", -1)
	if not (s is int or s is float) or s < 0 or s > 5 or int(s) != s:
		return false
	var d = data.get("decision", "")
	if d not in ["", "community", "corporate"] or (int(s) >= 4 and d == "") or (int(s) < 4 and d != ""):
		return false
	if not (data.get("cash") is int or data.get("cash") is float) or not (data.get("trust") is int or data.get("trust") is float):
		return false
	stage = int(s)
	cash = int(data.cash)
	trust = int(data.trust)
	decision = d
	events = data.events.duplicate()
	return true
