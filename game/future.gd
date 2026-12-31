extends RefCounted

const SITES = [
	[Vector3(20,0,29),"Witness monument","Anonymous listening room"],
	[Vector3(-16,0,-6),"Apprentice workshop","AION service plant"],
	[Vector3(23,0,-35),"Public inquiry","Sealed records"],
	[Vector3(-49,0,17),"Ward backup grid","Vault substation"],
	[Vector3(20,0,36),"Neighborhood relays","Central transmitter"],
	[Vector3(49,0,-7),"Open reading garden","Private archive"],
	[Vector3(0,0,-58),"Living memory spire","Sealed vault pillar"]
]

static func report(game: Node) -> String:
	var lines := PackedStringArray()
	for option in 2:
		var story = game.State.new()
		var city = game.City.new()
		if not story.restore(game.state.snapshot()) or not city.restore(game.city.snapshot()):
			return "Projection unavailable."
		var title: String
		var outcome: String
		if story.stage == 3:
			title = ["Community garage","Corporate redevelopment"][option]
			story.choose("community" if option == 0 else "corporate")
			outcome = ["Three neighborhood workshops","A single corporate tower"][option]
		else:
			var branch = game.Campaign.new()
			branch.restore(game.campaign.choices)
			branch.restore_step(game.campaign.step)
			title = branch.current().choices[option]
			outcome = SITES[branch.index][option+1]
			if not branch.select(option,story,city):
				lines.append("%d   %s  ·  Insufficient funds" % [option+1,title])
				continue
		var forecast: Dictionary = city.forecast(story.decision,10)
		lines.append("[color=#63dcc6]%d   %s[/color]   /   %s\nAfter decision   $%d cash   ·   %d trust\nAfter 10 shifts   %d jobs   ·   $%d district funds" % [option+1,title,outcome,story.cash,story.trust,forecast.jobs,forecast.funds])
	return "\n\n".join(lines)+"\n\nClose to return. No choice has been recorded."

static func build(game: Node) -> void:
	for i in game.campaign.choices.size():
		var pick: int = game.campaign.choices[i]
		var p: Vector3 = game.future_props.to_local(SITES[i][0])
		var tint := Color("58d9ce") if pick == 0 else Color("ff9961")
		var label := Label3D.new()
		label.text = SITES[i][pick+1]
		label.position = p+Vector3.UP*4.6
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.modulate = tint
		label.font_size = 44
		label.visibility_range_end = 32
		game.future_props.add_child(label)
		match i:
			0,2:
				for j in range(5 if pick == 0 else 2):
					var h := (1.5+0.45*j) if pick == 0 else 3.6
					game.echo_block(p+Vector3(j*0.75-1.5,h/2,0),Vector3(0.55,h,0.55),tint)
			1,5:
				for side in [-1,1]:
					game.echo_block(p+Vector3(side*2,1.6,0),Vector3(0.3,3.2,2.5),tint)
				game.echo_block(p+Vector3(0,3.3,0),Vector3(4.8,0.22,3),tint)
				if pick == 1:
					game.echo_block(p+Vector3(0,1.5,1),Vector3(3.8,3,0.15),tint)
			3,4,6:
				for side in ([-1,0,1] if pick == 0 else [0]):
					var h := 2.4 if pick == 0 else 4.0
					game.echo_block(p+Vector3(side*1.5,h/2,0),Vector3(0.22,h,0.22),tint)
					game.echo_block(p+Vector3(side*1.5,h,0),Vector3(1.2,0.18,0.8),tint)
