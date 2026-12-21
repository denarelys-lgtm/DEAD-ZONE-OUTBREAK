extends RefCounted
## Smooth procedural placeholder character meshes. Final photoreal characters should be supplied as rigged GLB assets.

static func _material(color: Color, roughness: float = 0.88, metallic: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic = metallic
	m.metallic_specular = 0.42
	m.cull_mode = BaseMaterial3D.CULL_BACK
	return m

static func _mesh(parent: Node3D, shape: PrimitiveMesh, at: Vector3, material: Material, size: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.mesh = shape
	item.position = at
	item.scale = size
	item.material_override = material
	parent.add_child(item)
	return item

static func _box(parent: Node3D, dims: Vector3, at: Vector3, material: Material) -> MeshInstance3D:
	var shape := BoxMesh.new()
	shape.size = dims
	return _mesh(parent, shape, at, material)

static func _sphere(parent: Node3D, radius: float, at: Vector3, material: Material, height: float = -1.0) -> MeshInstance3D:
	var shape := SphereMesh.new()
	shape.radius = radius
	shape.height = height if height > 0.0 else radius * 2.0
	shape.radial_segments = 28
	shape.rings = 18
	return _mesh(parent, shape, at, material)

static func _cylinder(parent: Node3D, radius: float, height: float, at: Vector3, material: Material) -> MeshInstance3D:
	var shape := CylinderMesh.new()
	shape.top_radius = radius * 0.82
	shape.bottom_radius = radius
	shape.height = height
	shape.radial_segments = 24
	return _mesh(parent, shape, at, material)

static func build_survivor() -> Node3D:
	var root := Node3D.new()
	var jacket := _material(Color(0.12, 0.20, 0.18))
	var vest := _material(Color(0.42, 0.30, 0.16))
	var dark := _material(Color(0.055, 0.07, 0.065))
	var skin := _material(Color(0.63, 0.43, 0.31))
	var metal := _material(Color(0.22, 0.25, 0.23), 0.42, 0.55)
	var cloth := _material(Color(0.18, 0.22, 0.19))
	# Torso, tactical vest and neck.
	_box(root, Vector3(0.66, 0.78, 0.36), Vector3(0, 1.20, 0), jacket)
	_box(root, Vector3(0.70, 0.48, 0.39), Vector3(0, 1.25, -0.015), vest)
	_box(root, Vector3(0.12, 0.42, 0.08), Vector3(0, 1.25, -0.22), dark)
	_cylinder(root, 0.105, 0.18, Vector3(0, 1.68, 0), skin)
	_sphere(root, 0.235, Vector3(0, 1.91, 0), skin)
	# Face mask and helmet.
	_box(root, Vector3(0.30, 0.14, 0.24), Vector3(0, 1.83, -0.17), dark)
	_sphere(root, 0.255, Vector3(0, 2.045, 0.015), dark, 0.20)
	_box(root, Vector3(0.52, 0.055, 0.30), Vector3(0, 2.00, -0.015), metal)
	# Shoulder armour and arms.
	for side in [-1.0, 1.0]:
		_sphere(root, 0.17, Vector3(side * 0.39, 1.48, 0), vest)
		var arm := _cylinder(root, 0.115, 0.57, Vector3(side * 0.47, 1.12, 0), jacket)
		arm.rotation.z = side * -0.12
		_cylinder(root, 0.105, 0.22, Vector3(side * 0.49, 0.79, -0.015), skin)
		_box(root, Vector3(0.19, 0.12, 0.20), Vector3(side * 0.49, 0.68, -0.02), dark)
		_box(root, Vector3(0.13, 0.16, 0.10), Vector3(side * 0.19, 1.26, -0.215), metal)
	# Belt, pouches and backpack.
	_box(root, Vector3(0.68, 0.13, 0.40), Vector3(0, 0.79, 0), dark)
	for side in [-1.0, 1.0]:
		_box(root, Vector3(0.16, 0.19, 0.12), Vector3(side * 0.24, 0.79, -0.24), vest)
	_box(root, Vector3(0.42, 0.54, 0.20), Vector3(0, 1.23, 0.27), dark)
	# Trousers, knee pads and boots.
	for side in [-1.0, 1.0]:
		_box(root, Vector3(0.27, 0.57, 0.30), Vector3(side * 0.18, 0.43, 0), cloth)
		_box(root, Vector3(0.28, 0.18, 0.32), Vector3(side * 0.18, 0.34, -0.035), dark)
		_box(root, Vector3(0.30, 0.20, 0.43), Vector3(side * 0.18, 0.11, -0.055), dark)
		_box(root, Vector3(0.31, 0.055, 0.44), Vector3(side * 0.18, 0.035, -0.055), metal)
	return root

static func build_zombie(variant: int = 0) -> Node3D:
	var root := Node3D.new()
	var skin_colors := [Color(0.30, 0.39, 0.27), Color(0.39, 0.34, 0.25), Color(0.25, 0.35, 0.34)]
	var shirt_colors := [Color(0.22, 0.12, 0.10), Color(0.18, 0.22, 0.18), Color(0.20, 0.17, 0.24)]
	var skin := _material(skin_colors[variant % skin_colors.size()])
	var shirt := _material(shirt_colors[variant % shirt_colors.size()])
	var torn := _material(Color(0.10, 0.12, 0.10))
	var bone := _material(Color(0.62, 0.58, 0.43))
	var blood := _material(Color(0.24, 0.025, 0.018))
	var eyes := _material(Color(0.95, 0.08, 0.025), 0.25, 0.15)
	# Uneven torso and hunched shoulders.
	var torso := _sphere(root, 0.39, Vector3(0, 1.12, 0), shirt, 0.88)
	torso.scale = Vector3(1.0, 1.12, 0.68)
	_sphere(root, 0.22, Vector3(-0.23, 1.49, 0), shirt)
	_sphere(root, 0.22, Vector3(0.23, 1.48, 0), shirt)
	_cylinder(root, 0.12, 0.20, Vector3(0, 1.59, 0), skin)
	_sphere(root, 0.235, Vector3(0, 1.78, -0.015), skin, 0.42)
	# Ragged jaw and glowing infected eyes.
	_box(root, Vector3(0.27, 0.12, 0.22), Vector3(0, 1.64, -0.16), bone)
	for side in [-1.0, 1.0]:
		_sphere(root, 0.035, Vector3(side * 0.09, 1.82, -0.207), eyes)
		_box(root, Vector3(0.09, 0.035, 0.10), Vector3(side * 0.105, 1.91, -0.18), blood)
	# Arms hang at different angles, making the silhouette less mannequin-like.
	for side in [-1.0, 1.0]:
		var upper := _cylinder(root, 0.125, 0.54, Vector3(side * 0.43, 1.12, -0.02), skin)
		upper.rotation.z = side * 0.32 + (0.12 if variant % 2 == 0 else -0.08)
		var fore := _cylinder(root, 0.095, 0.48, Vector3(side * 0.56, 0.72, -0.11), skin)
		fore.rotation.z = side * -0.12
		_sphere(root, 0.12, Vector3(side * 0.59, 0.45, -0.15), skin)
		_box(root, Vector3(0.16, 0.18, 0.10), Vector3(side * 0.31, 1.30, -0.18), torn)
	# Torn shirt strips, exposed ribs and stained patches.
	_box(root, Vector3(0.12, 0.35, 0.06), Vector3(-0.10, 1.12, -0.255), torn)
	for i in range(3):
		_box(root, Vector3(0.23, 0.035, 0.035), Vector3(0.12, 1.05 - i * 0.09, -0.265), bone)
	_box(root, Vector3(0.13, 0.18, 0.045), Vector3(-0.20, 0.99, -0.26), blood)
	# Narrow, mismatched legs and heavy feet.
	for side in [-1.0, 1.0]:
		_box(root, Vector3(0.22, 0.48, 0.24), Vector3(side * 0.17, 0.43, 0), skin)
		_box(root, Vector3(0.25, 0.20, 0.32), Vector3(side * 0.17, 0.12, -0.07), torn)
		_box(root, Vector3(0.09, 0.22, 0.08), Vector3(side * 0.17, 0.47, -0.14), shirt)
	return root
