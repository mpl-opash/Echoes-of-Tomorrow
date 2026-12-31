extends RefCounted

# One draw batch per finish, shared across all four edges of the city.
static func build(parent: Node3D) -> void:
	var batches := {}
	var rng := RandomNumberGenerator.new()
	rng.seed = 2045
	for side in range(4):
		var turn := Basis(Vector3.UP,side * PI / 2.0)
		for i in range(-6,7):
			var h := rng.randf_range(14,51)
			var p := Vector3(i*17,0,-rng.randf_range(115,129))
			add(batches,"5c6974",turn,p+Vector3.UP*h/2,Vector3(14,h,14))
			add(batches,"454e58",turn,p+Vector3.UP*(h+1),Vector3(8,2,9))
			for floor_id in range(1,int(h/3)):
				var tint := "829eab" if floor_id % 5 else "42576a"
				add(batches,tint,turn,p+Vector3(0,floor_id*3,7.03),Vector3(13,1.5,0.08))
	for x in [-40,0,40]:
		for z in [-40,0,40]:
			for side in range(4):
				var turn := Basis(Vector3.UP,side * PI / 2.0)
				for stripe in range(-4,5):
					var point := Vector3(x,0,z)+turn*Vector3(stripe*0.9,0.048,6)
					add(batches,"d4d1bc",Basis.IDENTITY,point,Vector3(0.44,0.008,1.8) if side%2 == 0 else Vector3(1.8,0.008,0.44))
		for along in range(-96,97,8):
			if along % 40 != 0:
				add(batches,"d8c68c",Basis.IDENTITY,Vector3(along,0.042,x),Vector3(3,0.008,0.15))
	for tint in batches:
		var instances := MultiMesh.new()
		instances.transform_format = MultiMesh.TRANSFORM_3D
		instances.mesh = BoxMesh.new()
		instances.instance_count = batches[tint].size()
		for i in range(instances.instance_count):
			instances.set_instance_transform(i,batches[tint][i])
		var node := MultiMeshInstance3D.new()
		node.multimesh = instances
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var finish := StandardMaterial3D.new()
		finish.albedo_color = Color(tint)
		node.material_override = finish
		parent.add_child(node)

static func add(batches: Dictionary, tint: String, turn: Basis, p: Vector3, size: Vector3) -> void:
	if not batches.has(tint):
		batches[tint] = []
	batches[tint].append(Transform3D(turn * Basis.from_scale(size),turn*p))
