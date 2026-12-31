extends RefCounted

const RealAssets = preload("res://game/real_assets.gd")

static func furnish(game, venue: Dictionary) -> void:
	var room := Node3D.new()
	game.add_child(room)
	room.position = venue.pos
	room.name = venue.name + " Interior"
	room.add_to_group("furnished")
	var used_real := false
	match venue.name:
		"Meridian Clinic":
			var table := RealAssets.spawn("clinic_table", 0.95, Vector3.ZERO, 0.0, false)
			var mon := RealAssets.spawn("clinic_monitor", 1.35, Vector3.ZERO, 0.0, false)
			if table != null:
				table.position = Vector3(-2.1, 0.08, -0.4)
				room.add_child(table)
				used_real = true
			if mon != null:
				mon.position = Vector3(2.1, 0.08, -1.2)
				room.add_child(mon)
				used_real = true
		"Public Archive":
			var lobby := RealAssets.spawn("archive_lobby", -1.0, Vector3(6.8, 2.7, 5.2), 0.0, false)
			if lobby != null:
				lobby.position = Vector3(0.0, 0.08, -0.8)
				room.add_child(lobby)
				used_real = true
		_:
			var cafe := RealAssets.spawn("cafe_interior", -1.0, Vector3(6.9, 2.7, 5.4), 0.0, false)
			if cafe != null:
				cafe.position = Vector3(0.0, 0.08, -0.7)
				room.add_child(cafe)
				used_real = true
	# Solid perimeter counters/fixtures kept for collision consistency across tests & gameplay.
	var wood := Color("754d36")
	var trim := Color("31404a")
	var white := Color("efeee2")
	for side in [-1, 1]:
		var light_bar: MeshInstance3D = game.box(room, Vector3(side * 1.8, 2.98, 0), Vector3(.3, .08, 4), white)
		var lmat := StandardMaterial3D.new()
		lmat.albedo_color = Color("fff9ec")
		lmat.emission_enabled = true
		lmat.emission = Color("fff0d4")
		lmat.emission_energy_multiplier = 1.6
		light_bar.material_override = lmat
		var side_col: MeshInstance3D = game.box(room, Vector3(side * 3.54, .61, 0), Vector3(.48, 1.22, 5), trim, true)
		if used_real:
			side_col.visible = false
			continue
		game.box(room, Vector3(side * 3.54, 1.24, 0), Vector3(.55, .07, 5.1), wood)
		for i in range(3):
			var z := float(i * 2 - 2)
			match venue.name:
				"Public Archive":
					game.box(room, Vector3(side * 3.54, 2, z), Vector3(.52, .06, 1.82), wood)
					for j in range(7):
						var h := .42 + .04 * (j % 4)
						game.box(room, Vector3(side * 3.54, 1.28 + h * .5, z - .72 + j * .24), Vector3(.38, h, .21), [trim, wood, Color("9c6443"), Color("687a71")][j % 4])
				"Meridian Clinic":
					game.box(room, Vector3(side * 3.57, 1.83, z), Vector3(.36, .88, 1.67), white)
					game.box(room, Vector3(side * 3.37, 1.83, z), Vector3(.05, .06, .53), trim)
				_:
					game.box(room, Vector3(side * 3.52, 1.41, z), Vector3(.21, .25, .21), white)
					game.box(room, Vector3(side * 2.91, .38, z), Vector3(.15, .76, .15), trim, true)
					game.box(room, Vector3(side * 2.91, .79, z), Vector3(.58, .08, .58), wood)
	if not used_real:
		game.box(room, Vector3(0, 1.14, -2.5), Vector3(4.15, .08, .94), wood)
		game.box(room, Vector3(1.45, 1.4, -2.5), Vector3(.68, .45, .08), trim)
		game.box(room, Vector3(1.45, 1.4, -2.45), Vector3(.6, .37, .02), Color("63aeaa"))
	if venue.name == "Meridian Clinic":
		for size in [Vector3(.29, 1.1, .08), Vector3(1.1, .29, .08)]:
			game.box(room, Vector3(0, 2.14, -3.73), size, Color("c73737"))
