extends Control
# LAN/direct ENet co-op with version check, optional 6-char room code, and host approval.
const GAME_VERSION := "1.0.0"

var game
var host := false
var linked := false
var approved := false
var require_code := false
var room_code := ""
var client_code := ""
var handshake_ok := false
var prompt: Label
var waiting := 0.0

func admit() -> void:
	if not host or partner == 0 or approved: return
	approved = true
	require_release = true
	prompt.text = "Pilot approved   ·   Code %s   ·   F10 disconnect" % room_code

func eject() -> void:
	if not host or partner == 0: return
	approved = false
	handshake_ok = false
	release_pilot()
	multiplayer.multiplayer_peer.disconnect_peer(partner)
	partner = 0
	prompt.hide()

var partner := 0
var command := 0
var age := 9.0
var timer := 0.0
var telemetry := PackedFloat32Array()
var status := "Connecting..."
var require_release := false
var previous_manual := false

func launch(world, address: String, expected_code: String = "", enforce_code: bool = false) -> Error:
	if game != null: return ERR_ALREADY_IN_USE
	host = address.is_empty()
	require_code = host and enforce_code
	room_code = (expected_code.strip_edges().to_upper() if not expected_code.is_empty() else preload("res://game/lan_discovery.gd").make_room_code()) if host else ""
	client_code = expected_code.strip_edges().to_upper() if not host else ""
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_server(27845,1) if host else peer.create_client(address,27845)
	if err != OK:
		return err
	game = world
	prompt = Label.new()
	if host:
		get_parent().add_child(prompt)
		prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
		prompt.position = Vector2(340,64)
		prompt.add_theme_font_size_override("font_size",19)
		prompt.add_theme_constant_override("outline_size",7)
		prompt.hide()
	else:
		add_child(prompt)
		prompt.hide()
	multiplayer.peer_connected.connect(func(id):
		partner = id
		if host:
			approved = false
			handshake_ok = not require_code
			waiting = 30.0
			if handshake_ok:
				prompt.text = "Pilot request   ·   Room %s   ·   F8 accept   ·   F10 reject" % room_code
				prompt.show()
		else:
			status = "Verifying room & version..."
			hello.rpc_id(1, GAME_VERSION, client_code))
	multiplayer.peer_disconnected.connect(func(_id):
		if partner != _id: return
		approved = false
		handshake_ok = false
		prompt.hide()
		partner = 0
		release_pilot()
		telemetry.clear()
		status = "Disconnected · Esc to exit")
	multiplayer.connection_failed.connect(func(): status = "Connection failed · Esc to exit")
	multiplayer.multiplayer_peer = peer
	visible = not host
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if not host:
		game.title_panel.hide()
		if not game.sound.muted: game.sound.toggle_mute()
		game.set_process_unhandled_input(false)
	return OK

@rpc("any_peer", "call_remote", "reliable")
func hello(version: String, code: String) -> void:
	if not host or partner == 0 or multiplayer.get_remote_sender_id() != partner:
		return
	if version != GAME_VERSION:
		reject_notice.rpc_id(partner, "Version mismatch (host %s)" % GAME_VERSION)
		eject()
		return
	if require_code and code.strip_edges().to_upper() != room_code:
		reject_notice.rpc_id(partner, "Invalid room code")
		eject()
		return
	handshake_ok = true
	prompt.text = "Pilot request   ·   Room %s   ·   F8 accept   ·   F10 reject" % room_code
	prompt.show()

@rpc("authority", "call_remote", "reliable")
func reject_notice(reason: String) -> void:
	if not host:
		status = reason + " · Esc to exit"

func release_pilot() -> void:
	if host and linked:
		game.rescue.manual = previous_manual
		game.rescue.offset = Vector3.ZERO
		game.say("Pilot link lost · Local control restored")
	linked = false
	require_release = false
	command = 0

@rpc("any_peer","call_remote","unreliable_ordered")
func pilot(bits: int) -> void:
	if not host or not approved or partner == 0 or multiplayer.get_remote_sender_id() != partner or bits < 0 or bits > 63:
		return
	if not linked:
		previous_manual = game.rescue.manual
		game.rescue.manual = true
	linked = true
	age = 0
	apply_command(bits)

