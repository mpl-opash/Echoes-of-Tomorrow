extends RefCounted

# The first officer pursues, the other two cover opposite sides at range.
static func intercept(index: int, distance: float, direction: Vector3, velocity: Vector3) -> Vector3:
	if distance < 4 or index == 0: return direction
	var lead := Vector3(velocity.x,0,velocity.z).limit_length(5)*.45
	var flank := Vector3(-direction.z,0,direction.x)*(1.8 if index == 1 else -1.8)
	return (direction*distance + lead + flank).normalized()

static func investigate(index: int, memory: float, last: Vector3, home: Vector3, time: float) -> Vector3:
	if memory > 1.6: return last
	if memory > 0:
		var sweep := Vector3.RIGHT.rotated(Vector3.UP,index*TAU/3 + memory*.75)
		return last+sweep*1.8
	# Stagger short beats so the three posts aren't all vacant together.
	var phase := fposmod(time+index*4.0,18.0)
	if phase < 5 or phase > 13: return home
	return home + [Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD][index]*3.0
