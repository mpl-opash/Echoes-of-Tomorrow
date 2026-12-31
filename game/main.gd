extends Node3D
const State = preload("res://game/world_state.gd")
var state = State.new()
const PAINTS = [Color("b74c38"), Color("a82930"), Color("22262b"), Color("d4e5e3"), Color("38765c")]
var paint_index: int = 0
const OUTFITS = [Color("536e85"), Color("344d3b"), Color("292b32"), Color("8a5540"), Color("b4b0a2")]
var outfit_index: int = 0
var property_index := -1
var property = preload("res://game/property.gd").new()
var material_cache: Dictionary = {}
var interface_elapsed := 0.0
var cinematic_time := 0.0
var cinematic_duration := 0.0
var cinematic_panel: PanelContainer
var cinematic_caption: Label
var steering_input: float = 0.0
var previous_drive_speed: float = 0.0
var body_pitch: float = 0.0
var body_roll: float = 0.0
var footstep_timer: float = 0.0
const DistrictJobs = preload("res://game/district_jobs.gd")
var jobs = DistrictJobs.new()
var job_markers: Array[Node3D] = []
var job_target: Node3D
var sound = preload("res://game/sound.gd").new()
const Business = preload("res://game/business.gd")
var business = Business.new()
const GARAGE = Vector3(-12,0,-5)
const DEPOT = Vector3(22,0,-34)
const CUSTOMER = Vector3(20,0,25)
const Future = preload("res://game/future.gd")
const Aftermath = preload("res://game/aftermath.gd")
const Campaign = preload("res://game/campaign.gd")
var campaign = Campaign.new()
var campaign_marker: Node3D
var briefing := false
const IntersectionPolicy = preload("res://game/intersection_policy.gd")
var intersection_clock := 0.0
var signal_lamps: Array[MeshInstance3D] = []
var signal_axis: Array[bool] = []
var signal_red: StandardMaterial3D
var signal_green: StandardMaterial3D
var last_signal_phase: int = -1
const RoadLoop = preload("res://game/road_loop.gd")
const TrafficPolicy = preload("res://game/traffic_policy.gd")
const PedestrianPolicy = preload("res://game/pedestrian_policy.gd")
const CitizenRoute = preload("res://game/citizen_route.gd")
const City = preload("res://game/city_sim.gd")
var city = City.new()
var sim_elapsed := 0.0
var sun: DirectionalLight3D
var atmosphere = preload("res://game/atmosphere.gd").new()
var world_environment: Environment
var weather := false
var selected_resident := -1
const VENUES = [
 {"name":"Meridian Clinic","pos":Vector3(-49,0,12),"color":Color("d4e5e3")},
 {"name":"Public Archive","pos":Vector3(49,0,-12),"color":Color("b6a58c")},
 {"name":"Community Cafe","pos":Vector3(-49,0,-12),"color":Color("c5a080")}
]
var player: CharacterBody3D
var car: CharacterBody3D
var journal := preload("res://game/journal.gd").new()
var journal_from_pause := false
var prefs = preload("res://game/preferences.gd").new()
var pad_active := false
var pad := preload("res://game/gamepad.gd").new()
var rig = preload("res://game/camera_rig.gd").new()
var camera: Camera3D
var hud: Label
var detailed_hud: bool = false
var graphics_quality: int = 0
var box_mesh_cache: Dictionary = {}
var fps_label: Label
var fps_timer: float = 0.0
var health_bar: ProgressBar
var minimap: Control
var paused := false
var recovery_requested := false
var title_panel: PanelContainer
var title_status := Label.new()
var starting := true
var pause_panel: PanelContainer
var uplink := preload("res://game/uplink.gd").new()
var rescue := preload("res://game/rescue.gd").new()
var health := 100.0
var guards: Array[CharacterBody3D] = []
var guard_hp: Array[int] = []
const Police = preload("res://game/police.gd")
var cast_actor: Node3D
var mouth: MeshInstance3D
var clearance_time := 0.0
var clearance_cooldown := 0.0
var guard_home: Array[Vector3] = []
var guard_last_seen: Array[Vector3] = []
var guard_memory: Array[float] = []
var guard_stun: Array[float] = []
var attack_delay := 0.0
var guard_cooldowns: Array[float] = []
var guard_strikes: Array[float] = []
var guard_windups: Array[float] = []
var medkits := 1
var defeated := 0
var parking_hint := ""
var impact_cooldown := 0.0
var stamina := 100.0
const Perception = preload("res://game/perception.gd")
var quiet := false
var sprint_exhausted := false
var message: Label
var markers: Array[Node3D] = []
var pedestrians: Array[Node3D] = []
var pedestrian_paces: Array[float] = []
var future_props: Node3D
var driving := false
var traffic: Array[CharacterBody3D] = []
var traffic_routes: Array = []
var traffic_index: Array[int] = []
var traffic_speed: Array[float] = []
var echo := false
var yaw := 0.0
var pitch := -0.25
const DriveModel = preload("res://game/drive_model.gd")
var speed := 0.0
const Encounter = preload("res://game/encounter.gd")
const CityClock = preload("res://game/city_clock.gd")
var clock := 0.0
var notice := "Find Arjun at the garage."
var notice_time := 8.0
var objectives := ["Meet Arjun at the garage", "Collect the missing identity record", "Deliver the record to Maya", "Return to Arjun · T compare · 1 or 2 decide", "Visit the district and press E to see its future", "The Awakening complete — follow chapter markers · Y future view"]
var locations := [Vector3(-12,0,-5),Vector3(22,0,-34),Vector3(20,0,25),Vector3(-12,0,-5),Vector3(-35,0,25)]
func _ready() -> void:
	add_child(sound)
	add_child(atmosphere)
	build_world()
	player = make_actor(Vector3(0,0,8), Color("536e85"), false)
	var pack := preload("res://assets/models/courier.glb").instantiate()
	pack.name = "CourierPack"
	player.add_child(pack)
	car = make_actor(Vector3(4,0,8), Color("b74c38"), true)
	add_child(rescue)
	rescue.assemble(self)
	build_venues()
	build_job_markers()
	build_traffic()
	build_guards()
	camera = Camera3D.new()
	add_child(camera)
	camera.current = true
	camera.position = Vector3(0,4,15)
	camera.look_at(Vector3(0,1,8))
	var layer = CanvasLayer.new()
	add_child(layer)
	hud = Label.new()
	hud.position = Vector2(20,18)
	hud.add_theme_font_size_override("font_size",17)
	hud.add_theme_color_override("font_shadow_color", Color.BLACK)
	hud.add_theme_constant_override("shadow_offset_x", 2)
	hud.add_theme_constant_override("shadow_offset_y", 2)
	layer.add_child(hud)
	fps_label = Label.new()
	fps_label.position = Vector2(20, 630)
	fps_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	layer.add_child(fps_label)
	apply_graphics_quality()
	health_bar = ProgressBar.new()
	layer.add_child(health_bar)
	health_bar.position = Vector2(20, 660)
	health_bar.size = Vector2(220, 24)
	health_bar.max_value = 100
	health_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	message = Label.new()
	message.position = Vector2(20,150)
	message.size = Vector2(860,120)
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message.add_theme_constant_override("outline_size",5)
	message.add_theme_color_override("font_outline_color",Color("101822"))
	message.mouse_filter = Control.MOUSE_FILTER_IGNORE
	message.add_theme_font_size_override("font_size",18)
	layer.add_child(message)
	minimap = preload("res://game/minimap.gd").new()
	layer.add_child(minimap)
	minimap.routes.build(self)
	minimap.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	minimap.offset_left = -220
	minimap.offset_right = -20
	minimap.offset_top = 20
	minimap.offset_bottom = 220
	minimap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cinematic_panel = PanelContainer.new()
	layer.add_child(cinematic_panel)
	cinematic_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	cinematic_panel.offset_left = -450
	cinematic_panel.offset_right = 450
	cinematic_panel.offset_top = -155
	cinematic_panel.offset_bottom = -55
	cinematic_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cinematic_caption = Label.new()
	cinematic_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cinematic_caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cinematic_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cinematic_caption.add_theme_font_size_override("font_size", 20)
	cinematic_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cinematic_panel.add_child(cinematic_caption)
	cinematic_panel.hide()
	dismiss_cast()
	pause_panel = PanelContainer.new()
	layer.add_child(pause_panel)
	pause_panel.position = Vector2(480,260)
	pause_panel.custom_minimum_size = Vector2(320,180)
	var menu = VBoxContainer.new()
	pause_panel.add_child(menu)
	for label in ["Resume", "Field journal", "Recover player and car", "Save progress", "Load progress", "Restore checkpoint", "Settings", "Quit game"]:
		var button = Button.new()
		button.text = label
		menu.add_child(button)
		match label:
			"Settings": button.pressed.connect(open_settings)
			"Restore checkpoint": button.pressed.connect(load_checkpoint)
			"Field journal": button.pressed.connect(open_journal)
			"Recover player and car": button.pressed.connect(request_recovery)
			"Resume": button.pressed.connect(toggle_pause)
			"Save progress": button.pressed.connect(save_game)
			"Load progress": button.pressed.connect(load_game)
			"Quit game": button.pressed.connect(get_tree().quit)
	pause_panel.hide()
	title_panel = PanelContainer.new()
	layer.add_child(title_panel)
	title_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	title_panel.offset_left = -220
	title_panel.offset_right = 220
	title_panel.offset_top = -130
	title_panel.offset_bottom = 130
	var title_menu = VBoxContainer.new()
	title_panel.add_child(title_menu)
	var heading = Label.new()
	heading.text = "ECHOES OF TOMORROW\nNOVA MERIDIAN • 2045   |   v0.74"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 28)
	title_menu.add_child(heading)
	title_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_status.text = "Story checkpoints and manual saves are separate."
	title_menu.add_child(title_status)
	for label in ["New game", "Continue saved game", "Restore checkpoint", "Settings", "Quit"]:
		var button = Button.new()
		button.text = label
		title_menu.add_child(button)
		match label:
			"Settings": button.pressed.connect(open_settings)
			"Restore checkpoint": button.pressed.connect(load_checkpoint)
			"New game": button.pressed.connect(start_game)
			"Continue saved game": button.pressed.connect(continue_game)
			"Quit": button.pressed.connect(get_tree().quit)
	var network := HBoxContainer.new()
	title_menu.add_child(network)
	var host := Button.new()
	host.text = "Host co-op"
	network.add_child(host)
	var address := LineEdit.new()
	address.placeholder_text = "Host IPv4"
	address.max_length = 15
	address.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	network.add_child(address)
	var join := Button.new()
	join.text = "Join as pilot"
	network.add_child(join)
	host.pressed.connect(func():
		if uplink.launch(self,"") == OK:
			title_status.text = "Hosting · Start or continue your game"
			network.hide()
		else: title_status.text = "Unable to host on UDP 27845")
	join.pressed.connect(func():
		var ip := address.text.strip_edges()
		if not ip.is_valid_ip_address() or ip.contains(":"):
			title_status.text = "Enter a valid IPv4 address."
		elif uplink.launch(self,ip) != OK:
			title_status.text = "Unable to join host.")
	title_menu.get_child(2).grab_focus()
	Input.joy_connection_changed.connect(controller_changed)
	for device in Input.get_connected_joypads():
		controller_changed(device,true)
	layer.add_child(journal)
	journal.dismissed.connect(close_journal)
	layer.add_child(prefs)
	prefs.changed.connect(apply_preferences)
	prefs.closed.connect(close_settings)
	apply_preferences()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	update_world()
	var args := OS.get_cmdline_user_args()
	uplink.name = "Uplink"
	layer.add_child(uplink)
	uplink.hide()
	if "--host" in args or "--pilot" in args:
		var index := args.find("--pilot")
		var cli_address := "" if index < 0 else args[index+1] if index+1 < args.size() else "127.0.0.1"
		if uplink.launch(self,cli_address) != OK:
			heading.text = "Network unavailable · Offline mode"
		else:
			network.hide()
	elif "--benchmark" in args:
		var bench = preload("res://game/benchmark.gd").new()
		add_child(bench)
		bench.run.call_deferred(self)
