extends PanelContainer

signal closed
signal changed
var path := "user://preferences.cfg"
var quality := 0
var sensitivity := 100
var volume := 80
var follow_car := true
var invert := false
var reduced_motion := false
var rows: VBoxContainer

func _ready() -> void:
	hide()
	set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	offset_left = -230
	offset_right = 230
	offset_top = -215
	offset_bottom = 215
	var margin := MarginContainer.new()
	for side in ["left","right","top","bottom"]:
		margin.add_theme_constant_override("margin_"+side,20)
	add_child(margin)
	rows = VBoxContainer.new()
	margin.add_child(rows)
	rows.add_theme_constant_override("separation",9)
	load_values()

func load_values() -> void:
	var config := ConfigFile.new()
	if config.load(path) != OK:
		return
	for key in ["quality","sensitivity","volume","follow_car","invert","reduced_motion"]:
		var value = config.get_value("settings",key,get(key))
		if typeof(value) == typeof(get(key)):
			set(key,value)
	quality = clampi(quality,0,2)
	sensitivity = clampi(sensitivity,25,200)
	volume = clampi(volume,0,100)

func persist() -> bool:
	var config := ConfigFile.new()
	for key in ["quality","sensitivity","volume","follow_car","invert","reduced_motion"]:
		config.set_value("settings",key,get(key))
	return config.save(path) == OK

func caption(title: String) -> Label:
	var label := Label.new()
	label.text = title
	rows.add_child(label)
	return label

func slider(title: String, field: String, low: int, high: int) -> void:
	var label := caption(title+"  %d%%" % get(field))
	var bar := HSlider.new()
	bar.min_value = low
	bar.max_value = high
	bar.step = 5
	bar.value = get(field)
	bar.value_changed.connect(func(value: float):
		set(field,int(value))
		label.text = title+"  %d%%" % int(value)
		changed.emit())
	rows.add_child(bar)

func check(title: String, field: String) -> void:
	var button := CheckBox.new()
	button.text = title
	button.button_pressed = get(field)
	button.toggled.connect(func(value: bool):
		set(field,value)
		changed.emit())
	rows.add_child(button)

func open() -> void:
	for child in rows.get_children():
		rows.remove_child(child)
		child.queue_free()
	caption("SETTINGS").add_theme_font_size_override("font_size",24)
	var preset := OptionButton.new()
	for title in ["Low","Medium","High"]:
		preset.add_item("Graphics · "+title)
	preset.select(quality)
	preset.item_selected.connect(func(index: int):
		quality = index
		changed.emit())
	rows.add_child(preset)
	slider("Mouse sensitivity","sensitivity",25,200)
	slider("Master volume","volume",0,100)
	check("Automatically follow the car","follow_car")
	check("Invert vertical mouse movement","invert")
	check("Reduce cinematic motion and speed zoom","reduced_motion")
	var back := Button.new()
	back.text = "Back"
	back.pressed.connect(close)
	rows.add_child(back)
	show()
	preset.grab_focus()

func close() -> void:
	if not persist():
		push_warning("Settings could not be saved for the next session.")
	hide()
	closed.emit()
