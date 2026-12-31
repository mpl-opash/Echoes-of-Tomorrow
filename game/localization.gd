extends RefCounted

const CODES := ["en", "hi", "gu"]
const NAMES := ["English", "हिन्दी (Hindi)", "ગુજરાતી (Gujarati)"]

const STRINGS := {
	"en": {
		"title_sub": "NOVA MERIDIAN • 2045   |   v1.0",
		"tagline": "Every choice creates a future. Every future remembers you.",
		"new_game": "New game",
		"continue": "Continue saved game",
		"restore_cp": "Restore checkpoint",
		"settings": "Settings",
		"quit": "Quit",
		"quit_game": "Quit game",
		"resume": "Resume",
		"journal": "Field journal",
		"recover": "Recover player and car",
		"save": "Save progress",
		"load": "Load progress",
		"host_coop": "Host co-op",
		"join_pilot": "Join as pilot",
		"find_lan": "Scan LAN",
		"match_online": "Online lobby",
		"settings_title": "SETTINGS",
		"graphics": "Graphics",
		"language": "Language",
		"sensitivity": "Mouse sensitivity",
		"volume": "Master volume",
		"follow_car": "Automatically follow the car",
		"invert": "Invert vertical mouse movement",
		"reduced_motion": "Reduce cinematic motion and speed zoom",
		"back": "Back",
		"on_foot": "On foot",
		"driving": "Driving",
		"wanted": "Wanted",
		"clear": "Clear",
		"district_central": "Central Meridian",
		"district_east": "East Industrial",
		"district_west": "West Residential",
		"district_north": "North Park",
		"district_south": "South Market",
		"year_echo": "FUTURE ECHO",
		"interact_hint": "E interact · F vehicle",
		"controls_bar": "Tab journal · ` phone · F1 controls · X EMP · O properties · G talk",
		"phone_title": "MERIDIAN OS",
		"phone_messages": "Msgs",
		"phone_contacts": "Contacts",
		"phone_bank": "Bank",
		"phone_tools": "Tools",
		"phone_toggle_year": "Toggle Year",
		"phone_refuel": "Refuel Car",
		"obj_0": "Meet Arjun at the garage",
		"obj_1": "Collect the missing identity record",
		"obj_2": "Deliver the record to Maya",
		"obj_3": "Return to Arjun · T compare · 1 or 2 decide",
		"obj_4": "Visit the district and press E to see its future",
		"obj_5": "The Awakening complete — follow chapter markers · Y future view",
		"fuel": "Fuel"
	},
	"hi": {
		"title_sub": "नोवा मेरिडियन • 2045   |   v1.0",
		"tagline": "हर फैसला एक भविष्य बनाता है। हर भविष्य आपको याद रखता है।",
		"new_game": "नया खेल",
		"continue": "सहेजा खेल जारी रखें",
		"restore_cp": "चेकपॉइंट बहाल करें",
		"settings": "सेटिंग्स",
		"quit": "बाहर निकलें",
		"quit_game": "खेल बंद करें",
		"resume": "जारी रखें",
		"journal": "फ़ील्ड जर्नल",
		"recover": "खिलाड़ी और कार वापस लाएं",
		"save": "प्रगति सहेजें",
		"load": "प्रगति लोड करें",
		"host_coop": "को-ऑप होस्ट करें",
		"join_pilot": "पायलट के रूप में जुड़ें",
		"find_lan": "LAN खोजें",
		"match_online": "ऑनलाइन लॉबी",
		"settings_title": "सेटिंग्स",
		"graphics": "ग्राफ़िक्स",
		"language": "भाषा",
		"sensitivity": "माउस संवेदनशीलता",
		"volume": "मास्टर वॉल्यूम",
		"follow_car": "कार के पीछे ऑटो कैमरा",
		"invert": "वर्टिकल माउस उलटें",
		"reduced_motion": "सिनेमैटिक मोशन कम करें",
		"back": "वापस",
		"on_foot": "पैदल",
		"driving": "ड्राइविंग",
		"wanted": "वांटेड",
		"clear": "सुरक्षित",
		"district_central": "सेंट्रल मेरिडियन",
		"district_east": "पूर्व औद्योगिक",
		"district_west": "पश्चिम आवासीय",
		"district_north": "उत्तर पार्क",
		"district_south": "दक्षिण बाज़ार",
		"year_echo": "भविष्य की गूँज",
		"interact_hint": "E बात/जाँच · F वाहन",
		"controls_bar": "Tab जर्नल · ` फ़ोन · F1 नियंत्रण · X EMP · O संपत्ति · G संवाद",
		"phone_title": "मेरिडियन OS",
		"phone_messages": "संदेश",
		"phone_contacts": "संपर्क",
		"phone_bank": "बैंक",
		"phone_tools": "टूल्स",
		"phone_toggle_year": "वर्ष बदलें",
		"phone_refuel": "ईंधन भरें",
		"obj_0": "गैरेज में अर्जुन से मिलें",
		"obj_1": "गायब पहचान रिकॉर्ड प्राप्त करें",
		"obj_2": "माया को रिकॉर्ड सौंपें",
		"obj_3": "अर्जुन के पास लौटें · T तुलना · 1 या 2 चुनें",
		"obj_4": "पश्चिम जिले में जाकर भविष्य देखें (E)",
		"obj_5": "जागृति पूरी — अध्याय मार्कर का पालन करें · Y भविष्य दृश्य",
		"fuel": "ईंधन"
	},
	"gu": {
		"title_sub": "નોવા મેરિડિયન • 2045   |   v1.0",
		"tagline": "દરેક નિર્ણય ભવિષ્ય રચે છે. દરેક ભવિષ્ય તમને યાદ રાખે છે.",
		"new_game": "નવી રમત",
		"continue": "સાચવેલી રમત ચાલુ રાખો",
		"restore_cp": "ચેકપોઇન્ટ પાછું લાવો",
		"settings": "સેટિંગ્સ",
		"quit": "બહાર નીકળો",
		"quit_game": "રમત બંધ કરો",
		"resume": "ચાલુ રાખો",
		"journal": "ફીલ્ડ જર્નલ",
		"recover": "ખેલાડી અને કાર પાછા લાવો",
		"save": "પ્રગતિ સાચવો",
		"load": "પ્રગતિ લોડ કરો",
		"host_coop": "કો-ઓપ હોસ્ટ કરો",
		"join_pilot": "પાયલટ તરીકે જોડાઓ",
		"find_lan": "LAN શોધો",
		"match_online": "ઓનલાઈન લોબી",
		"settings_title": "સેટિંગ્સ",
		"graphics": "ગ્રાફિક્સ",
		"language": "ભાષા",
		"sensitivity": "માઉસ સેન્સિટિવિટી",
		"volume": "માસ્ટર વોલ્યુમ",
		"follow_car": "કારની પાછળ ઓટો કેમેરા",
		"invert": "વર્ટિકલ માઉસ ઉલટાવો",
		"reduced_motion": "સિનેમેટિક મોશન ઘટાડો",
		"back": "પાછા",
		"on_foot": "પગપાળા",
		"driving": "ડ્રાઇવિંગ",
		"wanted": "વોન્ટેડ",
		"clear": "સુરક્ષિત",
		"district_central": "સેન્ટ્રલ મેરિડિયન",
		"district_east": "પૂર્વ ઔદ્યોગિક",
		"district_west": "પશ્ચિમ રહેણાંક",
		"district_north": "ઉત્તર પાર્ક",
		"district_south": "દક્ષિણ બજાર",
		"year_echo": "ભવિષ્યનો પડઘો",
		"interact_hint": "E સંપર્ક · F વાહન",
		"controls_bar": "Tab જર્નલ · ` ફોન · F1 નિયંત્રણો · X EMP · O મિલકત · G વાત",
		"phone_title": "મેરિડિયન OS",
		"phone_messages": "સંદેશા",
		"phone_contacts": "સંપર્કો",
		"phone_bank": "બેંક",
		"phone_tools": "ટૂલ્સ",
		"phone_toggle_year": "વર્ષ બદલો",
		"phone_refuel": "ઇંધણ ભરો",
		"obj_0": "ગેરેજમાં અર્જુનને મળો",
		"obj_1": "ગુમ ઓળખ રેકોર્ડ મેળવો",
		"obj_2": "માયાને રેકોર્ડ પહોંચાડો",
		"obj_3": "અર્જુન પાસે પાછા જાઓ · T સરખાવો · 1 અથવા 2 પસંદ કરો",
		"obj_4": "પશ્ચિમ વિસ્તારમાં જઈ ભવિષ્ય જુઓ (E)",
		"obj_5": "જાગૃતિ પૂર્ણ — પ્રકરણ માર્કર અનુસરો · Y ભવિષ્ય દૃશ્ય",
		"fuel": "ઇંધણ"
	}
}