func controller_changed(device: int, connected: bool) -> void:
	if connected and pad.device < 0:
		pad.device = device
	elif not connected and pad.device == device:
		pad_active = false
		pad.device = -1
		if journal.visible:
			journal_from_pause = true
		pad.poll()
		if not starting and not paused:
			toggle_pause()

func focus_menu() -> void:
	var panel := title_panel if starting else pause_panel
	var first := panel.find_children("*","Button",true,false)
	if panel.visible and not first.is_empty():
		first[0].grab_focus()

func open_journal() -> void:
	journal_from_pause = paused
	paused = true
	pause_panel.hide()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	journal.open(self)

func close_journal() -> void:
	journal.hide()
	paused = journal_from_pause
	pause_panel.visible = paused
	if paused:
		focus_menu()
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func open_settings() -> void:
	title_panel.hide()
	pause_panel.hide()
	prefs.open()

func close_settings() -> void:
	title_panel.visible = starting
	pause_panel.visible = paused
	if paused or starting:
		focus_menu()

func apply_preferences() -> void:
	AudioServer.set_bus_volume_db(0,linear_to_db(maxf(0.0001,prefs.volume/100.0)))
	AudioServer.set_bus_mute(0,prefs.volume == 0)
	if graphics_quality != prefs.quality:
		graphics_quality = prefs.quality
		apply_graphics_quality()

func start_game() -> void:
	starting = false
	title_panel.hide()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
func continue_game() -> void:
	if read_slot(save_path):
		start_game()

func load_checkpoint() -> void:
	if read_slot(save_path + ".auto") and starting:
		start_game()
func material(color: Color) -> StandardMaterial3D:
	if material_cache.has(color):
		return material_cache[color]
	var m = StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.85
	if color == Color("343c43"):
		m.albedo_texture = preload("res://assets/asphalt.png")
		m.uv1_triplanar = true
		m.uv1_scale = Vector3(0.5,0.5,0.5)
	elif color == Color("b4a69b"):
		m.albedo_texture = preload("res://assets/masonry.png")
		m.uv1_triplanar = true
	elif color in [Color("a3a6a5"), Color("a4a49d"), Color("9a8b79")]:
		m.albedo_texture = preload("res://assets/concrete.png")
		m.uv1_triplanar = true
	elif color in [Color("67716b"), Color("52764e")]:
		m.albedo_texture = preload("res://assets/grass.png")
		m.uv1_triplanar = true
	elif color == Color("827f79"):
		m.albedo_texture = preload("res://assets/metal.png")
		m.uv1_triplanar = true
		m.metallic = 0.35
	elif color in [Color("45677c"),Color("486577")]:
		m.roughness = 0.19
		m.metallic = 0.42
	material_cache[color] = m
	return m
func box(parent: Node3D, pos: Vector3, size: Vector3, color: Color, solid := false) -> MeshInstance3D:
	var mesh = MeshInstance3D.new()
	if not box_mesh_cache.has(size):
		var shape = BoxMesh.new()
		shape.size = size
		box_mesh_cache[size] = shape
	mesh.mesh = box_mesh_cache[size]
	mesh.material_override = material(color)
	parent.add_child(mesh)
	mesh.position = pos
	if solid:
		var body = StaticBody3D.new()
		mesh.add_child(body)
		var col = CollisionShape3D.new()
		var b = BoxShape3D.new()
		b.size = size
		col.shape = b
		body.add_child(col)
	return mesh
func build_world() -> void:
	var env = WorldEnvironment.new()
	var e = Environment.new()
	e.background_mode = Environment.BG_SKY
	e.sky = Sky.new()
	e.sky.sky_material = ProceduralSkyMaterial.new()
	e.sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.tonemap_exposure = 1.25
	e.fog_enabled = true
	e.fog_density = 0.0025
	e.background_color = Color("9db9cf")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("dbe5f2")
	e.ambient_light_energy = 0.65
	env.environment = e
	world_environment = e
	add_child(env)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45,-35,0)
	sun.shadow_enabled = true
	add_child(sun)
	box(self,Vector3(0,-0.3,0),Vector3(200,0.6,200),Color("67716b"),true)
	for x in [-40,0,40]:
		box(self,Vector3(x,0.01,0),Vector3(9,0.02,200),Color("343c43"))
		for z in range(-96,97,8):
			box(self,Vector3(x,0.035,z),Vector3(0.15,0.02,3),Color("d8c68c"))
	for z in [-40,0,40]:
		box(self,Vector3(0,0.02,z),Vector3(200,0.02,9),Color("343c43"))
	for x in [-20,20]:
		for z in [-20,20]:
			for offset in [-8,8]:
				var h = 6.0 + abs(x+z+offset)*0.12
				var p = Vector3(x+offset,h/2,z-7)
				box(self,p,Vector3(9,h,8),Color("a3a6a5"),true)
				decorate_facade(p, 9.0, h, 8.0)
	preload("res://game/streets.gd").build(self)
	build_road_signals()
	# Outer districts: industrial east and residential west, with northern park.
	for side in [-1,1]:
		for z in [-65,-20,20,65]:
			var px = side*75
			var h = 5.0 if side == 1 else 12.0
			box(self,Vector3(px,h/2,z),Vector3(18,h,15),Color("827f79") if side == 1 else Color("b4a69b"),true)
			for level in range(1,int(h/2)+1):
				box(self,Vector3(px,level*2-0.5,z+7.52),Vector3(14,0.8,0.04),Color("486577"))
		box(self,Vector3(side*60,0.04,0),Vector3(2,0.08,190),Color("a4a49d"))
	for x in [-20,20]:
		for z in [-82,-70]:
			box(self,Vector3(x,0.1,z),Vector3(12,0.2,8),Color("52764e"))
			box(self,Vector3(x,0.55,z),Vector3(3,0.2,0.8),Color("795b42"),true)
	for z in [65,82]:
		for x in [-20,20]:
			box(self,Vector3(x,3,z),Vector3(12,6,10),Color("9a8b79"),true)
	# Procedural streetscape, kept outside driving lanes.
	for x in [-40,0,40]:
		for z in [-30,-10,10,30]:
			for side in [-1,1]:
				var px = x + side*5.5
				box(self,Vector3(px,0.08,signf(z)*(12.5 if abs(z)==10 else 27.5)),Vector3(1.6,0.16,15),Color("a4a49d"))
				px += side*1.0
				box(self,Vector3(px,1.8,z),Vector3(0.13,3.6,0.13),Color("43494d"))
				atmosphere.register_lamp(box(self,Vector3(px,3.6,z),Vector3(0.6,0.15,0.3),Color("e6d8a0")))
	for x in [-52,52]:
		for z in [-28,28]:
			plant_tree(x,z)
	for x in [-24,-16,16,24]:
		for z in [-84,-72]:
			plant_tree(x,z)
	for i in range(locations.size()):
		var marker = Node3D.new()
		add_child(marker)
		marker.position = locations[i]
		box(marker,Vector3(0,1.5,0),Vector3(0.4,3,0.4),Color("f4b942"))
		markers.append(marker)
	for i in range(25):
		var npc = Node3D.new()
		add_child(npc)
		build_humanoid(npc,Color.from_hsv(float(i)/25,0.45,0.75))
		style_resident(npc,i)
		npc.position = CitizenRoute.position_at(i,city.residents[i].employed,clock)
		pedestrians.append(npc)
		pedestrian_paces.append(0.0)
	future_props = Node3D.new()
	add_child(future_props)
	future_props.position = locations[4]
	campaign_marker = Node3D.new()
	add_child(campaign_marker)
	box(campaign_marker,Vector3(0,1.5,0),Vector3(0.4,3,0.4),Color("f4b942"))
func build_road_signals() -> void:
	signal_red = StandardMaterial3D.new()
	signal_red.albedo_color = Color("ff3030")
	signal_red.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	signal_green = StandardMaterial3D.new()
	signal_green.albedo_color = Color("39f47a")
	signal_green.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for x in [-40, 0, 40]:
		for z in [-40, 0, 40]:
			for axis_x in [true, false]:
				var p := Vector3(x + (5.4 if axis_x else -5.4), 0, z + (5.4 if axis_x else -5.4))
				box(self, p + Vector3(0, 1.5, 0), Vector3(0.14, 3, 0.14), Color("43494d"))
				box(self, p + Vector3(0, 3.1, 0), Vector3(0.48, 0.65, 0.48), Color("222831"))
				var lamp := box(self, p + Vector3(0, 3.1, 0), Vector3(0.52, 0.28, 0.52), Color("ff3030"))
				signal_lamps.append(lamp)
				signal_axis.append(axis_x)
	refresh_road_signals()

func refresh_road_signals() -> void:
	var phase: int = 1 if IntersectionPolicy.green(true, intersection_clock) else (2 if IntersectionPolicy.green(false, intersection_clock) else 0)
	if phase == last_signal_phase:
		return
	last_signal_phase = phase
	for i in range(signal_lamps.size()):
		signal_lamps[i].material_override = signal_green if IntersectionPolicy.green(signal_axis[i], intersection_clock) else signal_red

func decorate_facade(p: Vector3, width: float, height: float, depth: float) -> void:
	var front: float = p.z + depth * 0.5
	box(self, Vector3(p.x, height + 0.12, p.z), Vector3(width + 0.35, 0.24, depth + 0.35), Color("43494d"))
	box(self, Vector3(p.x, 1.1, front + 0.04), Vector3(1.4, 2.2, 0.08), Color("43494d"))
	for level in range(1, int(height / 2.0)):
		for column in [-1, 0, 1]:
			var wx: float = p.x + float(column) * width * 0.29
			box(self, Vector3(wx, float(level) * 2.0 + 0.4, front + 0.03), Vector3(1.65, 1.2, 0.06), Color("43494d"))
			box(self, Vector3(wx, float(level) * 2.0 + 0.4, front + 0.08), Vector3(1.48, 1.02, 0.05), Color("45677c"))
			box(self, Vector3(wx, float(level) * 2.0 - 0.23, front + 0.13), Vector3(1.8, 0.12, 0.28), Color("a4a49d"))

func build_venues() -> void:
	for venue in VENUES:
		var p: Vector3 = venue.pos
		var c: Color = venue.color
		# Open-front walk-in buildings, with solid rear and side walls.
		box(self,p+Vector3(0,0.04,0),Vector3(8,0.08,8),Color("999b96"))
		box(self,p+Vector3(0,3.2,0),Vector3(8,0.3,8),c,true)
		box(self,p+Vector3(0,1.5,-3.9),Vector3(8,3,0.2),c,true)
		for side in [-1,1]:
			box(self,p+Vector3(side*3.9,1.5,0),Vector3(0.2,3,8),c,true)
		box(self,p+Vector3(0,0.55,-2.5),Vector3(4,1.1,0.8),Color("596b70"),true)
		var sign = Label3D.new()
		preload("res://game/interiors.gd").furnish(self,venue)
		sign.text = venue.name
		sign.font_size = 48
		sign.pixel_size = 0.012
		add_child(sign)
		sign.position = p+Vector3(0,2.65,4.05)

func venue_action() -> void:
	if driving:
		say("Exit your vehicle before visiting a venue.")
		return
	for i in range(VENUES.size()):
		if player.position.distance_to(VENUES[i].pos) > 3.0:
			continue
		match i:
			0:
				if health >= 100:
					say("Clinic: You are already healthy.")
				elif property.owned.has(4) or Aftermath.active(campaign,state,"grid"):
					health = 100
					say("Clinic · Treatment covered.")
				elif state.cash >= 15:
					state.cash -= 15
					health = 100
					say("Clinic: Treatment complete ($15).")
				else:
					say("Clinic: Treatment costs $15.")
			1:
				say("Archive: AION introduced ORIGIN in 2042. Public records vanished shortly afterward.")
			2:
				if property.owned.has(3):
					stamina = 100.0
					sprint_exhausted = false
					say("Cafe · Stamina restored.")
					return
				say("Cafe: District trust %d | Jobs %d | Funds $%d" % [state.trust,city.jobs,city.funds])
		return
	say("Visit a clinic, archive or cafe (blue minimap markers).")

func build_traffic() -> void:
	for i in range(4):
		var route := RoadLoop.points(i % 2 == 0)
		var start := i * (RoadLoop.STEPS + 1)
		var actor = make_actor(route[start],Color.from_hsv(float(i)/4,0.5,0.8),true)
		traffic.append(actor)
		traffic_routes.append(route)
		traffic_index.append((start+1)%route.size())
		traffic_speed.append(0.0)
