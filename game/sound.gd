extends Node
# Original synthesized placeholder sounds; no third-party recordings.
var speech := AudioStreamPlayer.new()
var motor: AudioStreamPlayer
var ambient: AudioStreamPlayer
var rain: AudioStreamPlayer
var music: AudioStreamPlayer
var effects: Dictionary = {}
var muted := false
func _ready() -> void:
	add_child(speech)
	ambient = AudioStreamPlayer.new()
	add_child(ambient)
	var loop = preload("res://assets/street.wav").duplicate() as AudioStreamWAV
	loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
	loop.loop_end = int(loop.get_length()*loop.mix_rate)
	ambient.stream = loop
	ambient.volume_db = -18
	if DisplayServer.get_name() != "headless": ambient.play()
	music = AudioStreamPlayer.new()
	add_child(music)
	var score = preload("res://assets/score.wav").duplicate() as AudioStreamWAV
	score.loop_mode = AudioStreamWAV.LOOP_FORWARD
	score.loop_end = int(score.get_length()*score.mix_rate)
	music.stream = score
	music.volume_db = -23
	if DisplayServer.get_name() != "headless": music.play()
	motor = AudioStreamPlayer.new()
	add_child(motor)
	motor.stream = tone(0.5, 80.0, true)
	motor.volume_db = -24
	for item in [["attack",0.12,110.0],["impact",0.25,55.0],["heal",0.3,660.0]]:
		var voice = AudioStreamPlayer.new()
		add_child(voice)
		voice.stream = tone(item[1],item[2],false)
		voice.volume_db = -15
		effects[item[0]] = voice
	var step = AudioStreamPlayer.new()
	add_child(step)
	step.stream = preload("res://assets/step.wav")
	step.volume_db = -12
	effects["step"] = step
	rain = AudioStreamPlayer.new()
	add_child(rain)
	var rain_loop = preload("res://assets/rain.wav").duplicate() as AudioStreamWAV
	rain_loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
	rain_loop.loop_end = int(rain_loop.get_length()*rain_loop.mix_rate)
	rain.stream = rain_loop
	rain.volume_db = -20
func set_rain(active: bool) -> void:
	if DisplayServer.get_name() == "headless": return
	if active and not muted:
		if not rain.playing: rain.play()
	elif rain.playing:
		rain.stop()
func tone(seconds: float, hz: float, looping: bool) -> AudioStreamWAV:
	var stream = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	var count = int(seconds*stream.mix_rate)
	var data = PackedByteArray()
	data.resize(count*2)
	for i in range(count):
		var t = float(i)/stream.mix_rate
		var envelope = 1.0 if looping else sin(PI*float(i)/count)
		var sample = int(10000*envelope*(sin(TAU*hz*t)+0.25*sin(TAU*hz*2*t)))
		data.encode_s16(i*2,sample)
	stream.data = data
	if looping:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_end = count
	return stream
func engine(active: bool, speed: float) -> void:
	if DisplayServer.get_name() == "headless": return
	if not active or muted:
		if motor.playing: motor.stop()
		return
	motor.pitch_scale = clampf(0.7 + absf(speed)/12.0, 0.7, 2.6)
	if not motor.playing: motor.play()
func play_effect(effect: String) -> void:
	if DisplayServer.get_name() == "headless": return
	if not muted and effects.has(effect): effects[effect].play()
func toggle_mute() -> void:
	muted = not muted
	if muted:
		speech.stop()
		ambient.stop()
		music.stop()
		rain.stop()
		motor.stop()
		for voice in effects.values(): voice.stop()
	else:
		ambient.play()
		music.play()

func dialogue(title: String, line: String = "") -> void:
	speech.stop()
	if title.ends_with("ARJUN"):
		speech.stream = preload("res://assets/arjun.wav")
	elif title.ends_with("MAYA"):
		speech.stream = preload("res://assets/maya.wav")
	else:
		speech.stream = null
		var chapters = preload("res://game/campaign.gd").CHAPTERS
		for i in chapters.size():
			if title == chapters[i].title:
				speech.stream = load("res://assets/chapter%d.wav" % i)
				break
		if speech.stream == null:
			var stories = preload("res://game/aftermath.gd").PROJECTS
			var titles := ["The Architect","The Liberator","The Emperor","The Ordinary Life"]
			for i in titles.size():
				var project: Array = stories[titles[i]]
				if title == titles[i]:
					speech.stream = load("res://assets/legacy%d.wav" % i)
					break
				if title == project[1] and line in [project[4],project[5]]:
					speech.stream = load("res://assets/legacy%d.wav" % (4+2*i+int(line == project[5])))
					break
		if speech.stream == null: return
	if not muted and DisplayServer.get_name() != "headless":
		speech.play()
