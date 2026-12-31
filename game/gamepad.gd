extends RefCounted

const NORMAL = {
	JOY_BUTTON_A:KEY_E, JOY_BUTTON_Y:KEY_F, JOY_BUTTON_X:KEY_Q,
	JOY_BUTTON_B:KEY_C, JOY_BUTTON_LEFT_SHOULDER:KEY_Y,
	JOY_BUTTON_RIGHT_SHOULDER:KEY_G, JOY_BUTTON_DPAD_LEFT:KEY_1,
	JOY_BUTTON_DPAD_RIGHT:KEY_2, JOY_BUTTON_DPAD_UP:KEY_H,
	JOY_BUTTON_DPAD_DOWN:KEY_K
}
const EXTRA = {
	JOY_BUTTON_A:KEY_V, JOY_BUTTON_Y:KEY_B, JOY_BUTTON_X:KEY_I,
	JOY_BUTTON_B:KEY_J, JOY_BUTTON_LEFT_SHOULDER:KEY_L,
	JOY_BUTTON_RIGHT_SHOULDER:KEY_T, JOY_BUTTON_DPAD_LEFT:KEY_O,
	JOY_BUTTON_DPAD_RIGHT:KEY_N, JOY_BUTTON_DPAD_UP:KEY_P,
	JOY_BUTTON_DPAD_DOWN:KEY_U, JOY_BUTTON_LEFT_STICK:KEY_F3,
	JOY_BUTTON_RIGHT_STICK:KEY_F4
}

static func command(button: int, extra: bool, driving: bool, cinematic: bool) -> Key:
	if extra:
		return EXTRA.get(button,KEY_NONE)
	if cinematic and button == JOY_BUTTON_B:
		return KEY_ENTER
	if driving:
		if button == JOY_BUTTON_X:
			return KEY_Z
		if button == JOY_BUTTON_B:
			return KEY_NONE
	return NORMAL.get(button,KEY_NONE)

static func stick(raw: Vector2) -> Vector2:
	var magnitude := raw.length()
	if magnitude <= 0.18:
		return Vector2.ZERO
	return raw.normalized()*minf(1.0,(magnitude-0.18)/0.82)

static func trigger(raw: float) -> float:
	return clampf((raw-0.06)/0.94,0.0,1.0)

var device := -1
var movement := Vector2.ZERO
var look := Vector2.ZERO
var throttle := 0.0

func held(button: JoyButton) -> bool:
	return device >= 0 and Input.is_joy_button_pressed(device,button)

func poll() -> void:
	if device < 0:
		movement = Vector2.ZERO
		look = Vector2.ZERO
		throttle = 0.0
		return
	movement = stick(Vector2(Input.get_joy_axis(device,JOY_AXIS_LEFT_X),Input.get_joy_axis(device,JOY_AXIS_LEFT_Y)))
	look = stick(Vector2(Input.get_joy_axis(device,JOY_AXIS_RIGHT_X),Input.get_joy_axis(device,JOY_AXIS_RIGHT_Y)))
	throttle = trigger(Input.get_joy_axis(device,JOY_AXIS_TRIGGER_RIGHT))-trigger(Input.get_joy_axis(device,JOY_AXIS_TRIGGER_LEFT))

func hints(driving: bool, decision: bool) -> String:
	if held(JOY_BUTTON_BACK):
		return "A venue · Y trade · X sponsor · B kit · LB evidence · RB forecast\nD-pad  ← property   → route   ↑ buy   ↓ upgrade · LS paint · RS outfit"
	if decision:
		return "D-pad ← first choice · → second choice · B dismiss"
	if driving:
		return "RT drive · LT reverse · B brake · Y exit · X camera · RS rear view\nA interact · LB switch year · Hold Back for more"
	return "A interact · Y car · X strike · B block · LS sprint · RB talk · LB switch year\nD-pad ↑ heal · ↓ job · Hold Back for more"