func update_traffic(delta: float) -> void:
	intersection_clock += delta
	refresh_road_signals()
	for i in range(traffic.size()):
		var actor: CharacterBody3D = traffic[i]
		var target: Vector3 = traffic_routes[i][traffic_index[i]]
		var offset: Vector3 = target-actor.position
		offset.y = 0
		if offset.length() < 0.22:
			traffic_index[i] = (traffic_index[i]+1)%traffic_routes[i].size()
			target = traffic_routes[i][traffic_index[i]]
			offset = target - actor.position
			offset.y = 0
		var dir: Vector3 = offset.normalized()
		actor.rotation.y = atan2(-dir.x,-dir.z)
		var origin: Vector3 = actor.position+Vector3(0,0.8,0)
		var clearance := 18.0
		var lateral := Vector3(-dir.z, 0, dir.x)
		for lane_offset in [-0.65, 0.0, 0.65]:
			var start: Vector3 = origin + lateral * float(lane_offset)
			var query = make_ray(start, start + dir * 18.0, actor.get_rid())
			var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
			if not hit.is_empty():
				clearance = minf(clearance, start.distance_to(hit.position))
		for pedestrian in pedestrians:
			var gap := TrafficPolicy.crossing_gap(pedestrian.position-actor.position,dir,pedestrian.get_meta("walk_velocity",Vector3.ZERO),traffic_speed[i])
			clearance = minf(clearance,gap)
		var desired: float = TrafficPolicy.desired_speed(clearance, offset.length(), weather)
		var axis_x: bool = absf(dir.x) > absf(dir.z)
		if traffic_index[i] % (RoadLoop.STEPS + 1) == 0:
			var approach := RoadLoop.approach(actor.position,target,axis_x)
			desired = IntersectionPolicy.limit_speed(desired, approach, IntersectionPolicy.green(axis_x, intersection_clock))
		var rate: float = 7.0 if desired < traffic_speed[i] else 2.5
		set_brakes(actor,desired < traffic_speed[i] - 0.05)
		traffic_speed[i] = move_toward(traffic_speed[i], desired, delta * rate)
		actor.velocity = dir*traffic_speed[i]+Vector3.DOWN*2.0
		actor.move_and_slide()
		roll_wheels(actor, traffic_speed[i], delta)
func build_guards() -> void:
	for pos in [Vector3(-46,0,18),Vector3(-32,0,20),Vector3(-46,0,30)]:
		guards.append(make_actor(pos,Color("253950"),false))
		var officer := guards.back() as Node3D
		box(officer.get_node("Torso/NeckPivot/Features"),Vector3(0,1.793,0),Vector3(.24,.068,.25),Color("202e42"))
		box(officer.get_node("Torso/NeckPivot/Features"),Vector3(0,1.765,-.128),Vector3(.23,.02,.115),Color("202e42"))
		box(officer,Vector3(.11,1.35,-.15),Vector3(.055,.075,.018),Color("dfb44c"))
		var patch := Label3D.new()
		officer.add_child(patch)
		patch.text = "POLICE"
		patch.pixel_size = .002
		patch.position = Vector3(0,1.34,.165)
		guard_stun.append(0.0)
		guard_hp.append(60)
		guard_home.append(pos)
		guard_last_seen.append(pos)
		guard_memory.append(0.0)
		guard_cooldowns.append(0.0)
		guard_strikes.append(0.0)
		guard_windups.append(0.0)
func present_record() -> void:
	if driving or state.stage < 4 or not state.events.has("found_record"):
		say("Recover the depot record and approach a patrol on foot.")
		return
	if clearance_cooldown > 0:
		say("Record review available in %ds" % ceili(clearance_cooldown))
		return
	for i in guards.size():
		if guard_hp[i] <= 0 or guard_stun[i] > 0 or guards[i].position.distance_to(player.position) > 8 or not guard_can_see(guards[i]):
			continue
		clearance_time = 25
		clearance_cooldown = 90
		guard_memory.fill(0.0)
		guard_windups.fill(0.0)
		guard_strikes.fill(0.0)
		say("Dispatch confirmed the erasure order. You have 25 seconds to cross.")
		return
	say("Move within eight metres of a conscious officer in clear view.")

func update_guards(delta: float) -> void:
	clearance_time = maxf(0,clearance_time-delta)
	clearance_cooldown = maxf(0,clearance_cooldown-delta)
	attack_delay = maxf(0,attack_delay-delta)
	for i in range(guards.size()):
		if guard_hp[i] <= 0:
			continue
		guard_cooldowns[i] = maxf(0.0, guard_cooldowns[i] - delta)
		guard_strikes[i] = maxf(0.0, guard_strikes[i] - delta)
		var guard: CharacterBody3D = guards[i]
		var offset = player.position-guard.position
		offset.y = 0
		var distance = offset.length()
		var direction = offset.normalized()
		guard.velocity = Vector3.DOWN*2
		guard_memory[i] = maxf(0.0, guard_memory[i] - delta)
		if guard_stun[i] > 0.0:
			guard_stun[i] = maxf(0.0, guard_stun[i] - delta)
			guard.move_and_slide()
			animate_humanoid(guard,0.0)
			guard.get_node("ArmR").rotation.x = -0.75
			continue
		var visible_target: bool = clearance_time <= 0 and not driving and state.stage >= 4 and Perception.detects(distance, (-guard.basis.z).dot(direction), quiet, guard_memory[i] > 0, weather) and guard_can_see(guard)
		if guard_windups[i] > 0.0:
			guard_windups[i] = maxf(0.0, guard_windups[i] - delta)
			if guard_windups[i] == 0.0 and distance <= 1.8 and visible_target:
				health = maxf(0.0, health - 8.0)
		if visible_target:
			if guard_memory[i] <= 0.0:
				alert_squad(i)
			guard_last_seen[i] = player.position
			guard_memory[i] = 5.0
			guard.rotation.y = atan2(-direction.x,-direction.z)
			if distance > 1.6:
				guard.velocity += guard_steering(guard, Police.intercept(i,distance,direction,player.velocity)) * 2.4
			elif guard_cooldowns[i] <= 0:
				guard_windups[i] = 0.3
				guard_cooldowns[i] = 1.8
				guard_strikes[i] = 0.4
		elif state.stage >= 4:
			if clearance_time <= 0 and not driving and not quiet and distance < 8 and player.velocity.length_squared() > 34 and guard_memory[i] <= 0:
				guard_last_seen[i] = player.position
				guard_memory[i] = 2.5
			var destination: Vector3 = Police.investigate(i,guard_memory[i],guard_last_seen[i],guard_home[i],clock)
			var travel: Vector3 = destination - guard.position
			travel.y = 0.0
			if travel.length() > 0.8:
				var heading: Vector3 = travel.normalized()
				guard.rotation.y = atan2(-heading.x, -heading.z)
				guard.velocity += guard_steering(guard, heading) * 1.8
		guard.move_and_slide()
		animate_humanoid(guard, Vector2(guard.velocity.x,guard.velocity.z).length())
		if guard_strikes[i] > 0.0:
			guard.get_node("ArmR").rotation.x = 1.4 * sin(PI * guard_strikes[i] / 0.4)
func alert_squad(source: int) -> void:
	# Share one location on contact. Searching allies cannot relay it.
	for i in range(guards.size()):
		if i == source or guard_hp[i] <= 0 or guard_memory[i] > 0:
			continue
		if guards[source].position.distance_to(guards[i].position) <= 14.0:
			guard_memory[i] = 3.0
			guard_last_seen[i] = player.position

func counter() -> void:
	if driving or attack_delay > 0.0 or state.stage < 4 or stamina < 20.0:
		return
	for i in range(guards.size()):
		if guard_hp[i] <= 0 or guard_windups[i] <= 0.0:
			continue
		if player.position.distance_to(guards[i].position) > 2.0 or not guard_can_see(guards[i]):
			continue
		stamina -= 20.0
		guard_windups[i] = 0.0
		guard_strikes[i] = 0.0
		guard_stun[i] = 1.5
		attack_delay = 0.2
		sound.play_effect("impact")
		say("Strike blocked · Q to counterattack")
		return
	attack_delay = 0.35

func combat_hint() -> String:
	if driving or state.stage < 4:
		return ""
	var hint := ""
	for i in range(guards.size()):
		if guard_hp[i] <= 0 or guard_memory[i] <= 0:
			continue
		if guard_windups[i] > 0.0:
			return "C  Block now" if stamina >= 20 and attack_delay <= 0 else "Evade!"
		hint = "Q Strike · C Block · Backspace show record" if clearance_cooldown <= 0 else "Q Strike · C Block"
	return hint

func attack() -> void:
	if driving or attack_delay > 0 or state.stage < 4:
		return
	clearance_time = 0
	sound.play_effect("attack")
	attack_delay = 0.45
	var nearest = -1
	var distance = 2.5
	for i in range(guards.size()):
		var d = player.position.distance_to(guards[i].position)
		if guard_hp[i] > 0 and d < distance and guard_can_see(guards[i]):
			nearest = i
			distance = d
	if nearest < 0:
		say("No hostile guard within reach.")
		return
	var target = guards[nearest]
	var unseen: bool = quiet and guard_memory[nearest] <= 0 and distance <= 2.0 and (-target.basis.z).dot(target.position.direction_to(player.position)) < -0.5
	guard_hp[nearest] = 0 if unseen else maxi(0,guard_hp[nearest]-30)
	if not unseen:
		guard_memory[nearest] = 5.0
		guard_last_seen[nearest] = player.position
	if guard_hp[nearest] == 0:
		target.hide()
		target.collision_layer = 0
		target.collision_mask = 0
		defeated += 1
		say("Silent takedown." if unseen else "Guard disabled.")
func use_medkit() -> void:
	if medkits > 0 and health < 100:
		sound.play_effect("heal")
		medkits -= 1
		health = minf(100,health+40)
		say("Medkit used.")
func buy_medkit() -> void:
	if not driving and player.position.distance_to(GARAGE) < 4 and state.cash >= 25 and medkits < 5:
		state.cash -= 25
		medkits += 1
		say("Medkit purchased.")
	else:
		say("Medkits: $25 at garage, maximum five.")