func standby() -> bool:
	return game.driving or game.paused or game.starting

func apply_command(bits: int) -> void:
	if standby():
		require_release = true
	elif bits == 0:
		require_release = false
	command = 0 if require_release else bits

@rpc("authority","call_remote","unreliable_ordered")
func radar(data: PackedFloat32Array) -> void:
	if host or data.size() != 17: return
	for value in data:
		if not is_finite(value): return
	telemetry = data
	age = 0

func _process(delta: float) -> void:
	if game == null: return
	if host and partner != 0 and not approved:
		waiting -= delta
		if waiting <= 0: eject()
		return
	age += delta
	if host and linked and (standby() or age > .35):
		command = 0
		require_release = true
	if age > 2 and linked: release_pilot()
	if not host:
		if Input.is_key_pressed(KEY_ESCAPE): get_tree().quit()
		queue_redraw()
	timer -= delta
	if partner == 0 or timer > 0: return
	timer = .05
	if host:
		var unit = game.rescue
		var data := PackedFloat32Array([game.health,unit.cooldown,unit.offset.x,unit.offset.z,1.0 if standby() else (2.0 if require_release else 0.0)])
		for i in range(3):
			var d: Vector3 = game.guards[i].position-game.player.position
			data.append(d.x if game.guard_hp[i] > 0 and game.state.stage >= 4 else 999)
			data.append(d.z)
		for i in range(3):
			data.append(game.guards[i].rotation.y)
			data.append(-game.guard_stun[i] if game.guard_stun[i] > 0 else game.guard_memory[i])
		radar.rpc_id(partner,data)
	else:
		var bits := 0
		var keys := [KEY_RIGHT,KEY_LEFT,KEY_DOWN,KEY_UP,KEY_END,KEY_DELETE]
		for i in keys.size():
			if Input.is_physical_key_pressed(keys[i]): bits |= 1<<i
		pilot.rpc_id(1,bits)

func _draw() -> void:
	if host or game == null: return
	var font := ThemeDB.fallback_font
	var c := size/2
	draw_rect(Rect2(Vector2.ZERO,size),Color("081827"))
	draw_string(font,Vector2(42,54),"MERIDIAN   /   RESCUE PILOT   ·   v%s" % GAME_VERSION,0,-1,25,Color("62e3da"))
	if telemetry.is_empty() or age > 2:
		draw_string(font,c-Vector2(150,0),status if telemetry.is_empty() else "Signal lost",0,-1,22)
		return
	for radius in [64,128,192,256]:
		draw_arc(c,radius,0,TAU,100,Color("285261"),2,true)
	draw_circle(c,10,Color.WHITE)
	for i in range(5,11,2):
		var d := Vector2(telemetry[i],telemetry[i+1])
		if d.length() > 8: continue
		var pos := c+d*32
		var heading := Vector2.UP.rotated(-telemetry[i+6])
		var state := telemetry[i+7]
		var tint := Color("89bafa") if state < 0 else (Color("ff6d65") if state > 0 else Color("f8c36b"))
		if state >= 0:
			draw_line(pos,pos+heading*24,tint,3,true)
		else:
			draw_string(font,pos+Vector2(12,-8),"%.1fs" % -state,0,-1,16,tint)
		draw_circle(pos,8,tint)
	draw_arc(c+Vector2(telemetry[2],telemetry[3])*32,16,0,TAU,32,Color("61ffbe"),4,true)
	draw_string(font,Vector2(40,106),"HP %d   /   Recharge %.1fs   /   %s" % [telemetry[0],telemetry[1],"Standby" if telemetry[4] == 1 else ("Release controls" if telemetry[4] == 2 else "Active")],0,-1,20)
	draw_string(font,Vector2(40,size.y-40),"Arrows fly   ·   End heal   ·   Delete stun   ·   White Alex   ·   Green drone   ·   Gold patrol   ·   Red alert   ·   Blue stunned   ·   Esc exit",0,-1,16)
