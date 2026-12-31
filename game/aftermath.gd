extends RefCounted

const PROJECTS = {
	"The Architect": ["grid","Night Shift",Vector3(-49,0,12),Vector3(22,0,-34),
		"The clinic lost power at midnight. The depot still has a spare inverter.",
		"Arjun connects the backup grid. The clinic now treats you free of charge.",Color("62e0a4")],
	"The Liberator": ["press","Paper Trail",Vector3(49,0,-12),Vector3(-49,0,-12),
		"Someone deleted the archive index. Maya kept a paper copy at the cafe.",
		"The cafe prints the missing names. Couriers earn an extra $15 per district job.",Color("62cfee")],
	"The Emperor": ["vault","The Missing Account",Vector3(20,0,25),Vector3(60,0,-40),
		"Your successor froze the district payroll. The warehouse still has a local override.",
		"The payroll is live again. Your administration fee is $10 per district shift.",Color("ed9568")],
	"The Ordinary Life": ["tools","Borrowed Time",Vector3(-12,0,-5),Vector3(0,0,65),
		"The garage closed when the last mechanic retired. Find her tools at the market.",
		"The apprentices reopen the garage. They repaint your car free of charge.",Color("ffd474")],
	"The New Civilization": ["mesh","Open Signal",Vector3(0,0,-58),Vector3(49,0,-12),
		"A regional relay dropped offline in 2065. The north park terminal holds the schematic.",
		"Neighborhood engineers restore the relay mesh. Workshop deliveries earn an extra $10.",Color("5ee8ff")],
	"The Collapse": ["tower","Last Lantern",Vector3(22,0,-34),Vector3(0,0,65),
		"The depot signal tower lost sync. The market retains a manual timing crystal.",
		"Crews relight the corridor. District shifts generate an extra $10 in trade.",Color("ff7e5f")],
	"The Forgotten": ["journal","Quiet Ink",Vector3(-49,0,-12),Vector3(49,0,-12),
		"One unsigned notebook survived at the cafe. The archive still has the vault key.",
		"The notebook is returned quietly. The clinic now treats you free of charge.",Color("b9c2d6")]
}

static func stage(campaign, state) -> int:
	if not campaign.complete():
		return -1
	var key := "legacy:" + str(PROJECTS[campaign.ending()][0])
	if state.events.has(key + ":fixed"):
		return 2
	return 1 if state.events.has(key + ":seen") else 0

static func active(campaign, state, id: String) -> bool:
	return stage(campaign,state) == 2 and PROJECTS[campaign.ending()][0] == id

static func target(campaign,state) -> Vector3:
	var step := stage(campaign,state)
	return PROJECTS[campaign.ending()][2+step] if step in [0,1] else Vector3.ZERO

static func prompt(campaign,state) -> String:
	var data: Array = PROJECTS[campaign.ending()]
	var action := "2065 · Inspect the damage" if stage(campaign,state) == 0 else "2045 · Change the outcome"
	return "%s · %s · E on foot" % [data[1],action]

static func attempt(campaign,state,city,pos: Vector3,echo: bool,driving: bool) -> String:
	var step := stage(campaign,state)
	if step not in [0,1] or driving or echo != (step == 0) or pos.distance_to(target(campaign,state)) >= 4.0:
		return ""
	var data: Array = PROJECTS[campaign.ending()]
	state.events.append("legacy:"+data[0]+(":seen" if step == 0 else ":fixed"))
	if step == 1:
		state.trust += 5
		city.witness(data[1],5)
	return data[4+step]