func make_actor(pos: Vector3, color: Color, vehicle: bool) -> CharacterBody3D:
	var actor = CharacterBody3D.new()
	add_child(actor)
	actor.position = pos
	var size = Vector3(1.8,1.3,3.4) if vehicle else Vector3(0.6,1.8,0.6)
	var col = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	shape.size = size
	col.shape = shape
	col.position.y = size.y/2
	actor.add_child(col)
	if vehicle:
		var body := Node3D.new()
		body.name = "VehicleBodyVisual"
		actor.add_child(body)
		var shell_scene := load("res://assets/models/sedan.glb") as PackedScene
		if shell_scene != null:
			var shell := shell_scene.instantiate() as Node3D
			body.add_child(shell)
			for part in shell.find_children("*", "MeshInstance3D", true, false):
				if part.name.begins_with("Paint") or part.name.begins_with("Roof"):
					part.add_to_group("body_paint")
					part.material_override = paint_finish(color)
				elif part.name.begins_with("Glass"):
					var glass := StandardMaterial3D.new()
					glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
					glass.albedo_color = Color(0.19,0.33,0.42,0.32)
					glass.roughness = 0.14
					part.material_override = glass
			var cabin := preload("res://assets/models/cabin.glb").instantiate()
			cabin.name = "Cabin"
			body.add_child(cabin)
		else:
			box(body,Vector3(0,0.65,0),Vector3(1.8,0.75,3.4),color)
			box(body,Vector3(0,1.08,-0.95),Vector3(1.72,0.15,1.25),color)
			box(body,Vector3(0,1.08,1.25),Vector3(1.72,0.15,0.75),color)
			box(body,Vector3(0,1.35,0.15),Vector3(1.48,0.55,1.65),Color("354e60"))
			box(body,Vector3(0,1.66,0.15),Vector3(1.48,0.10,1.48),color)
		for side in [-1,1]:
			box(body,Vector3(side*0.92,0.72,0.15),Vector3(0.04,0.12,0.25),Color("22262b"))
			var mirror := box(body,Vector3(side*0.94,1.23,-0.55),Vector3(0.24,0.16,0.25),color)
			mirror.add_to_group("body_paint")
			mirror.material_override = paint_finish(color)
			box(body,Vector3(side*0.71,1.32,0.15),Vector3(0.055,0.53,0.085),Color("22262b"))
		for end in [-1,1]:
			box(body,Vector3(0,0.48,end*1.72),Vector3(1.72,0.18,0.12),Color("22262b"))
		box(body,Vector3(0,0.73,-1.71),Vector3(0.65,0.24,0.05),Color("22262b"))
		for x in [-0.95,0.95]:
			for z in [-1.1,1.1]:
				var wheel = MeshInstance3D.new()
				var tire = CylinderMesh.new()
				tire.top_radius = 0.35
				tire.bottom_radius = 0.35
				tire.height = 0.28
				tire.radial_segments = 20
				wheel.mesh = tire
				wheel.material_override = material(Color("22262b"))
				var pivot := Node3D.new()
				actor.add_child(pivot)
				pivot.position = Vector3(x,0.35,z)
				pivot.add_to_group("wheel_pivots")
				pivot.set_meta("front", z < 0.0)
				pivot.add_child(wheel)
				wheel.rotation.z = PI/2
				wheel.add_to_group("rolling_wheels")
				var alloy := preload("res://assets/models/alloy.glb").instantiate() as Node3D
				wheel.add_child(alloy)
				alloy.position.y = -signf(x) * 0.151
				alloy.name = "Rim"
		var lamps: Array[MeshInstance3D] = []
		for x in [-0.62,0.62]:
			box(body,Vector3(x,0.85,-1.71),Vector3(0.42,0.2,0.04),Color("f4e8b9"))
			lamps.append(box(body,Vector3(x,0.80,1.73),Vector3(0.42,0.13,0.05),Color("a82930")))
		actor.set_meta("lamps",lamps)
		box(body,Vector3(0,0.69,1.73),Vector3(0.45,0.14,0.04),Color("d4e5e3"))
	else:
		build_humanoid(actor,color)
	return actor
func key(code: Key) -> float:
	return 1.0 if Input.is_physical_key_pressed(code) else 0.0
func toggle_pause() -> void:
	paused = not paused
	pause_panel.visible = paused
	if paused or starting:
		focus_menu()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if paused else Input.MOUSE_MODE_CAPTURED
func apply_graphics_quality() -> void:
	sun.shadow_enabled = graphics_quality > 0
	get_viewport().msaa_3d = Viewport.MSAA_2X if graphics_quality == 2 else Viewport.MSAA_DISABLED
	camera.far = 290.0
	sun.directional_shadow_max_distance = 65.0 if graphics_quality == 1 else 110.0
	atmosphere.set_quality(graphics_quality)
func cycle_graphics_quality() -> void:
	graphics_quality = (graphics_quality + 1) % 3
	prefs.quality = graphics_quality
	prefs.persist()
	apply_graphics_quality()
	say("Graphics: " + ["Low", "Medium", "High"][graphics_quality])
func _physics_process(delta: float) -> void:
	sound.speech.stream_paused = paused
	fps_timer += delta
	if fps_timer >= 0.5:
		fps_timer = 0.0
		fps_label.text = "%d FPS | %s | F2 quality · F11 fullscreen" % [Engine.get_frames_per_second(), ["Low", "Medium", "High"][graphics_quality]]
	if paused or starting:
		sound.engine(false, 0.0)
		return
	if recovery_requested:
		recovery_requested = false
		recover_party(false)
	sound.engine(driving, absf(speed))
	sound.set_rain(weather)
	impact_cooldown = maxf(0,impact_cooldown-delta)
	clock += delta
	update_traffic(delta)
	rescue.tick(self,delta)
	update_guards(delta)
	sim_elapsed += delta
	while sim_elapsed >= CityClock.SHIFT:
		sim_elapsed -= CityClock.SHIFT
		city.tick(state.decision)
		property.income(state)
		if Aftermath.active(campaign,state,"vault"):
			state.cash += 10
	var active = car if driving else player
	atmosphere.update_atmosphere(clock, weather, active.position, sun, world_environment)
	pad.poll()
	if pad.movement != Vector2.ZERO or pad.look != Vector2.ZERO or pad.throttle != 0:
		pad_active = true
	if pad.look.length_squared() > 0:
		rig.hold = 2.0
		yaw -= pad.look.x*delta*2.8
		pitch = clampf(pitch-pad.look.y*delta*1.8*(-1 if prefs.invert else 1),-1.1,-0.1)
	var forward = Vector3(-sin(yaw),0,-cos(yaw))
	var right = Vector3(cos(yaw),0,-sin(yaw))
	if driving:
		stamina = minf(100.0, stamina + delta * 12.0)
		if stamina >= 30.0:
			sprint_exhausted = false
		var throttle := clampf(key(KEY_W)-key(KEY_S)+pad.throttle,-1.0,1.0)
		var brake := key(KEY_SPACE)>0 or (pad.held(JOY_BUTTON_B) and not pad.held(JOY_BUTTON_BACK))
		var prior_speed := absf(speed)
		speed = DriveModel.next_speed(speed, throttle, brake, weather, delta)
		steering_input = move_toward(steering_input, clampf(key(KEY_A)-key(KEY_D)-pad.movement.x,-1.0,1.0), delta*3.5)
		car.rotation.y += DriveModel.turn_rate(speed, steering_input, weather)*delta
		set_brakes(car,brake or absf(speed) < prior_speed and throttle != 0)
		roll_wheels(car, speed, delta, steering_input)
		update_vehicle_body(delta)
		var dir = -car.transform.basis.z
		car.velocity.x = dir.x*speed
		car.velocity.z = dir.z*speed
	else:
		set_brakes(car,false)
		previous_drive_speed = 0.0
		body_pitch = move_toward(body_pitch, 0.0, delta * 0.3)
		body_roll = move_toward(body_roll, 0.0, delta * 0.3)
		var parked_body := car.get_node_or_null("VehicleBodyVisual") as Node3D
		if parked_body != null:
			parked_body.rotation = Vector3(body_pitch, 0.0, body_roll)
		var dir = (forward*(key(KEY_W)-key(KEY_S)-pad.movement.y)+right*(key(KEY_D)-key(KEY_A)+pad.movement.x)).limit_length(1.0)
		quiet = Input.is_key_pressed(KEY_CTRL) and attack_delay <= 0.0
		var sprinting: bool = not quiet and (key(KEY_SHIFT)>0 or (pad.held(JOY_BUTTON_LEFT_STICK) and not pad.held(JOY_BUTTON_BACK))) and dir.length()>0.1 and not sprint_exhausted
		stamina = clampf(stamina + delta * (-18.0 if sprinting else 12.0), 0.0, 100.0)
		if stamina <= 0.0:
			sprint_exhausted = true
		elif stamina >= 30.0:
			sprint_exhausted = false
		player.velocity.x = dir.x*(1.8 if quiet else (7.0 if sprinting else 4.0))
		player.velocity.z = dir.z*(1.8 if quiet else (7.0 if sprinting else 4.0))
		if dir.length()>0.1:
			player.rotation.y = atan2(-dir.x,-dir.z)
	active.velocity.y -= 18*delta
	var impact_speed = Vector2(active.velocity.x, active.velocity.z).length()
	active.move_and_slide()
	if not driving:
		animate_humanoid(player,Vector2(player.velocity.x,player.velocity.z).length())
		if attack_delay > 0.0:
			player.get_node("ArmR").rotation.x = 1.5 * sin(PI * attack_delay / 0.45)
		footstep_timer -= delta
		if player.is_on_floor() and Vector2(player.velocity.x,player.velocity.z).length() > 0.5 and footstep_timer <= 0.0:
			sound.play_effect("step")
			footstep_timer = 0.3 if Vector2(player.velocity.x,player.velocity.z).length()>5.0 else 0.48
	if driving:
		resolve_car_contact(impact_speed)
	if health <= 0 or active.position.y < -5 or abs(active.position.x)>98 or abs(active.position.z)>98:
		recover_party(health <= 0)
		active = car if driving else player
	minimap.location = active.position
	minimap.personal_car = car.position
	minimap.driving = driving
	minimap.collect_car = state.stage == 5 and campaign.needs_car()
	minimap.heading = active.rotation.y
	minimap.has_objective = Aftermath.stage(campaign,state) != 2
	if state.stage < 5:
		minimap.objective = locations[state.stage]
	elif not campaign.complete():
		minimap.objective = campaign.target()
	else:
		minimap.objective = Aftermath.target(campaign,state)
	minimap.vehicles.clear()
	for vehicle in traffic:
		minimap.vehicles.append(vehicle.position)
	minimap.venues.clear()
	for venue in VENUES:
		minimap.venues.append(venue.pos)
	minimap.jobs.clear()
	for job in DistrictJobs.JOBS:
		minimap.jobs.append(job.start)
	if minimap.job_active != (jobs.active >= 0):
		minimap.prefer_job = jobs.active >= 0
	minimap.job_active = jobs.active >= 0
	if jobs.active >= 0:
		minimap.job_target = jobs.target()
	interface_elapsed += delta
	if interface_elapsed >= 0.1:
		minimap.queue_redraw()
		parking_hint = parking_status() if driving and absf(speed) <= 5.0 else ""
		interface_elapsed = 0.0
	var progress := -1.0
	if cinematic_time > 0.0:
		cinematic_time = maxf(0.0,cinematic_time-delta)
		progress = 1.0 - cinematic_time / maxf(cinematic_duration,0.01)
		if cinematic_time <= 0.0:
			cinematic_panel.hide()
			dismiss_cast()
	if driving and prefs.follow_car:
		yaw = rig.follow(yaw,car.rotation.y,speed,delta)
	rig.frame(camera,active,yaw,pitch,driving,0.0 if prefs.reduced_motion else speed,key(KEY_X)>0 or (pad.held(JOY_BUTTON_RIGHT_STICK) and not pad.held(JOY_BUTTON_BACK)),-1.0 if prefs.reduced_motion else progress,delta)
	if is_instance_valid(cast_actor):
		frame_conversation(progress)
	for i in range(pedestrians.size()):
		var person: Dictionary = city.residents[i]
		var npc = pedestrians[i]
		if speaker == i and in_conversation():
			npc.set_meta("walk_velocity",Vector3.ZERO)
			pedestrian_paces[i] = 0.0
			animate_humanoid(npc,0.0)
			var facing: Vector3 = player.position - npc.position
			npc.rotation.y = atan2(-facing.x,-facing.z)
			continue
		var next_pos := CitizenRoute.position_at(i,person.employed,clock)
		next_pos.y = npc.position.y
		var direction: Vector3 = next_pos-npc.position
		var heading := direction.normalized()
		var clearance := 100.0
		var vehicle_clearance := 100.0
		for j in range(pedestrians.size()):
			if j != i:
				clearance = minf(clearance, PedestrianPolicy.ahead_distance(npc.position,heading,pedestrians[j].position,0.35))
		for vehicle in traffic:
			vehicle_clearance = minf(vehicle_clearance, PedestrianPolicy.ahead_distance(npc.position,heading,vehicle.position,1.5))
		vehicle_clearance = minf(vehicle_clearance, PedestrianPolicy.ahead_distance(npc.position,heading,car.position,1.5))
		var pace := PedestrianPolicy.pace(clearance,vehicle_clearance)
		var previous: Vector3 = npc.position
		npc.position = npc.position.move_toward(next_pos,delta*pace)
		npc.position.y = lerpf(0.04,0.16,smoothstep(4.6,5.0,absf(npc.position.z)))
		npc.set_meta("walk_velocity",(npc.position-previous)/maxf(delta,0.001))
		pedestrian_paces[i] = previous.distance_to(npc.position)/maxf(delta,0.001)
		if direction.length() > 0.001 and pedestrian_paces[i] > 0.05:
			npc.rotation.y = atan2(-direction.x,-direction.z)
		animate_humanoid(npc,pedestrian_paces[i])
	notice_time = maxf(0,notice_time-delta)
	hud.text = "ECHOES OF TOMORROW | THE AWAKENING\n%s\nCash: $%d | Trust: %d | %s\nWASD move/drive · Mouse camera · E interact · F vehicle\n1/2 choice · F6 save · F9 load · Esc mouse" % [objective_text(),state.cash,state.trust,"FUTURE ECHO" if echo else "2045"]
	hud.text += "\nDistrict shift %d | Jobs %d | Funds $%d | T forecast · R overcast · G citizen" % [city.day+1,city.jobs,city.funds]
	if state.stage == 5:
		hud.text += "\nEnding: " + campaign.ending() if campaign.complete() else "\nNext chapter: " + campaign.current().title
	hud.text += "\nB trade | Workshop: %s | Stock: %d/3 | Deliveries: %d" % ["Owned" if business.owned else "$100",business.stock,business.deliveries]
	hud.text += "\nHealth: %d/100 | Esc menu | Space brake" % int(health)
	hud.text += "\nQ melee | H heal | J buy medkit | Kits %d | Guards disabled %d" % [medkits,defeated]
	if driving:
		hud.text += "\nSpeed: %d km/h | %s" % [int(absf(speed)*3.6), "Wet grip" if weather else "Dry grip"]
	hud.text += "\nV visit venue | Blue map markers | " + district_name(active.position)
	hud.text += "\nK district jobs | Completed: %d" % jobs.completed
	if jobs.active >= 0:
		hud.text += " | Objective %d/2" % (jobs.checkpoint + 1)
	hud.text += "\nO properties · P buy · U improve | %d/5 · $%d/shift" % [property.owned.size(),property.daily()]
	health_bar.value = health
	if not detailed_hud:
		hud.text = "%s | %s\n%s\n$%d | Trust %d | %s\n%s\nTab journal · F1 controls · O properties · G talk" % ["FUTURE ECHO" if echo else "2045", district_name(active.position), objective_text(), state.cash, state.trust, "Driving %d km/h" % int(absf(speed)*3.6) if driving else "On foot", "Job objective %d/2" % (jobs.checkpoint + 1) if jobs.active >= 0 else "E interact · F vehicle"]
	if driving:
		hud.text += "\nZ camera · Hold X for rear view"
	if driving and not parking_hint.is_empty():
		hud.text += "\n" + parking_hint
	if not driving:
		hud.text += "\nStamina: %d%% | Car: %d m" % [int(stamina), int(player.position.distance_to(car.position))]
	if state.stage == 5:
		hud.text += "\nL  Recent evidence · Y  Switch year"
	if property_index >= 0:
		hud.text += "\nO next · N cancel · " + property.describe(property_index)
	elif minimap.job_active and minimap.has_objective:
		hud.text += "\nN  Switch route · " + ("District job" if minimap.tracking_job() else "Story")
	var hint := combat_hint()
	if not hint.is_empty():
		hud.text += "\n" + hint
	if pad_active and not detailed_hud:
		var objective := objective_text().replace("E ","A ").replace("F enter","Y enter").replace("Y →","LB →").replace("1 / 2","← / →")
		hud.text = "%s · $%d · Trust %d · %s\n%s\n%s" % [district_name(active.position),state.cash,state.trust,"2065" if echo else "2045",objective,pad.hints(driving,briefing or state.stage == 3)]
		hud.text += "\n%d km/h · %s" % [int(absf(speed)*3.6),parking_hint] if driving else "\nStamina %d%% · %s" % [int(stamina),hint.replace("C ","B ").replace("Q ","X ")]
		if property_index >= 0:
			hud.text += "\n" + property.describe(property_index).replace("P buy","↑ buy").replace("U upgrade","↓ upgrade")
	if clearance_time > 0:
		hud.text += "\nPolice clearance · %ds" % ceili(clearance_time)
	if rescue.manual:
		hud.text += "\nP2 drone · " + ("Docked" if driving else ("Charge %ds" % ceili(rescue.cooldown) if rescue.cooldown > 0 else "End heal · Delete stun"))
	if jobs.active == DistrictJobs.RELAY:
		hud.text += "\n" + jobs.relay_hint()
	if quiet and not driving:
		hud.text = "QUIET  ·  " + hud.text
	hud.text = CityClock.display(clock) + "  ·  " + hud.text
	message.position.y = 440 if detailed_hud else 205
	message.text = notice if notice_time>0 else ""
