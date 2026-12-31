extends PanelContainer

signal dismissed
const Locale = preload("res://game/localization.gd")

var tab := 0
var header_label := Label.new()
var body := RichTextLabel.new()
var tab_buttons: Array[Button] = []
var action_row := HBoxContainer.new()
var cached_game: Node

func _ready() -> void:
	hide()
	set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	offset_left = -360
	offset_right = -24
	offset_top = -230
	offset_bottom = 260
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.08, 0.13, 0.94)
	style.border_color = Color("5fe3d8")
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 4
	style.border_width_bottom = 4
	style.set_corner_radius_all(18)
	style.set_content_margin_all(16)
	add_theme_stylebox_override("panel", style)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 10)
	add_child(layout)
	var top := HBoxContainer.new()
	layout.add_child(top)
	header_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_label.add_theme_font_size_override("font_size", 18)
	header_label.add_theme_color_override("font_color", Color("63dcc6"))
	top.add_child(header_label)
	var close_btn := Button.new()
	close_btn.text = "✕"
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.pressed.connect(func(): dismissed.emit())
	top.add_child(close_btn)
	var tabs := HBoxContainer.new()
	layout.add_child(tabs)
	for i in 4:
		var b := Button.new()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(func():
			tab = i
			refresh())
		tabs.add_child(b)
		tab_buttons.append(b)
	body.bbcode_enabled = true
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_font_size_override("normal_font_size", 15)
	body.add_theme_color_override("default_color", Color("e4edf5"))
	layout.add_child(body)
	layout.add_child(action_row)

func open(game: Node) -> void:
	cached_game = game
	refresh()
	show()

func refresh() -> void:
	if cached_game == null:
		return
	var g := cached_game
	var lang: String = g.prefs.language
	header_label.text = Locale.text(lang, "phone_title") + "  ·  " + ("2065" if g.echo else "2045")
	var keys := ["phone_messages", "phone_contacts", "phone_bank", "phone_tools"]
	for i in 4:
		tab_buttons[i].text = Locale.text(lang, keys[i])
		tab_buttons[i].modulate = Color("63dcc6") if i == tab else Color.WHITE
	for child in action_row.get_children():
		action_row.remove_child(child)
		child.queue_free()
	match tab:
		0:
			body.text = build_messages(g)
		1:
			body.text = build_contacts(g)
		2:
			body.text = build_bank(g)
		3:
			body.text = build_tools(g)
			add_tool_button(Locale.text(lang, "phone_toggle_year"), func():
				if g.state.stage == 5:
					g.echo = not g.echo
					g.update_world()
					refresh()
				else:
					g.say("Unlock Future Echo in the Awakening arc first."))
			add_tool_button(Locale.text(lang, "phone_refuel"), func():
				var cost: int = g.Vehicles.refuel_cost(g.fuel)
				if cost <= 0:
					g.say("Tank already full.")
				elif g.state.cash >= cost:
					g.state.cash -= cost
					g.fuel = 100.0
					g.say("Refueled ($%d)." % cost)
					refresh()
				else:
					g.say("Need $%d to refuel." % cost))
	Locale.apply_theme_font(self, lang)

func add_tool_button(label: String, callback: Callable) -> void:
	var btn := Button.new()
	btn.text = label
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.pressed.connect(callback)
	action_row.add_child(btn)

