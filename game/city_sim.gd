extends RefCounted
# Deterministic, offline district simulation. Forecasts never mutate live state.
var day: int = 0
var residents: Array = []
var funds: int = 1000
var jobs: int = 8
var rumors: Array = []
func _init() -> void:
	for i in range(25):
		residents.append({"id":i,"trust":0,"employed":i<8,"memory":[]})
func witness(event: String, trust_delta: int) -> void:
	for i in range(5):
		var person: Dictionary = residents[i]
		person.memory.append(event)
		person.trust = clampi(person.trust + trust_delta,-100,100)
	rumors.append({"event":event,"heard":5})
func tick(policy: String) -> void:
	day += 1
	var vacancies := 2 if policy == "community" else 1
	for person in residents:
		if vacancies == 0:
			break
		if not person.employed:
			person.employed = true
			jobs += 1
			vacancies -= 1
	funds += jobs * 10
	for rumor in rumors:
		var old: int = rumor.heard
		rumor.heard = mini(25,old+3)
		for i in range(old,rumor.heard):
			residents[i].memory.append("heard:"+rumor.event)
func forecast(policy: String, days: int) -> Dictionary:
	var result = get_script().new()
	result.day = day
	result.jobs = jobs
	result.funds = funds
	result.residents = residents.duplicate(true)
	result.rumors = rumors.duplicate(true)
	for i in range(clampi(days,0,365)):
		result.tick(policy)
	return {"day":result.day,"jobs":result.jobs,"funds":result.funds}
func snapshot() -> Dictionary:
	return {"day":day,"jobs":jobs,"funds":funds,"residents":residents.duplicate(true),"rumors":rumors.duplicate(true)}

func restore(data: Dictionary) -> bool:
	for key in ["day", "jobs", "funds"]:
		var n = data.get(key)
		if not (n is int or n is float) or n < 0 or int(n) != n:
			return false
	if data.jobs > 25 or not data.get("residents") is Array or data.residents.size() != 25 or not data.get("rumors") is Array:
		return false
	var workers := 0
	for i in range(25):
		var person = data.residents[i]
		if not person is Dictionary or person.get("id") != i or not person.get("memory") is Array or not person.get("employed") is bool:
			return false
		if person.employed:
			workers += 1
		var trust = person.get("trust")
		if not (trust is int or trust is float) or trust < -100 or trust > 100 or int(trust) != trust:
			return false
		for item in person.memory:
			if not item is String:
				return false
	if workers != data.jobs:
		return false
	for rumor in data.rumors:
		if not rumor is Dictionary or not rumor.get("event") is String:
			return false
		var heard = rumor.get("heard")
		if not (heard is int or heard is float) or heard < 0 or heard > 25 or int(heard) != heard:
			return false
	day = int(data.day)
	jobs = int(data.jobs)
	funds = int(data.funds)
	residents = data.residents.duplicate(true)
	rumors = data.rumors.duplicate(true)
	for person in residents:
		person.id = int(person.id)
		person.trust = int(person.trust)
	for rumor in rumors:
		rumor.heard = int(rumor.heard)
	return true

func sponsor(id: int, state) -> bool:
	if id < 0 or id >= residents.size() or residents[id].employed or state.cash < 30:
		return false
	var person: Dictionary = residents[id]
	state.cash -= 30
	state.trust += 1
	state.events.append("training:%d" % id)
	person.employed = true
	person.trust = mini(100,person.trust+15)
	person.memory.append("training:placed")
	jobs += 1
	return true