func business_action() -> void:
	if driving:
		say("Exit the vehicle to trade.")
		return
	if player.position.distance_to(GARAGE) < 4:
		if business.buy(state):
			say("Workshop purchased. Buy supplies at the east depot.")
		else:
			say("Workshop already owned or $100 required.")
	elif player.position.distance_to(DEPOT) < 4:
		var discount: bool = property.owned.has(2)
		var price := 12 if discount else 20
		say("Supplies purchased for $%d." % price if business.supply(state,discount) else "Need a workshop, $%d and free stock space." % price)
	elif player.position.distance_to(CUSTOMER) < 4:
		var bonus: bool = property.owned.has(0)
		say("Delivery complete · $%d and trust." % (55 if bonus else 45) if business.deliver(state,city,bonus) else "No stock to deliver.")
	else:
		say("B: garage purchase / east depot supplies / Maya delivery.")
func show_cinematic(title: String, dialogue: String, duration: float = 5.0) -> void:
	dismiss_cast()
	sound.dialogue(title,dialogue)
	if sound.speech.stream != null:
		duration = maxf(duration,sound.speech.stream.get_length()+.1)
	if title.ends_with("ARJUN") or title.ends_with("MAYA"):
		duration = maxf(duration,5.5)
		cast_actor = Node3D.new()
		add_child(cast_actor)
		build_humanoid(cast_actor,Color("935932") if title.ends_with("ARJUN") else Color("237569"))
		var head_mount := cast_actor.get_node("Torso/NeckPivot/Features") as Node3D
		rounded_part(head_mount,Vector3(0,1.599,-.125),Vector3(.056,.008,.007),Color("612d2a"))
		mouth = head_mount.get_child(-1)
		if title.ends_with("MAYA"):
			rounded_part(head_mount,Vector3(0,1.71,.125),Vector3(.16,.16,.17),Color("302326"))
			for side in [-1,1]:
				rounded_part(head_mount,Vector3(.101*side,1.646,.038),Vector3(.052,.132,.234),Color("302326"))
		else:
			for side in [-1,1]:
				var frame := MeshInstance3D.new()
				var ring := TorusMesh.new()
				ring.inner_radius = .028
				ring.outer_radius = .032
				frame.mesh = ring
				frame.material_override = material(Color("403934"))
				head_mount.add_child(frame)
				frame.position = Vector3(side*.044,1.663,-.133)
				frame.rotation.x = PI*.5
			box(head_mount,Vector3(0,1.668,-.134),Vector3(.032,.004,.004),Color("403934"))
		cast_actor.position = locations[0 if title.ends_with("ARJUN") else 2]
		if cast_actor.position.distance_to(player.position) < 1.3:
			cast_actor.position = player.position + Vector3.FORWARD.rotated(Vector3.UP,yaw)*1.55
		cast_actor.rotation.y = atan2(cast_actor.position.x-player.position.x,cast_actor.position.z-player.position.z)
	var ending_index := ["The Architect","The Liberator","The Emperor","The Ordinary Life"].find(title)
	rig.shot = 2 + ending_index if ending_index >= 0 else (1 if state.stage == 5 else 0)
	cinematic_duration = duration
	cinematic_time = duration
	cinematic_caption.text = title + "\n" + dialogue + ("\n[B dismiss · D-pad ← / → choose]" if pad_active and briefing else ("\n[B dismiss]" if pad_active else "\n[Enter to dismiss]"))
	cinematic_panel.show()
func say(text: String) -> void:
	speaker = -1
	notice = text
	notice_time = 8
func _unhandled_input(event: InputEvent) -> void:
	if journal.visible:
		journal.navigate(event)
		return
	if prefs.visible:
		if event.is_action_pressed("ui_cancel"):
			prefs.close()
		return
	if starting:
		return
	if event is InputEventJoypadButton and event.pressed:
		pad_active = true
		pad.device = event.device
		if event.button_index == JOY_BUTTON_START or (paused and event.button_index == JOY_BUTTON_B):
			toggle_pause()
			return
		if not paused:
			var code: Key = pad.command(event.button_index,pad.held(JOY_BUTTON_BACK),driving,cinematic_time>0)
			if code != KEY_NONE:
				handle_action(code)
		return
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_ESCAPE:
		toggle_pause()
		return
	if paused or starting:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rig.hold = 2.0
		var sensitivity: float = 0.003*prefs.sensitivity/100.0
		yaw -= event.relative.x*sensitivity
		pitch = clampf(pitch-event.relative.y*sensitivity*(-1 if prefs.invert else 1),-1.1,-0.1)
	if event is InputEventKey and event.pressed and not event.echo:
		pad_active = false
		handle_action(event.physical_keycode)

func handle_action(code: Key) -> void:
	match code:
		KEY_F7:
			if not uplink.linked: rescue.toggle(self)
		KEY_TAB: open_journal()
		KEY_ENTER:
			cinematic_time = 0.0
			cinematic_panel.hide()
			dismiss_cast()
		KEY_Z:
			if driving:
				rig.mode = (rig.mode+1)%3
				say("Chase camera · " + ["Standard","Close","Wide"][rig.mode])
		KEY_O:
			property_index = (property_index+1) % property.SITES.size()
			minimap.property_target = property.SITES[property_index].pos
			minimap.queue_redraw()
		KEY_U: say(property.interact((car if driving else player).position,state,true))
		KEY_P: say(property.interact((car if driving else player).position,state))
		KEY_K:
			say(jobs.interact((car if driving else player).position,state,15 if Aftermath.active(campaign,state,"press") else 0, echo))
			refresh_job_markers()
		KEY_V: venue_action()
		KEY_F1: detailed_hud = not detailed_hud
		KEY_F2: cycle_graphics_quality()
		KEY_F3: customize_car()
		KEY_F4: customize_outfit()
		KEY_M: sound.toggle_mute()
		KEY_C: counter()
		KEY_N:
			if property_index >= 0:
				property_index = -1
				minimap.property_target = Vector3.INF
				minimap.queue_redraw()
			elif minimap.job_active and minimap.has_objective:
				minimap.prefer_job = not minimap.prefer_job
				minimap.queue_redraw()
		KEY_BACKSPACE: present_record()
		KEY_Q: attack()
		KEY_L:
			if state.stage == 5:
				say(campaign.case_notes())
		KEY_H: use_medkit()
		KEY_J: buy_medkit()
		KEY_F: toggle_vehicle()
		KEY_B: business_action()
		KEY_E: interact()
		KEY_1: select_option(0)
		KEY_2: select_option(1)
		KEY_F6: save_game()
		KEY_R: weather = not weather
		KEY_G: inspect_resident()
		KEY_I: sponsor_resident()
		KEY_Y:
			if state.stage == 5:
				echo = not echo
				update_world()
		KEY_T:
			if state.stage == 3 or (state.stage == 5 and not campaign.complete() and not campaign.pending()):
				open_journal()
				journal.turn(-1)
				return
			var prediction = city.forecast(state.decision,10)
			say("10-shift forecast: %d jobs, $%d district funds" % [prediction.jobs,prediction.funds])
		KEY_F9: load_game()
func resolve_car_contact(impact_speed: float) -> void:
	# Only the component directed into a wall is lost. Ignore separating contacts.
	var heading := -car.transform.basis.z * signf(speed)
	var strongest := 0.0
	for i in range(car.get_slide_collision_count()):
		var normal := car.get_slide_collision(i).get_normal()
		if absf(normal.y) < 0.4:
			strongest = maxf(strongest,-heading.dot(normal))
	if strongest <= 0.0:
		return
	speed = DriveModel.retained_speed(speed,strongest)
	if impact_cooldown <= 0.0 and impact_speed * strongest > 8.0:
		sound.play_effect("impact")
		health = maxf(0,health-DriveModel.collision_damage(impact_speed,strongest))
		impact_cooldown = 1.0

