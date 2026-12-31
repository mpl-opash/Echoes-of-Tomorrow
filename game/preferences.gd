extends PanelContainer

signal closed
signal changed
const Locale = preload("res://game/localization.gd")

var path := "user://preferences.cfg"
var quality := 0
var sensitivity := 100
var volume := 80
var follow_car := true
var invert := false
var reduced_motion := false
var language := "en"
var matchmaker_url := ""
var rows: VBoxContainer

func _ready() -> void:
	hide()
	set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	offset_left = -245
	offset_right = 245
	offset_top = -255
	offset_bottom = 255
	var style := StyleBoxFlat.new()
	style.bg_color = Color("0d1824")
	style.border_color = Color("63dcc6")
	style.border_width_top = 3
	style.set_corner_radius_all(10)
	add_theme_stylebox_override("panel", style)
	var margin := MarginContainer.new()
	for side in ["left","right","top","bottom"]:
		margin.add_theme_constant_override("margin_"+side,20)
	add_child(margin)
	rows = VBoxContainer.new()
	margin.add_child(rows)
	rows.add_theme_constant_override("separation",8)
	load_values()

func load_values() -> void:
	var config := ConfigFile.new()
	if config.load(path) != OK:
		return
	for key in ["quality","sensitivity","volume","follow_car","invert","reduced_motion","language","matchmaker_url"]:
		var value = config.get_value("settings",key,get(key))
		if typeof(value) == typeof(get(key)):
			set(key,value)
	quality = clampi(quality,0,3)
	sensitivity = clampi(sensitivity,25,200)
	volume = clampi(volume,0,100)
	language = Locale.normalize_code(language)

func persist() -> bool:
	var config := ConfigFile.new()
	for key in ["quality","sensitivity","volume","follow_car","invert","reduced_motion","language","matchmaker_url"]:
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
	caption(Locale.text(language, "settings_title")).add_theme_font_size_override("font_size",24)
	var preset := OptionButton.new()
	for title in ["Low","Medium","High","Ultra"]:
		preset.add_item(Locale.text(language, "graphics") + " · " + title)
	preset.select(quality)
	preset.item_selected.connect(func(index: int):
		quality = index
		changed.emit())
	rows.add_child(preset)
	slider(Locale.text(language, "sensitivity"),"sensitivity",25,200)
	slider(Locale.text(language, "volume"),"volume",0,100)
	check(Locale.text(language, "follow_car"),"follow_car")
	check(Locale.text(language, "invert"),"invert")
	check(Locale.text(language, "reduced_motion"),"reduced_motion")
	var lang_pick := OptionButton.new()
	for i in Locale.CODES.size():
		lang_pick.add_item(Locale.text(language, "language") + " · " + Locale.NAMES[i])
	lang_pick.select(maxi(0, Locale.CODES.find(language)))
	lang_pick.item_selected.connect(func(index: int):
		language = Locale.CODES[index]
		changed.emit()
		open())
	rows.add_child(lang_pick)
	var back := Button.new()
	back.text = Locale.text(language, "back")
	back.pressed.connect(close)
	rows.add_child(back)
	Locale.apply_theme_font(self, language)
	show()
	preset.grab_focus()

func close() -> void:
	if not persist():
		push_warning("Settings could not be saved for the next session.")
	hide()
	closed.emit()