static var cached_indic_font: FontFile

static func normalize_code(code: String) -> String:
	return code if STRINGS.has(code) else "en"

static func text(lang: String, key: String) -> String:
	var code := normalize_code(lang)
	var table: Dictionary = STRINGS[code]
	if table.has(key):
		return str(table[key])
	return str(STRINGS["en"].get(key, key))

static func district_key(pos: Vector3) -> String:
	if pos.x > 60: return "district_east"
	if pos.x < -60: return "district_west"
	if pos.z < -60: return "district_north"
	if pos.z > 60: return "district_south"
	return "district_central"

static func load_indic_font() -> Font:
	if cached_indic_font != null:
		return cached_indic_font
	for candidate in ["C:/Windows/Fonts/Nirmala.ttf", "C:/Windows/Fonts/mangal.ttf", "/usr/share/fonts/truetype/noto/NotoSansDevanagari-Regular.ttf"]:
		if FileAccess.file_exists(candidate):
			var font := FontFile.new()
			if font.load_dynamic_font(candidate) == OK:
				cached_indic_font = font
				return cached_indic_font
	return null

static func apply_theme_font(root_node: Node, lang: String) -> void:
	if not (root_node is Control):
		return
	var ctrl := root_node as Control
	var indic := load_indic_font() if normalize_code(lang) in ["hi", "gu"] else null
	if indic != null:
		ctrl.add_theme_font_override("font", indic)
	elif ctrl.has_theme_font_override("font"):
		ctrl.remove_theme_font_override("font")
	for child in ctrl.find_children("*", "Control", true, false):
		if indic != null:
			child.add_theme_font_override("font", indic)
		elif child.has_theme_font_override("font"):
			child.remove_theme_font_override("font")