static func build_messages(g: Node) -> String:
	var lines := PackedStringArray()
	if g.wanted.stars() > 0:
		lines.append("[color=#ff6d65]DISPATCH ALERT[/color]\nWanted level %s active. Break line of sight or present the depot record (Backspace)." % g.wanted.badge())
	if g.state.stage == 0:
		lines.append("[color=#ffc56c]ARJUN RAO[/color]\nAlex, come to the garage west of central intersection when you wake up.")
	if g.state.stage >= 1:
		lines.append("[color=#ffc56c]ARJUN RAO[/color]\nYour file was scrubbed by AION. Grab the depot record east of here.")
	if g.state.stage >= 2:
		lines.append("[color=#63dcc6]MAYA CHEN[/color]\nI pulled a witness copy before the wipe. Meet me south-east.")
	if g.state.stage >= 4:
		lines.append("[color=#63dcc6]MAYA CHEN[/color]\nWatch west Meridian patrols. Use Ctrl for stealth or X for EMP pulse.")
	if g.state.stage == 5:
		if g.campaign.complete():
			lines.append("[color=#5ee8ff]LEGACY ARCHIVE[/color]\nEnding reached: %s\n%s" % [g.campaign.ending(), g.campaign.epilogue()])
		else:
			lines.append("[color=#ffc56c]CHAPTER %d / %d · %s[/color]\n%s" % [g.campaign.index + 1, g.campaign.CHAPTERS.size(), g.campaign.current().title, g.campaign.current().brief])
	if g.jobs.active >= 0:
		lines.append("[color=#a778e8]DISTRICT DISPATCH[/color]\nActive job: %s (Step %d/2)" % [g.jobs.JOBS[g.jobs.active].name, g.jobs.checkpoint + 1])
	return "\n\n".join(lines)

static func build_contacts(g: Node) -> String:
	var trust_note := "Allied" if g.state.trust >= 25 else ("Trusted" if g.state.trust >= 5 else "Neutral")
	return (
		"[color=#ffc56c]Arjun Rao · Mechanic[/color]\nCentral Garage · Repaint (F3) · Outfit (F4) · Swap Vehicle (F5)\n\n" +
		"[color=#63dcc6]Maya Chen · Journalist[/color]\nSouth-East Block · Deliveries · Testimony & ORIGIN Files\n\n" +
		"[color=#89bafa]Meridian Dispatch[/color]\nStanding: %s (%d Trust) · Clearance: %s\n\n" % [trust_note, g.state.trust, "Active" if g.clearance_time > 0 else "Standby"] +
		"[color=#a778e8]Emergency Drone[/color]\nStatus: %s" % ("Ready" if g.rescue.cooldown <= 0 else "Recharging %ds" % ceili(g.rescue.cooldown))
	)

static func build_bank(g: Node) -> String:
	var vspec: Dictionary = g.Vehicles.spec(g.vehicle_index)
	return (
		"[color=#63dcc6]MERIDIAN CREDIT UNION[/color]\n\n" +
		"Balance: $%d\nDistrict Trust: %d\nDistrict Funds: $%d\nEmployed Residents: %d / 25\n\n" % [g.state.cash, g.state.trust, g.city.funds, g.city.jobs] +
		"Properties Owned: %d / 5 ($%d / shift)\nWorkshop: %s (Stock %d/3, %d deliveries)\nJobs Completed: %d\n\n" % [g.property.owned.size(), g.property.daily(), "Owned" if g.business.owned else "Not owned", g.business.stock, g.business.deliveries, g.jobs.completed] +
		"Active Vehicle: %s\nFuel: %d%% (Refuel cost: $%d)" % [vspec.name, int(round(g.fuel)), g.Vehicles.refuel_cost(g.fuel)]
	)

static func build_tools(g: Node) -> String:
	return (
		"[color=#63dcc6]QUICK UTILITIES[/color]\n\n" +
		"• EMP Pulse (X on foot): %s\n" % ("Ready (35 stamina)" if g.emp.cooldown <= 0 else "Cooldown %ds" % ceili(g.emp.cooldown)) +
		"• Rescue Drone (F7 local / LAN co-op): %s\n" % ("Ready" if g.rescue.cooldown <= 0 else "%ds" % ceili(g.rescue.cooldown)) +
		"• Future Echo (Y): %s\n" % ("Unlocked" if g.state.stage == 5 else "Locked until Chapter 1 ends") +
		"• Co-op Room Code: %s" % (g.uplink.room_code if not g.uplink.room_code.is_empty() else "Offline")
	)

func navigate(event: InputEvent) -> void:
	if event.is_action_pressed("ui_left"):
		tab = posmod(tab - 1, 4)
		refresh()
	elif event.is_action_pressed("ui_right"):
		tab = posmod(tab + 1, 4)
		refresh()
	elif event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_QUOTELEFT):
		dismissed.emit()
