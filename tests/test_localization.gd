extends SceneTree
const Locale = preload("res://game/localization.gd")

func _initialize() -> void:
	assert(Locale.normalize_code("hi") == "hi")
	assert(Locale.normalize_code("gu") == "gu")
	assert(Locale.normalize_code("zz") == "en")
	for key in Locale.STRINGS["en"].keys():
		assert(not Locale.text("en", key).is_empty())
		assert(not Locale.text("hi", key).is_empty())
		assert(not Locale.text("gu", key).is_empty())
	assert(Locale.text("hi", "new_game") != Locale.text("en", "new_game"))
	assert(Locale.text("gu", "new_game") != Locale.text("en", "new_game"))
	assert(Locale.text("en", "missing_key") == "missing_key")
	assert(Locale.district_key(Vector3(70, 0, 0)) == "district_east")
	assert(Locale.district_key(Vector3(0, 0, -70)) == "district_north")
	print("Localization EN/HI/GU coverage and fallback passed")
	quit()
