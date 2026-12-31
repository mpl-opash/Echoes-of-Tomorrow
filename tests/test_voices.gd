extends SceneTree
const VoiceCurve = preload("res://game/voice_curve.gd")

func _initialize() -> void:
	var expected := [
		"res://assets/arjun.wav",
		"res://assets/maya.wav",
		"res://assets/voices/open_record.wav",
		"res://assets/voices/open_choice.wav",
		"res://assets/voices/open_future.wav",
		"res://assets/voices/chapter6.wav",
		"res://assets/voices/legacy_new_civ.wav",
		"res://assets/voices/legacy_collapse.wav",
		"res://assets/voices/legacy_forgotten.wav",
		"res://assets/voices/venue_clinic.wav",
		"res://assets/voices/venue_archive.wav",
		"res://assets/voices/venue_cafe.wav",
		"res://assets/voices/job_manifest_start.wav",
		"res://assets/voices/job_manifest_scan.wav",
		"res://assets/voices/job_complete.wav",
		"res://assets/voices/police_cleared.wav"
	]
	for op in ["roll","ledger","battery","shipment","voice","signature","clinic","relay","key_west","key_east","letter","reply","monument","beacon"]:
		expected.append("res://assets/voices/op_%s.wav" % op)
	for path in expected:
		assert(ResourceLoader.exists(path), "Missing voice asset: " + path)
		var stream = load(path)
		assert(stream is AudioStream and stream.get_length() > 0.2, "Bad voice stream: " + path)
		assert(VoiceCurve.ENVELOPE.has(path) and VoiceCurve.ENVELOPE[path].size() > 5, "Missing envelope: " + path)
	print("All %d voice clips and lip-sync envelopes passed" % expected.size())
	quit()
