extends RefCounted

const MAX_STARS := 3
const COOLDOWN_SECONDS := 28.0

var heat := 0.0
var cooldown := 0.0

func stars() -> int:
	if heat >= 65.0: return 3
	if heat >= 32.0: return 2
	if heat >= 10.0: return 1
	return 0

func escalate(amount: float) -> void:
	heat = clampf(heat + maxf(0.0, amount), 0.0, 100.0)
	cooldown = COOLDOWN_SECONDS

func clear() -> void:
	heat = 0.0
	cooldown = 0.0

func tick(delta: float, seen_by_guard: bool, clearance_active: bool) -> void:
	if clearance_active:
		clear()
		return
	if seen_by_guard:
		cooldown = COOLDOWN_SECONDS
		return
	if heat <= 0.0:
		return
	cooldown = maxf(0.0, cooldown - delta)
	if cooldown <= 0.0:
		heat = maxf(0.0, heat - delta * 6.0)

func chase_speed() -> float:
	match stars():
		3: return 3.35
		2: return 2.95
		1: return 2.6
		_: return 2.4

func sight_bonus() -> float:
	return float(stars()) * 2.5

func badge() -> String:
	var s := stars()
	if s <= 0:
		return ""
	return "★".repeat(s) + "☆".repeat(MAX_STARS - s)

func snapshot() -> Dictionary:
	return {"heat": heat, "cooldown": cooldown}

func restore(data: Variant) -> bool:
	if not data is Dictionary:
		return false
	var h = data.get("heat", 0.0)
	var c = data.get("cooldown", 0.0)
	if not (h is int or h is float) or not is_finite(float(h)):
		return false
	if not (c is int or c is float) or not is_finite(float(c)):
		return false
	heat = clampf(float(h), 0.0, 100.0)
	cooldown = clampf(float(c), 0.0, COOLDOWN_SECONDS)
	return true