func clear_vehicle_path(point: Vector3) -> bool:
	if absf(point.x) > 97.9 or absf(point.z) > 97.9:
		return false
	var query := PhysicsShapeQueryParameters3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.85,1.78,0.85)
	query.shape = shape
	query.exclude = [car.get_rid(),player.get_rid()]
	query.transform = Transform3D(Basis.IDENTITY,car.position + Vector3.UP * 0.92)
	query.motion = point-car.position
	query.motion.y = 0.0
	var space := get_world_3d().direct_space_state
	if space.cast_motion(query)[0] < 1.0:
		return false
	query.motion = Vector3.ZERO
	query.transform = Transform3D(Basis.IDENTITY,point + Vector3.UP * 0.92)
	return space.intersect_shape(query,1).is_empty()

func available_exit() -> Vector3:
	for offset in [2.5,-2.5,1.7,-1.7]:
		var point: Vector3 = car.position + car.transform.basis.x * float(offset)
		if not clear_vehicle_path(point):
			continue
		var occupied := false
		for npc in pedestrians:
			if npc.position.distance_squared_to(point) < 0.81:
				occupied = true
				break
		if not occupied:
			return point
	return Vector3.INF

func toggle_vehicle() -> void:
	if driving:
		if absf(speed) > 1.0:
			say("Stop the car before exiting.")
			return
		var exit_pos := available_exit()
		if not exit_pos.is_finite():
			say("Exit blocked. Move the car first.")
			return
		player.position = exit_pos
		player.velocity = Vector3.ZERO
		car.velocity = Vector3.ZERO
		player.show()
		player.collision_layer = 1
		player.collision_mask = 1
		driving = false
		speed = 0
	elif player.position.distance_to(car.position)<4:
		if not clear_vehicle_path(player.position):
			say("Move beside an unobstructed door.")
			return
		player.hide()
		player.collision_layer = 0
		player.collision_mask = 0
		driving = true
		rig.hold = 0.0
		car.velocity = Vector3.ZERO
		steering_input = 0.0
func interact() -> void:
	if state.stage == 5:
		if campaign.complete():
			if Aftermath.stage(campaign,state) == 2:
				show_cinematic(campaign.ending(), campaign.epilogue(), 10.0)
				return
			var result := Aftermath.attempt(campaign,state,city,player.position,echo,driving)
			if result.is_empty():
				say(Aftermath.prompt(campaign,state) + " · Y switches years")
				return
			show_cinematic(Aftermath.PROJECTS[campaign.ending()][1],result,9.0)
			say(result)
			update_world()
			checkpoint()
		elif campaign.pending():
			var before: int = campaign.step
			say(campaign.investigate(car.position if driving else player.position,echo,driving,speed,state))
			if campaign.step != before:
				update_world()
				checkpoint()
		elif not driving and player.position.distance_to(campaign.target()) < 4:
			var chapter = campaign.current()
			briefing = true
			show_cinematic(str(chapter.title), str(chapter.brief) + "\n1: " + str(chapter.choices[0]) + " | 2: " + str(chapter.choices[1]), 8.0)
			say(chapter.brief + "\n1: " + chapter.choices[0] + " | 2: " + chapter.choices[1])
		else:
			say("Walk to the gold chapter marker.")
		return
	if driving or player.position.distance_to(locations[state.stage])>4:
		say("Walk to the gold objective marker first.")
		return
	var previous_stage: int = state.stage
	match state.stage:
		0:
			show_cinematic("THE AWAKENING — ARJUN", "Your identity was erased. Find the record near the east depot.")
			state.advance("met_arjun")
			state.trust += 5
			say("Arjun: Your identity was erased. Find the record near the east depot.")
		1:
			state.advance("found_record")
			say("Record recovered. AION authorized your disappearance.")
		2:
			show_cinematic("THE AWAKENING — MAYA", "Arjun needs funding. Your choice could change the district.")
			state.advance("met_maya")
			state.cash += 100
			say("Maya: Arjun needs funding. Your choice could change the district.")
		3: say("1: Community garage | 2: Corporate redevelopment · T compare")
		4:
			state.advance("viewed_future")
			echo = true
			say("2065: Your decision changed this district. Press Y to toggle the future view.")
	update_world()
	if previous_stage != state.stage:
		checkpoint()
func select_option(option: int) -> void:
	if state.stage != 5:
		choose("community" if option == 0 else "corporate")
		return
	if campaign.complete() or not briefing or driving or player.position.distance_to(campaign.target()) >= 4:
		return
	if campaign.select(option,state,city):
		cinematic_time = 0.0
		cinematic_panel.hide()
		dismiss_cast()
		briefing = false
		if campaign.complete():
			show_cinematic(campaign.ending(), campaign.epilogue(), 10.0)
		say("Ending: " + campaign.ending() if campaign.complete() else "Decision recorded. Follow the next marker.")
		update_world()
		checkpoint()
	else:
		say("Insufficient funds. Choose another option.")
func choose(value: String) -> void:
	if state.stage == 3 and not driving and player.position.distance_to(locations[3])<4:
		state.choose(value)
		city.witness("redevelopment:"+value,20 if value == "community" else -10)
		say("Decision recorded. Visit the western district.")
		update_world()
		checkpoint()
func update_world() -> void:
	campaign_marker.visible = state.stage == 5 and Aftermath.stage(campaign,state) != 2
	if campaign_marker.visible:
		campaign_marker.position = Aftermath.target(campaign,state) if campaign.complete() else campaign.target()
	for i in range(markers.size()):
		markers[i].visible = i == state.stage
	for child in future_props.get_children():
		future_props.remove_child(child)
		child.queue_free()
	if echo:
		if state.decision == "community":
			for i in range(3):
				echo_block(Vector3(-5+i*5,1.5,8),Vector3(4,3,4),Color("4d9b78"))
		else:
			echo_block(Vector3(0,7,8),Vector3(8,14,8),Color("587d9e"))
		Future.build(self)
		if campaign.complete():
			var data: Array = Aftermath.PROJECTS[campaign.ending()]
			var site: Vector3 = future_props.to_local(data[2])
			var restored := Aftermath.stage(campaign,state) == 2
			var tint: Color = data[6] if restored else Color("c65548")
			var sign := Label3D.new()
			sign.name = "InterventionStatus"
			sign.text = str(data[1]) + ("  /  RESTORED" if restored else "  /  OFFLINE")
			sign.position = site + Vector3.UP*4.4
			sign.modulate = tint
			sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			sign.font_size = 44
			future_props.add_child(sign)
			for i in range(3):
				echo_block(site+Vector3((i-1)*0.65,3.7,0),Vector3(0.48,0.16,0.48),tint if restored or i == 0 else Color("444855"))
const Conversations = preload("res://game/conversations.gd")
var speaker := -1
var memory_offset := 0

func in_conversation() -> bool:
	return speaker >= 0 and not driving and notice_time > 0 and player.position.distance_to(pedestrians[speaker].position) < 4.0

func inspect_resident() -> void:
	if driving:
		return
	if in_conversation():
		memory_offset += 1
	else:
		speaker = -1
		memory_offset = 0
		var distance := 4.0
		for i in range(pedestrians.size()):
			var d = player.position.distance_to(pedestrians[i].position)
			if d < distance:
				speaker = i
				distance = d
	if speaker < 0:
		say("Approach a citizen and press G.")
		return
	show_conversation()

func show_conversation() -> void:
	notice = Conversations.line(city.residents[speaker],memory_offset)
	notice_time = 8.0

func sponsor_resident() -> void:
	if not in_conversation():
		say("Talk to a job seeker with G first.")
		return
	if city.residents[speaker].employed:
		say("This resident already has work.")
		return
	if not city.sponsor(speaker,state):
		say("Training costs $30.")
		return
	memory_offset = 0
	show_conversation()
	checkpoint()

var protected_backups := {}
var save_path := "user://echoes_save_v5.json"
func save_game() -> void:
	if write_slot(save_path):
		say("Story and district progress saved.")

func checkpoint() -> void:
	if write_slot(save_path + ".auto"):
		notice += "  •  Checkpoint saved"

func write_slot(path: String) -> bool:
	var temp = path + ".tmp"
	var f = FileAccess.open(temp,FileAccess.WRITE)
	if f == null:
		say("Save failed.")
		return false
	f.store_string(JSON.stringify({"version":5,"clearance_time":clearance_time,"clearance_cooldown":clearance_cooldown,"rescue_charge":rescue.cooldown,"encounter":Encounter.capture(self),"city_time":clock,"signals":intersection_clock,"traffic":RoadLoop.snapshot(traffic,traffic_index,traffic_speed),"walkers":CityClock.snapshot(pedestrians),"paint_index":paint_index,"outfit_index":outfit_index,"properties":property.owned,"improvements":property.upgraded,"elapsed":minf(sim_elapsed,29.9999),"district_jobs":jobs.snapshot(),"medkits":medkits,"guard_hp":guard_hp,"health":health,"business":business.snapshot(),"operation_step":campaign.step,"campaign":campaign.choices,"story":state.snapshot(),"city":city.snapshot(),"weather":weather,"echo":echo,"player_pos":[(car.position if driving else player.position).x,(car.position if driving else player.position).y,(car.position if driving else player.position).z],"was_driving":driving,"car_pos":[car.position.x,car.position.y,car.position.z],"car_yaw":car.rotation.y,"view_yaw":yaw,"view_pitch":pitch,"chase":rig.mode}))
	f.flush()
	var write_error = f.get_error()
	f.close()
	if write_error != OK:
		say("Save write failed; previous save retained.")
		return false
	if not protected_backups.has(path) and FileAccess.file_exists(path):
		if DirAccess.copy_absolute(path, path + ".bak") != OK:
			say("Save backup failed; previous save retained.")
			return false
	if DirAccess.rename_absolute(temp, path) != OK:
		say("Save replacement failed; backup retained.")
		return false
	protected_backups.erase(path)
	return true

func load_game() -> void:
	read_slot(save_path)

func read_slot(slot: String) -> bool:
	for suffix in ["", ".bak"]:
		var path: String = slot + suffix
		if not FileAccess.file_exists(path):
			continue
		var data = JSON.parse_string(FileAccess.get_file_as_string(path))
		if restore_snapshot(data):
			if suffix != "":
				protected_backups[slot] = true
				say("Recovered progress from backup.")
			else:
				protected_backups.erase(slot)
				if slot != save_path:
					say("Checkpoint restored.")
			return true
	say("No valid checkpoint found." if slot != save_path else "No valid manual save found.")
	if starting:
		title_status.text = notice
	return false

