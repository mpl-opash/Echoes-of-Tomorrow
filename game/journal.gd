extends PanelContainer

signal dismissed
const Legacy = preload("res://game/aftermath.gd")
const OPENING = [
	"Arjun confirmed that someone erased my identity.",
	"The depot record names AION as the authorizing party.",
	"Maya put $100 toward the garage decision.",
	"",
	"The same district exists in two years. I can switch between them."
]
var pages: Array[Dictionary] = []
var page := 0
var heading := Label.new()
var body := RichTextLabel.new()
var counter := Label.new()

func _ready() -> void:
	hide()
	set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	offset_left = -395
	offset_right = 395
	offset_top = -260
	offset_bottom = 260
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color("0e1b28")
	panel.set_content_margin_all(28)
	panel.set_corner_radius_all(12)
	panel.border_color = Color("63dcc6")
	panel.border_width_top = 3
	add_theme_stylebox_override("panel",panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation",15)
	add_child(layout)
	var header := HBoxContainer.new()
	layout.add_child(header)
	var brand := Label.new()
	brand.text = "NOVA MERIDIAN   /   FIELD JOURNAL"
	brand.modulate = Color("63dcc6")
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(brand)
	header.add_child(counter)
	heading.add_theme_font_size_override("font_size",28)
	layout.add_child(heading)
	body.bbcode_enabled = true
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_font_size_override("normal_font_size",18)
	body.add_theme_color_override("default_color",Color("dce7f1"))
	layout.add_child(body)
	var controls := HBoxContainer.new()
	layout.add_child(controls)
	for caption in ["‹  Previous","Close","Next  ›"]:
		var button := Button.new()
		button.text = caption
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.focus_mode = Control.FOCUS_NONE
		controls.add_child(button)
		match caption:
			"Close": button.pressed.connect(dismissed.emit)
			"‹  Previous": button.pressed.connect(turn.bind(-1))
			_: button.pressed.connect(turn.bind(1))

func entry(title: String, text: String) -> void:
	pages.append({"title":title,"text":text})

func open(game: Node) -> void:
	pages.clear()
	var story = game.state
	var arc = game.campaign
	var summary := "[color=#ffc56c]CURRENT OBJECTIVE[/color]\n" + str(game.objective_text())
	if arc.pending() and story.stage == 5:
		summary += "\n" + arc.instruction(game.echo)
	if game.jobs.active >= 0:
		summary += "\n\nDISTRICT JOB   /   %s · Step %d of 2" % [game.jobs.JOBS[game.jobs.active].name,game.jobs.checkpoint+1]
	summary += "\n\nShift %d   ·   %d residents employed   ·   $%d district funds" % [game.city.day+1,game.city.jobs,game.city.funds]
	summary += "\n$%d cash   ·   %d trust   ·   $%d property income per shift" % [story.cash,story.trust,game.property.daily()]
	summary += "\n\n[color=#63dcc6]← / →  Browse chapters     ·     Esc or B  Close[/color]"
	entry("Alex Vale   /   "+("2065" if game.echo else "2045"),summary)
	var notes := PackedStringArray()
	for i in range(story.stage):
		if i == 3:
			notes.append("I chose the community garage." if story.decision == "community" else "I signed the corporate redevelopment agreement.")
		else:
			notes.append(OPENING[i])
	entry("The Awakening","\n\n".join(notes) if not notes.is_empty() else "Find Arjun at the garage to begin.")
	if story.stage == 5:
		for i in range(mini(arc.index+1,arc.CHAPTERS.size())):
			var chapter: Dictionary = arc.CHAPTERS[i]
			var findings := PackedStringArray()
			for j in range(arc.OPS[i].size()):
				var task: Array = arc.OPS[i][j]
				if i == arc.index and j >= arc.step:
					findings.append("[color=#ffc56c]NEXT[/color]   "+str(task[4]))
					break
				findings.append("[color=#63dcc6]%s   /   %s[/color]\n%s" % ["2065" if task[2] else "2045",task[4],task[5]])
			if i < arc.index:
				var pick: int = arc.choices[i]
				findings.append("DECISION   /   %s\nCash %+d   ·   Trust %+d" % [chapter.choices[pick],chapter.cash[pick],chapter.trust[pick]])
			elif not arc.pending():
				findings.append("Return to the gold marker for the decision.")
			entry(chapter.title,"\n\n".join(findings))
	if arc.complete():
		var project: Array = Legacy.PROJECTS[arc.ending()]
		var text := str(arc.epilogue()) + "\n\n[color=#63dcc6]" + str(project[1]) + "[/color]"
		for i in range(Legacy.stage(arc,story)):
			text += "\n\n"+str(project[4+i])
		entry(arc.ending(),text)
	if story.stage == 3 or (story.stage == 5 and not arc.complete() and not arc.pending()):
		entry("Future Echo   /   Compare choices",game.Future.report(game))
	page = 0
	turn(0)
	show()

func turn(amount: int) -> void:
	page = posmod(page+amount,pages.size())
	counter.text = "%02d   /   %02d" % [page+1,pages.size()]
	heading.text = pages[page].title
	body.text = pages[page].text
	body.scroll_to_line(0)

func navigate(event: InputEvent) -> void:
	if event.is_action_pressed("ui_left"):
		turn(-1)
	elif event.is_action_pressed("ui_right"):
		turn(1)
	elif event.is_action_pressed("ui_cancel") or event.is_action_pressed("ui_accept"):
		dismissed.emit()
	elif event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_TAB:
		dismissed.emit()
