extends Node

# Zero-config UDP broadcast discovery for trusted LAN rooms.
const DISCOVERY_PORT := 27846
const GAME_VERSION := "1.0.0"

var broadcaster: PacketPeerUDP
var listener: PacketPeerUDP
var advertising := false
var room_code := ""
var room_name := "Nova Meridian"
var game_port := 27845
var beacon_timer := 0.0
var rooms: Dictionary = {}

static func make_room_code() -> String:
	const ALPHABET := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
	var crypto := Crypto.new()
	var bytes := crypto.generate_random_bytes(6)
	var code := ""
	for b in bytes:
		code += ALPHABET[b % ALPHABET.length()]
	return code

func start_host_beacon(code: String, title: String = "Nova Meridian", port: int = 27845) -> Error:
	stop()
	broadcaster = PacketPeerUDP.new()
	broadcaster.set_broadcast_enabled(true)
	var err := broadcaster.set_dest_address("255.255.255.255", DISCOVERY_PORT)
	if err != OK:
		broadcaster.close()
		broadcaster = null
		return err
	room_code = code.to_upper()
	room_name = title.left(32)
	game_port = port
	advertising = true
	beacon_timer = 0.0
	return OK

func start_scan() -> Error:
	stop()
	listener = PacketPeerUDP.new()
	var err := listener.bind(DISCOVERY_PORT, "0.0.0.0")
	if err != OK:
		listener.close()
		listener = null
		return err
	rooms.clear()
	return OK

func stop() -> void:
	advertising = false
	if broadcaster != null:
		broadcaster.close()
		broadcaster = null
	if listener != null:
		listener.close()
		listener = null

static func encode_beacon(code: String, title: String, port: int, version: String = GAME_VERSION) -> PackedByteArray:
	return JSON.stringify({
		"game": "echoes_of_tomorrow",
		"version": version,
		"code": code.to_upper(),
		"name": title.left(32),
		"port": port
	}).to_utf8_buffer()

static func decode_beacon(packet: PackedByteArray, sender_ip: String, now_sec: float) -> Dictionary:
	var parsed = JSON.parse_string(packet.get_string_from_utf8())
	if not parsed is Dictionary:
		return {}
	if parsed.get("game") != "echoes_of_tomorrow" or parsed.get("version") != GAME_VERSION:
		return {}
	var code := str(parsed.get("code", ""))
	if code.length() != 6 or not sender_ip.is_valid_ip_address():
		return {}
	return {
		"code": code,
		"name": str(parsed.get("name", "Room")).left(32),
		"ip": sender_ip,
		"port": clampi(int(parsed.get("port", 27845)), 1024, 65535),
		"seen": now_sec
	}

func _process(delta: float) -> void:
	if advertising and broadcaster != null:
		beacon_timer -= delta
		if beacon_timer <= 0.0:
			beacon_timer = 1.0
			broadcaster.put_packet(encode_beacon(room_code, room_name, game_port))
	if listener != null:
		var now := Time.get_ticks_msec() / 1000.0
		while listener.get_available_packet_count() > 0:
			var pkt := listener.get_packet()
			var ip := listener.get_packet_ip()
			var entry := decode_beacon(pkt, ip, now)
			if not entry.is_empty():
				rooms[entry.code] = entry
		for key in rooms.keys():
			if now - float(rooms[key].seen) > 5.0:
				rooms.erase(key)

func active_rooms() -> Array:
	return rooms.values()

func _exit_tree() -> void:
	stop()
