extends SceneTree
const LanDiscovery = preload("res://game/lan_discovery.gd")
const Matchmaker = preload("res://game/matchmaker_client.gd")

func _initialize() -> void:
	var code := LanDiscovery.make_room_code()
	assert(code.length() == 6)
	var pkt := LanDiscovery.encode_beacon(code, "Test Room", 27845)
	var decoded := LanDiscovery.decode_beacon(pkt, "192.168.1.42", 10.0)
	assert(decoded.code == code and decoded.ip == "192.168.1.42" and decoded.port == 27845)
	var wrong_ver := LanDiscovery.encode_beacon(code, "Old", 27845, "0.74")
	assert(LanDiscovery.decode_beacon(wrong_ver, "192.168.1.42", 10.0).is_empty())
	assert(LanDiscovery.decode_beacon(pkt, "not-an-ip", 10.0).is_empty())
	var client = Matchmaker.new()
	client.configure("http://evil.example.com")
	assert(not client.is_configured())
	client.configure("https://lobby.example.com")
	assert(client.is_configured())
	client.configure("http://127.0.0.1:8787")
	assert(client.is_configured())
	var clean := Matchmaker.sanitize_rooms({"rooms": [
		{"code": "ABC123", "name": "Valid", "host": "192.168.1.5", "port": 27845, "version": "1.0.0"},
		{"code": "BAD", "name": "Short", "host": "192.168.1.5", "port": 27845}
	]})
	assert(clean.size() == 1 and clean[0].code == "ABC123")
	client.free()
	print("LAN discovery and matchmaker client validation passed")
	quit()