func restore_snapshot(data: Variant) -> bool:
	var next_state = State.new()
	var next_city = City.new()
	if not data is Dictionary or data.get("version") != 5 or not data.get("story") is Dictionary or not data.get("city") is Dictionary:
		say("Invalid save.")
		return false
	if not next_state.restore(data.story) or not next_city.restore(data.city):
		say("Invalid save data.")
		return false
	var next_campaign = Campaign.new()
	if not next_campaign.restore(data.get("campaign")) or not next_campaign.restore_step(data.get("operation_step",0)) or (next_state.stage < 5 and (next_campaign.index > 0 or next_campaign.step > 0)):
		say("Invalid campaign save.")
		return false
	var next_business = Business.new()
	if not next_business.restore(data.get("business")):
		say("Invalid business save.")
		return false
	var next_jobs = DistrictJobs.new()
	if not next_jobs.restore(data.get("district_jobs",{"active":-1,"completed":0})):
		say("Invalid district jobs save.")
		return false
	var next_property = preload("res://game/property.gd").new()
	var elapsed = data.get("elapsed",0)
	if not (elapsed is int or elapsed is float) or not is_finite(elapsed) or elapsed < 0 or elapsed >= 30:
		say("Invalid district clock.")
		return false
	if data.has("encounter") and not Encounter.valid(data.encounter,guards.size()):
		say("Invalid encounter save.")
		return false
	if data.has("traffic") and not RoadLoop.valid(data.traffic,traffic_routes):
		say("Invalid traffic data.")
		return false
	var saved_time = data.get("city_time",next_city.day*CityClock.SHIFT+elapsed)
	var signals = data.get("signals",saved_time)
	if not CityClock.valid(saved_time) or not CityClock.valid(signals):
		say("Invalid city time.")
		return false
	if not next_property.restore(data.get("properties",[]),data.get("improvements",[])):
		say("Invalid property save.")
		return false
	cinematic_time = 0.0
	cinematic_panel.hide()
	dismiss_cast()
	property = next_property
	jobs = next_jobs
	refresh_job_markers()
	var delay = data.get("clearance_cooldown",0)
	var pass_time = data.get("clearance_time",0)
	clearance_cooldown = float(delay) if Encounter.bounded(delay,0,90) else 0.0
	clearance_time = minf(clearance_cooldown,float(pass_time)) if Encounter.bounded(pass_time,0,25) else 0.0
	var charge = data.get("rescue_charge",0)
	rescue.cooldown = clampf(float(charge),0,60) if (charge is int or charge is float) and is_finite(float(charge)) else 0.0
	rescue.offset = Vector3.ZERO
	var saved_health = data.get("health",100.0)
	health = clampf(float(saved_health),1,100) if (saved_health is float or saved_health is int) and is_finite(float(saved_health)) else 100.0
	var saved_kits = data.get("medkits",1)
	medkits = clampi(int(saved_kits),0,5) if (saved_kits is int or saved_kits is float) and is_finite(float(saved_kits)) else 1
	var saved_guards = data.get("guard_hp",[])
	defeated = 0
	for i in range(guards.size()):
		var hp = saved_guards[i] if saved_guards is Array and saved_guards.size() == guards.size() else 60
		guard_hp[i] = clampi(int(hp),0,60) if (hp is int or hp is float) and is_finite(float(hp)) else 60
		guard_memory[i] = 0.0
		guard_cooldowns[i] = 0.0
		guard_strikes[i] = 0.0
		guard_windups[i] = 0.0
		guard_stun[i] = 0.0
		guard_last_seen[i] = guard_home[i]
		guards[i].position = guard_home[i]
		guards[i].velocity = Vector3.ZERO
		guards[i].visible = guard_hp[i] > 0
		guards[i].collision_layer = 1 if guard_hp[i] > 0 else 0
		guards[i].collision_mask = 1 if guard_hp[i] > 0 else 0
		if guard_hp[i] == 0:
			defeated += 1
	business = next_business
	campaign = next_campaign
	briefing = false
	attack_delay = 0.0
	state = next_state
	var saved_paint = data.get("paint_index",0)
	paint_index = clampi(int(saved_paint),0,PAINTS.size()-1) if (saved_paint is int or saved_paint is float) and is_finite(float(saved_paint)) else 0
	apply_car_paint()
	var saved_outfit = data.get("outfit_index",0)
	outfit_index = clampi(int(saved_outfit),0,OUTFITS.size()-1) if (saved_outfit is int or saved_outfit is float) and is_finite(float(saved_outfit)) else 0
	apply_outfit()
	city = next_city
	weather = data.get("weather",false) == true
	echo = data.get("echo",false) == true and state.stage == 5
	sim_elapsed = float(elapsed)
	clock = float(saved_time)
	intersection_clock = float(signals)
	if data.has("traffic"):
		for i in traffic.size():
			var row: Array = data.traffic[i]
			traffic[i].position = Vector3(row[0],0.001,row[1])
			traffic[i].rotation.y = row[2]
			traffic_index[i] = int(row[3])
			traffic_speed[i] = float(row[4])
			traffic[i].velocity = -traffic[i].transform.basis.z * traffic_speed[i]
			set_brakes(traffic[i],false)
	refresh_road_signals()
	CityClock.restore_people(pedestrians,city.residents,clock,data.get("walkers"))
	pedestrian_paces.fill(0.0)
	property_index = -1
	minimap.property_target = Vector3.INF
	if driving:
		player.show()
		player.collision_layer = 1
		player.collision_mask = 1
		driving = false
	player.position = safe_position(data.get("player_pos"),Vector3(0,0,8))
	car.position = safe_position(data.get("car_pos"),Vector3(4,0,8))
	var saved_yaw = data.get("car_yaw",0.0)
	car.rotation.y = float(saved_yaw) if (saved_yaw is float or saved_yaw is int) and is_finite(float(saved_yaw)) else 0.0
	if data.get("was_driving", false) == true:
		player.hide()
		player.collision_layer = 0
		player.collision_mask = 0
		driving = true
	var saved_view = data.get("view_yaw",car.rotation.y if driving else 0.0)
	var saved_pitch = data.get("view_pitch",-0.25)
	var saved_mode = data.get("chase",0)
	yaw = wrapf(float(saved_view),-PI,PI) if (saved_view is int or saved_view is float) and is_finite(saved_view) else 0.0
	pitch = clampf(float(saved_pitch),-1.1,-0.1) if (saved_pitch is int or saved_pitch is float) and is_finite(saved_pitch) else -0.25
	rig.mode = int(saved_mode) if (saved_mode is int or saved_mode is float) and saved_mode >= 0 and saved_mode < 3 and saved_mode == int(saved_mode) else 0
	rig.hold = 0.0
	rig.reach = rig.DISTANCES[rig.mode] if driving else 5.0
	camera.fov = 75.0
	player.velocity = Vector3.ZERO
	car.velocity = Vector3.ZERO
	speed = 0.0
	steering_input = 0.0
	impact_cooldown = 0.0
	parking_hint = ""
	stamina = 100.0
	sprint_exhausted = false
	if data.has("encounter"):
		Encounter.apply(self,data.encounter)
	atmosphere.update_atmosphere(clock,weather,car.position if driving else player.position,sun,world_environment)
	update_world()
	say("Story and district restored.")
	return true

func safe_position(value: Variant, fallback: Vector3) -> Vector3:
	if not value is Array or value.size() != 3:
		return fallback
	for component in value:
		if not (component is int or component is float) or not is_finite(float(component)):
			return fallback
	var pos = Vector3(float(value[0]),float(value[1]),float(value[2]))
	if abs(pos.x)>98 or abs(pos.z)>98 or pos.y < -0.5 or pos.y > 3:
		return fallback
	return pos

func rounded_part(parent: Node3D, pos: Vector3, dimensions: Vector3, color: Color) -> void:
	var instance = MeshInstance3D.new()
	var sphere = SphereMesh.new()
	sphere.radial_segments = 12
	sphere.rings = 6
	instance.mesh = sphere
	instance.material_override = material(color)
	parent.add_child(instance)
	instance.position = pos
	instance.scale = dimensions

func build_humanoid(actor: Node3D, color: Color) -> void:
	var character_scene := load("res://assets/models/field_actor.glb") as PackedScene
	if character_scene != null:
		var character := character_scene.instantiate() as Node3D
		actor.add_child(character)
		character.name = "Torso"
		var head := character.find_child("Head*",true,false) as Node3D
		var neck := Node3D.new()
		neck.name = "NeckPivot"
		character.add_child(neck)
		neck.position.y = 1.52
		var features := Node3D.new()
		features.name = "Features"
		neck.add_child(features)
		features.position.y = -1.52
		if head:
			head.reparent(features,false)
		for part in character.find_children("Jacket*", "MeshInstance3D", true, false):
			part.material_override = material(color)
			part.add_to_group("outfit_parts")
	else:
		box(actor,Vector3(0,1.18,0),Vector3(0.48,0.62,0.3),color)
		actor.get_child(actor.get_child_count()-1).add_to_group("outfit_parts")
		rounded_part(actor, Vector3(0,1.65,0), Vector3(0.30,0.34,0.29), Color("bd967a"))
		rounded_part(actor, Vector3(0,1.77,0.025), Vector3(0.31,0.13,0.30), Color("332b28"))
	for side in [-1,1]:
		var leg = Node3D.new()
		leg.name = "LegL" if side < 0 else "LegR"
		actor.add_child(leg)
		leg.position = Vector3(side*0.13,0.87,0)
		rounded_part(leg,Vector3(0,-0.17,0),Vector3(0.21,0.47,0.23),Color("344352"))
		var knee := Node3D.new()
		knee.name = "Knee"
		leg.add_child(knee)
		knee.position.y = -0.36
		rounded_part(knee,Vector3(0,-0.17,0),Vector3(0.17,0.44,0.19),Color("344352"))
		var ankle := Node3D.new()
		ankle.name = "Ankle"
		knee.add_child(ankle)
		ankle.position.y = -.39
		rounded_part(ankle,Vector3(0,-.027,-.049),Vector3(.19,.154,.32),Color("302f32"))
		box(ankle,Vector3(0,-.087,-.05),Vector3(.176,.044,.293),Color("181f23"))
		var arm = Node3D.new()
		arm.name = "ArmL" if side < 0 else "ArmR"
		actor.add_child(arm)
		arm.position = Vector3(side*0.33,1.42,0)
		rounded_part(arm,Vector3(0,-0.13,0),Vector3(0.17,0.36,0.18),color)
		arm.get_child(arm.get_child_count()-1).add_to_group("outfit_parts")
		var elbow := Node3D.new()
		elbow.name = "Elbow"
		arm.add_child(elbow)
		elbow.position.y = -0.27
		rounded_part(elbow,Vector3(0,-0.12,0),Vector3(0.145,0.31,0.15),color)
		elbow.get_child(0).add_to_group("outfit_parts")
		rounded_part(elbow,Vector3(0,-0.30,0),Vector3(0.13,0.18,0.14),Color("bd967a"))

func animate_humanoid(actor: Node3D, pace: float) -> void:
	var phase := float(actor.get_meta("stride_phase",actor.get_index()*2.4))
	var amount := clampf(pace/3.5,0.0,1.0)
	phase = fposmod(phase + get_physics_process_delta_time() * (4.0 + minf(pace,7.0)*1.3),TAU)
	actor.set_meta("stride_phase",phase)
	var torso := actor.get_node_or_null("Torso") as Node3D
	if torso:
		torso.position.y = .012*absf(sin(phase))*amount+.004*sin(phase*.45)
		torso.rotation.y = .055*sin(phase)*amount
		torso.rotation.z = .018*cos(phase)*amount
		if actor != cast_actor:
			var neck := torso.get_node("NeckPivot") as Node3D
			neck.rotation.y = -torso.rotation.y*.7+.06*sin(phase*.32)*(1.0-amount)
	for side in ["L","R"]:
		var leg := actor.get_node("Leg"+side) as Node3D
		var arm := actor.get_node("Arm"+side) as Node3D
		var bend := maxf(0.0,cos(phase))*amount
		var swing := sin(phase)*amount*0.55
		leg.rotation.x = swing + 0.35*bend
		leg.get_node("Knee").rotation.x = -0.82*bend
		leg.get_node("Knee/Ankle").rotation.x = -swing*.80+.23*bend
		arm.rotation.x = -swing*0.8
		arm.get_node("Elbow").rotation.x = 0.15 + amount*0.45
		phase += PI

func district_name(pos: Vector3) -> String:
	if pos.x > 60: return "East Industrial"
	if pos.x < -60: return "West Residential"
	if pos.z < -60: return "North Park"
	if pos.z > 60: return "South Market"
	return "Central Meridian"

func build_job_markers() -> void:
	for job in DistrictJobs.JOBS:
		var marker = Node3D.new()
		add_child(marker)
		marker.position = job.start
		box(marker,Vector3(0,1.2,0),Vector3(0.5,2.4,0.5),Color("a778e8"))
		job_markers.append(marker)
	job_target = Node3D.new()
	add_child(job_target)
	box(job_target,Vector3(0,1.2,0),Vector3(0.5,2.4,0.5),Color("ff8735"))
	refresh_job_markers()
func refresh_job_markers() -> void:
	for marker in job_markers:
		marker.visible = jobs.active < 0
	job_target.visible = jobs.active >= 0
	if jobs.active >= 0:
		job_target.position = jobs.target()

func make_ray(origin: Vector3, destination: Vector3, excluded_rid: RID) -> PhysicsRayQueryParameters3D:
	var query = PhysicsRayQueryParameters3D.new()
	query.from = origin
	query.to = destination
	query.collision_mask = 0xFFFFFFFF
	var exclusions: Array[RID] = [excluded_rid]
	query.exclude = exclusions
	return query

func roll_wheels(actor: Node3D, velocity: float, delta: float, steering: float = 0.0) -> void:
	for child in actor.get_children():
		if child is Node3D and child.is_in_group("wheel_pivots"):
			var pivot: Node3D = child
			if pivot.get_meta("front", false):
				pivot.rotation.y = DriveModel.wheel_angle(velocity, steering)
			for mesh in pivot.get_children():
				if mesh is MeshInstance3D and mesh.is_in_group("rolling_wheels"):
					mesh.rotate_object_local(Vector3.UP, velocity * delta / 0.35)

