extends Node

# Optional online lobby client. Leave endpoint empty for offline / LAN-only mode.
signal rooms_updated(rooms: Array)
signal room_created(room: Dictionary)
signal room_joined(room: Dictionary)
signal request_failed(reason: String)

const GAME_VERSION := "1.0.0"

var endpoint := ""
var active_code := ""
var host_token := ""
var http: HTTPRequest

func _ready() -> void:
	http = HTTPRequest.new()
	http.timeout = 6.0
	add_child(http)

func configure(url: String) -> void:
	endpoint = url.strip_edges().trim_suffix("/")

func is_configured() -> bool:
	return endpoint.begins_with("https://") or endpoint.begins_with("http://127.0.0.1") or endpoint.begins_with("http://localhost")

func _send(method: int, path: String, payload: Dictionary = {}, headers: PackedStringArray = PackedStringArray()) -> Error:
	if not is_configured():
		request_failed.emit("Matchmaker URL not configured (use https:// or localhost).")
		return ERR_UNCONFIGURED
	var req_headers := headers.duplicate()
	req_headers.append("Content-Type: application/json")
	var body := JSON.stringify(payload) if not payload.is_empty() else ""
	if http.get_http_client_status() != HTTPClient.STATUS_DISCONNECTED:
		http.cancel_request()
	return http.request(endpoint + path, req_headers, method, body)

static func sanitize_rooms(data: Variant) -> Array:
	if not data is Dictionary or not data.get("rooms") is Array:
		return []
	var out := []
	for item in data.rooms:
		if not item is Dictionary:
			continue
		var code := str(item.get("code", ""))
		var host := str(item.get("host", ""))
		if code.length() != 6 or host.is_empty():
			continue
		out.append({
			"code": code,
			"name": str(item.get("name", "Room")).left(32),
			"host": host,
			"port": clampi(int(item.get("port", 27845)), 1024, 65535),
			"version": str(item.get("version", ""))
		})
	return out

func list_rooms() -> Error:
	var handler := func(_result: int, code: int, _headers: PackedStringArray, body: PackedByteArray):
		if code != 200:
			request_failed.emit("Lobby list failed (HTTP %d)" % code)
			return
		var parsed = JSON.parse_string(body.get_string_from_utf8())
		rooms_updated.emit(sanitize_rooms(parsed))
	for conn in http.request_completed.get_connections():
		http.request_completed.disconnect(conn.callable)
	http.request_completed.connect(handler, CONNECT_ONE_SHOT)
	return _send(HTTPClient.METHOD_GET, "/rooms?version=" + GAME_VERSION.uri_encode())

func register_room(title: String, host_ip: String, port: int = 27845) -> Error:
	var handler := func(_result: int, code: int, _headers: PackedStringArray, body: PackedByteArray):
		if code != 201 and code != 200:
			request_failed.emit("Room creation failed (HTTP %d)" % code)
			return
		var parsed = JSON.parse_string(body.get_string_from_utf8())
		if parsed is Dictionary and parsed.has("code") and parsed.has("token"):
			active_code = str(parsed.code)
			host_token = str(parsed.token)
			room_created.emit(parsed)
		else:
			request_failed.emit("Invalid lobby response.")
	for conn in http.request_completed.get_connections():
		http.request_completed.disconnect(conn.callable)
	http.request_completed.connect(handler, CONNECT_ONE_SHOT)
	return _send(HTTPClient.METHOD_POST, "/rooms", {
		"name": title.left(32),
		"host": host_ip,
		"port": port,
		"version": GAME_VERSION
	})

func join_room(code: String) -> Error:
	var clean := code.strip_edges().to_upper()
	if clean.length() != 6:
		request_failed.emit("Room code must be 6 characters.")
		return ERR_INVALID_PARAMETER
	var handler := func(_result: int, status: int, _headers: PackedStringArray, body: PackedByteArray):
		if status != 200:
			request_failed.emit("Room join failed (HTTP %d)" % status)
			return
		var parsed = JSON.parse_string(body.get_string_from_utf8())
		if parsed is Dictionary and parsed.has("host"):
			room_joined.emit(parsed)
		else:
			request_failed.emit("Invalid join response.")
	for conn in http.request_completed.get_connections():
		http.request_completed.disconnect(conn.callable)
	http.request_completed.connect(handler, CONNECT_ONE_SHOT)
	return _send(HTTPClient.METHOD_POST, "/rooms/" + clean.uri_encode() + "/join", {
		"version": GAME_VERSION
	})

func close_room() -> Error:
	if active_code.is_empty() or host_token.is_empty():
		return ERR_DOES_NOT_EXIST
	var headers := PackedStringArray(["X-Host-Token: " + host_token])
	var code := active_code
	active_code = ""
	host_token = ""
	return _send(HTTPClient.METHOD_DELETE, "/rooms/" + code.uri_encode(), {}, headers)