func guard_can_see(guard: CharacterBody3D) -> bool:
	var query = make_ray(guard.position + Vector3.UP, player.position + Vector3.UP, guard.get_rid())
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	return hit.is_empty() or hit.get("collider") == player

# Local obstacle avoidance: prefer forward travel, then deterministic detours.
func guard_steering(guard: CharacterBody3D, heading: Vector3) -> Vector3:
	var origin: Vector3 = guard.position + Vector3.UP * 0.8
	for angle in [0.0, 0.65, -0.65, 1.3, -1.3]:
		var candidate: Vector3 = heading.rotated(Vector3.UP, float(angle))
		var side: Vector3 = Vector3(-candidate.z, 0.0, candidate.x)
		var clear: bool = true
		for offset in [-0.35, 0.0, 0.35]:
			var start: Vector3 = origin + side * float(offset)
			var query: PhysicsRayQueryParameters3D = make_ray(start, start + candidate * 1.8, guard.get_rid())
			var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
			if not hit.is_empty() and hit.get("collider") != player:
				clear = false
				break
		if clear:
			return candidate
	return Vector3.ZERO

func update_vehicle_body(delta: float) -> void:
	var acceleration: float = (speed - previous_drive_speed) / maxf(delta, 0.001)
	previous_drive_speed = speed
	var target: Vector2 = DriveModel.body_lean(acceleration, speed, steering_input)
	body_pitch = move_toward(body_pitch, target.x, delta * 0.45)
	body_roll = move_toward(body_roll, target.y, delta * 0.45)
	var body := car.get_node_or_null("VehicleBodyVisual") as Node3D
	if body != null:
		body.rotation = Vector3(body_pitch, 0.0, body_roll)

func customize_car() -> void:
	if driving or player.position.distance_to(GARAGE) > 5.0 or player.position.distance_to(car.position) > 8.0:
		say("Park near Arjun's garage and stand beside your car to repaint it.")
		return
	var cost := 0 if Aftermath.active(campaign,state,"tools") else 20
	if state.cash < cost:
		say("Repainting costs $20.")
		return
	state.cash -= cost
	paint_index = (paint_index + 1) % PAINTS.size()
	apply_car_paint()
	say("Vehicle repainted for $20." if cost else "Apprentices repainted the car for free.")

func apply_car_paint() -> void:
	for part in car.find_children("*", "MeshInstance3D", true, false):
		if part.is_in_group("body_paint"):
			part.material_override = paint_finish(PAINTS[paint_index])

func customize_outfit() -> void:
	if driving or player.position.distance_to(GARAGE) > 5.0:
		say("Visit Arjun's garage on foot to change outfits.")
		return
	outfit_index = (outfit_index + 1) % OUTFITS.size()
	apply_outfit()
	say("Outfit changed.")

func apply_outfit() -> void:
	for part in get_tree().get_nodes_in_group("outfit_parts"):
		if part is MeshInstance3D and player.is_ancestor_of(part):
			part.material_override = material(OUTFITS[outfit_index])

func objective_text() -> String:
	if state.stage < 5:
		return objectives[state.stage]
	if campaign.complete():
		if Aftermath.stage(campaign,state) != 2:
			return Aftermath.prompt(campaign,state)
		return campaign.ending() + " · E replay epilogue"
	if campaign.needs_car() and not driving:
		return "Collect your car · %d m · F enter" % int(player.position.distance_to(car.position))
	var distance := int(player.position.distance_to(campaign.target()))
	if driving:
		distance = int(car.position.distance_to(campaign.target()))
	if campaign.pending():
		return "%s · %d m" % [campaign.instruction(echo),distance]
	return "%s · %d m · %s" % [campaign.current().title, distance, "1 / 2 decide · T compare" if briefing and distance < 4 and not driving else "E investigate on foot"]

func echo_block(pos: Vector3, size: Vector3, tint: Color) -> void:
	var block := box(future_props,pos,size,tint)
	var surface := StandardMaterial3D.new()
	surface.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	surface.albedo_color = Color(tint,0.38)
	surface.emission_enabled = true
	surface.emission = tint
	block.material_override = surface
	block.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

var paint_cache := {}
var brake_finish: StandardMaterial3D

func paint_finish(tint: Color) -> StandardMaterial3D:
	if not paint_cache.has(tint):
		var finish := StandardMaterial3D.new()
		finish.albedo_color = tint
		finish.metallic = 0.4
		finish.roughness = 0.24
		paint_cache[tint] = finish
	return paint_cache[tint]

func set_brakes(actor: Node3D, active: bool) -> void:
	if actor.get_meta("braking",false) == active:
		return
	actor.set_meta("braking",active)
	if brake_finish == null:
		brake_finish = StandardMaterial3D.new()
		brake_finish.albedo_color = Color("ff4535")
		brake_finish.emission_enabled = true
		brake_finish.emission = Color("ff2010")
		brake_finish.emission_energy_multiplier = 2.0
	for lamp in actor.get_meta("lamps"):
		lamp.material_override = brake_finish if active else material(Color("a82930"))

func parking_gap(direction: float) -> float:
	var query := PhysicsShapeQueryParameters3D.new()
	var sensor := BoxShape3D.new()
	sensor.size = Vector3(1.8,1.2,0.1)
	query.shape = sensor
	query.exclude = [player.get_rid(),car.get_rid()]
	var axis := car.transform.basis.z * direction
	var origin := car.position + Vector3.UP*0.65 + axis*1.65
	query.transform = Transform3D(car.transform.basis,origin)
	var space := get_world_3d().direct_space_state
	if not space.intersect_shape(query,1).is_empty():
		return 0.0
	query.motion = axis * 3.0
	var gap := space.cast_motion(query)[0] * 3.0
	for npc in pedestrians:
		var offset: Vector3 = npc.position - car.position
		var along := offset.dot(axis)
		if along > 0 and absf(offset.dot(car.transform.basis.x)) < 1.25:
			gap = minf(gap,maxf(0.0,along-2.05))
	return gap

func parking_status() -> String:
	var notices := PackedStringArray()
	for side in [-1.0,1.0]:
		var gap := parking_gap(side)
		if gap < 3.0:
			var label := "Front" if side < 0 else "Rear"
			notices.append(label + (" STOP" if gap < 0.45 else " %.1f m" % gap))
	return "  ·  ".join(notices)

func request_recovery() -> void:
	recovery_requested = true
	if paused:
		toggle_pause()

func recover_party(defeated_player: bool) -> void:
	var origin := car.position if driving else player.position
	var bay := preload("res://game/recovery.gd").nearest(self,origin)
	if bay.is_empty():
		say("Recovery unavailable while all locations are blocked.")
		return
	var point: Vector3 = bay.point
	car.position = point
	car.rotation = Vector3(0,PI/2,0)
	player.position = point + Vector3.BACK*2.4
	player.rotation = Vector3.ZERO
	player.show()
	player.collision_layer = 1
	player.collision_mask = 1
	driving = false
	player.velocity = Vector3.ZERO
	car.velocity = Vector3.ZERO
	speed = 0.0
	previous_drive_speed = 0.0
	steering_input = 0.0
	body_pitch = 0.0
	body_roll = 0.0
	car.get_node("VehicleBodyVisual").rotation = Vector3.ZERO
	set_brakes(car,false)
	parking_hint = ""
	impact_cooldown = 0.0
	attack_delay = 0.0
	cinematic_time = 0.0
	cinematic_panel.hide()
	dismiss_cast()
	briefing = false
	yaw = 0.0
	pitch = -0.25
	rig.hold = 0.0
	rig.reach = 5.0
	if defeated_player:
		health = 100
		stamina = 100
		sprint_exhausted = false
	for i in guards.size():
		guard_memory[i] = 0.0
		guard_last_seen[i] = guard_home[i]
		guard_windups[i] = 0.0
		guard_strikes[i] = 0.0
	say("Recovered at %s · Your car is beside you." % bay.name)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready():
		if "--benchmark" in OS.get_cmdline_user_args():
			return
		if journal.visible:
			journal_from_pause = true
		elif not starting and not paused:
			toggle_pause()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and uplink.host:
		if event.physical_keycode == KEY_F8: uplink.admit()
		if event.physical_keycode == KEY_F10: uplink.eject()
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_F11:
		var window := get_window()
		window.mode = Window.MODE_WINDOWED if window.mode == Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
		get_viewport().set_input_as_handled()

func plant_tree(x: float, z: float) -> void:
	var tree := preload("res://assets/models/linden.glb").instantiate() as Node3D
	add_child(tree)
	tree.position = Vector3(x,0,z)
	tree.rotation.y = x + z
	tree.scale = Vector3.ONE * (1.0 + 0.14*sin(x*z))
	tree.add_to_group("lindens")

func dismiss_cast() -> void:
	sound.speech.stop()
	if is_instance_valid(cast_actor):
		cast_actor.queue_free()
		cast_actor = null

func frame_conversation(progress: float) -> void:
	animate_humanoid(cast_actor,0)
	var samples: Array = preload("res://game/voice_curve.gd").ENVELOPE.get(sound.speech.stream.resource_path,[])
	var frame := int(sound.speech.get_playback_position()*24)
	mouth.scale.y = .007 + (.016*float(samples[frame]) if sound.speech.playing and frame < samples.size() else 0.0)
	var gesture := sin(PI*clampf((progress-.12)/.65,0,1))
	var neck := cast_actor.get_node("Torso/NeckPivot") as Node3D
	var toward := cast_actor.to_local(player.position)
	var gaze := clampf(atan2(-toward.x,-toward.z),-.62,.62)
	var nod := sin(TAU*clampf((progress-.17)/.23,0,1))*.10
	neck.rotation.y = lerp_angle(neck.rotation.y,gaze,.12)
	neck.rotation.x = 0.0 if prefs.reduced_motion else nod
	cast_actor.get_node("ArmR").rotation.x = .48*gesture
	cast_actor.get_node("ArmR/Elbow").rotation.x = .2+.95*gesture
	if prefs.reduced_motion or driving or player.position.distance_to(cast_actor.position)>5: return
	var face := cast_actor.position + Vector3.UP*1.55
	var axis := -cast_actor.basis.z
	var side := cast_actor.basis.x
	var shot := face + axis*1.45 + side*(.8-.35*progress)+Vector3.UP*.12
	var hit := get_world_3d().direct_space_state.intersect_ray(make_ray(face,shot,player.get_rid()))
	if hit.is_empty() and shot.distance_to(player.position+Vector3.UP*1.55)>.45:
		camera.position = shot
		camera.look_at(face)
		camera.fov = 52

func style_resident(npc: Node3D, index: int) -> void:
	var features := npc.get_node("Torso/NeckPivot/Features") as Node3D
	var width := .92 + .04*(index%5)
	var height := .94 + .03*((index*3)%5)
	npc.scale = Vector3(width,height,width)
	var accent: Color = [Color("384754"),Color("993b34"),Color("40584c"),Color("9a6939"),Color("5e4c66")][index/5]
	match index%5:
		0:
			rounded_part(features,Vector3(0,1.788,.008),Vector3(.25,.15,.29),accent)
			box(features,Vector3(0,1.756,-.124),Vector3(.205,.016,.13),accent)
		1:
			rounded_part(features,Vector3(0,1.715,.136),Vector3(.163,.186,.18),Color("302326"))
			rounded_part(features,Vector3(0,1.575,.153),Vector3(.105,.29,.102),Color("302326"))
		2:
			rounded_part(npc.get_node("Torso"),Vector3(0,1.475,0),Vector3(.345,.101,.305),accent)
			box(npc.get_node("Torso"),Vector3(-.085,1.332,-.161),Vector3(.084,.29,.023),accent)
		3:
			for side in [-1,1]:
				rounded_part(features,Vector3(side*.055,1.659,-.117),Vector3(.093,.053,.03),Color("26303b"))
			box(features,Vector3(0,1.668,-.128),Vector3(.04,.009,.012),Color("26303b"))
		4:
			rounded_part(features,Vector3(0,1.795,.01),Vector3(.26,.19,.285),accent)
			rounded_part(features,Vector3(0,1.744,0),Vector3(.273,.079,.295),accent.darkened(.24))
