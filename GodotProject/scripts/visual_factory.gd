extends RefCounted
## Mobile-friendly, smooth third-person character art.
## Geometry is built from overlapping anatomical forms rather than primitive capsule mannequins.
## Replaceable by rigged GLB assets later without changing the gameplay scripts.

static func _mat(color: Color, roughness: float = 0.82, metallic: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic = metallic
	m.metallic_specular = 0.5 if metallic > 0.0 else 0.25
	return m

static func _ellipsoid(parent: Node3D, at: Vector3, size: Vector3, material: Material, segments: int = 24) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radial_segments = segments
	mesh.rings = maxi(12, int(segments * 0.65))
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.position = at
	item.scale = size
	item.material_override = material
	parent.add_child(item)
	return item

static func _box(parent: Node3D, at: Vector3, size: Vector3, material: Material, bevel_hint: bool = false) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.position = at
	item.material_override = material
	parent.add_child(item)
	return item

static func _segment(parent: Node3D, a: Vector3, b: Vector3, radius: float, material: Material, radial: int = 16) -> MeshInstance3D:
	var delta := b - a
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius * 0.82
	mesh.bottom_radius = radius
	mesh.height = delta.length()
	mesh.radial_segments = radial
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.position = (a + b) * 0.5
	item.look_at(item.position + delta.normalized(), Vector3.UP)
	item.rotate_object_local(Vector3.RIGHT, PI * 0.5)
	item.material_override = material
	parent.add_child(item)
	return item

static func _cylinder(parent: Node3D, at: Vector3, radius: float, height: float, material: Material, radial: int = 20) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius * 0.92
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = radial
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.position = at
	item.material_override = material
	parent.add_child(item)
	return item

static func _weapon(parent: Node3D, metal: Material, polymer: Material) -> void:
	var gun := Node3D.new()
	gun.name = "Carbine"
	gun.position = Vector3(0.30, 1.30, -0.43)
	gun.rotation_degrees = Vector3(-5, -7, -5)
	parent.add_child(gun)
	_box(gun, Vector3(0, 0, 0), Vector3(0.15, 0.14, 0.72), polymer)
	_box(gun, Vector3(0, 0.015, -0.29), Vector3(0.095, 0.095, 0.50), metal)
	_box(gun, Vector3(0, -0.12, 0.12), Vector3(0.12, 0.25, 0.16), polymer)
	_box(gun, Vector3(0, 0.12, 0.02), Vector3(0.07, 0.07, 0.20), metal)
	_box(gun, Vector3(0, 0.15, -0.32), Vector3(0.055, 0.08, 0.12), polymer)
	_segment(gun, Vector3(0, 0, -0.48), Vector3(0, 0, -0.67), 0.025, metal, 12)
	_box(gun, Vector3(0, -0.19, -0.02), Vector3(0.11, 0.23, 0.12), polymer)
	_box(gun, Vector3(0, 0.055, 0.25), Vector3(0.13, 0.10, 0.27), polymer)

static func _load_cc0_character(keywords: Array[String], height: float = 1.75) -> Node3D:
	# En el APK no existe el .glb suelto, solo su versión importada: hay que usar load().
	var folder := "res://assets/characters/quaternius/"
	for keyword in keywords:
		var path := folder + keyword + ".glb"
		if not ResourceLoader.exists(path):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var model := scene.instantiate() as Node3D
		var bounds: Array[float] = [INF, -INF]
		_measure(model, Transform3D.IDENTITY, bounds, true)
		if bounds[0] >= bounds[1]:
			bounds = [INF, -INF]
			_measure(model, Transform3D.IDENTITY, bounds, false)
		if bounds[1] > bounds[0]:
			var factor := height / (bounds[1] - bounds[0])
			model.scale *= factor
			model.position.y = -bounds[0] * factor
		model.rotation.y += PI # glTF mira a +Z; el juego avanza hacia -Z
		_loop_animations(model)
		var root := Node3D.new()
		root.name = "CC0_Animated_Character"
		root.add_child(model)
		return root
	push_warning("Sin modelo descargado, usando figura básica: " + str(keywords))
	return null

static func _measure(node: Node, parent: Transform3D, bounds: Array[float], bones: bool) -> void:
	var current := parent
	if node is Node3D:
		current = parent * (node as Node3D).transform
	var points: Array[Vector3] = []
	if bones and node is Skeleton3D:
		for i in node.get_bone_count():
			points.append(node.get_bone_global_rest(i).origin)
	elif not bones and node is MeshInstance3D and node.mesh != null:
		for i in 8:
			points.append(node.get_aabb().get_endpoint(i))
	for point in points:
		var y := (current * point).y
		bounds[0] = minf(bounds[0], y)
		bounds[1] = maxf(bounds[1], y)
	for child in node.get_children():
		_measure(child, current, bounds, bones)

static func _loop_animations(model: Node) -> void:
	var player := _find_animation_player(model)
	if player == null:
		return
	for animation_name in player.get_animation_list():
		var lowered := String(animation_name).to_lower()
		for word in ["idle", "walk", "run"]:
			if lowered.contains(word):
				player.get_animation(animation_name).loop_mode = Animation.LOOP_LINEAR

static func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node
	for child in node.get_children():
		var found := _find_animation_player(child)
		if found != null:
			return found
	return null

static func play_animation(character: Node3D, requested: Array[String]) -> void:
	if not is_instance_valid(character):
		return
	var player := _find_animation_player(character)
	if player == null:
		return
	var names := player.get_animation_list()
	for wanted in requested:
		for animation_name in names:
			if animation_name.to_lower().contains(wanted):
				if player.current_animation != animation_name:
					player.play(animation_name)
				return
	if not names.is_empty() and player.current_animation.is_empty():
		player.play(names[0])

static func build_survivor() -> Node3D:
	var imported := _load_cc0_character(["soldier", "survivor", "player", "character", "sam", "matt", "shaun"])
	if imported != null:
		play_animation(imported, ["idle", "stand"])
		return imported
	var root := Node3D.new()
	var jacket := _mat(Color(0.105, 0.16, 0.145), 0.94)
	var jacket_light := _mat(Color(0.16, 0.22, 0.19), 0.91)
	var vest := _mat(Color(0.29, 0.25, 0.17), 0.92)
	var webbing := _mat(Color(0.075, 0.09, 0.075), 0.9)
	var pants := _mat(Color(0.12, 0.15, 0.135), 0.96)
	var skin := _mat(Color(0.48, 0.32, 0.23), 0.88)
	var glove := _mat(Color(0.07, 0.085, 0.075), 0.88)
	var boot := _mat(Color(0.055, 0.06, 0.055), 0.72)
	var metal := _mat(Color(0.12, 0.14, 0.13), 0.36, 0.72)
	var lens := _mat(Color(0.025, 0.07, 0.065), 0.2, 0.35)

	# Torso: layered cloth, chest rig and a shaped shoulder line.
	_ellipsoid(root, Vector3(0, 1.19, 0), Vector3(0.36, 0.48, 0.22), jacket)
	_ellipsoid(root, Vector3(0, 1.43, 0), Vector3(0.39, 0.23, 0.225), jacket_light)
	_ellipsoid(root, Vector3(0, 1.25, -0.135), Vector3(0.32, 0.36, 0.12), vest)
	_box(root, Vector3(0, 1.34, -0.238), Vector3(0.48, 0.075, 0.035), webbing)
	_box(root, Vector3(0, 1.12, -0.24), Vector3(0.46, 0.07, 0.04), webbing)
	_cylinder(root, Vector3(0, 1.66, 0), 0.095, 0.16, skin)
	# Head, ears, nose, jaw and helmet.
	_ellipsoid(root, Vector3(0, 1.91, -0.005), Vector3(0.19, 0.245, 0.18), skin)
	_ellipsoid(root, Vector3(0, 1.82, -0.11), Vector3(0.15, 0.095, 0.12), skin)
	_ellipsoid(root, Vector3(0, 1.91, -0.17), Vector3(0.035, 0.045, 0.035), skin, 16)
	_ellipsoid(root, Vector3(-0.195, 1.92, 0), Vector3(0.035, 0.065, 0.045), skin, 16)
	_ellipsoid(root, Vector3(0.195, 1.92, 0), Vector3(0.035, 0.065, 0.045), skin, 16)
	_ellipsoid(root, Vector3(0, 2.105, 0.015), Vector3(0.205, 0.115, 0.20), webbing)
	_box(root, Vector3(0, 2.035, -0.08), Vector3(0.42, 0.035, 0.28), metal)
	_box(root, Vector3(0, 1.85, -0.18), Vector3(0.25, 0.075, 0.035), glove)
	# Eye lenses and helmet headset.
	for side in [-1.0, 1.0]:
		_ellipsoid(root, Vector3(side * 0.075, 1.95, -0.167), Vector3(0.035, 0.022, 0.012), lens, 12)
		_box(root, Vector3(side * 0.205, 1.89, -0.015), Vector3(0.035, 0.12, 0.10), metal)
	# Arms with elbows and gloves.
	for side in [-1.0, 1.0]:
		_ellipsoid(root, Vector3(side * 0.39, 1.48, 0), Vector3(0.17, 0.18, 0.18), jacket_light)
		_segment(root, Vector3(side * 0.40, 1.43, 0), Vector3(side * 0.48, 1.12, -0.06), 0.105, jacket)
		_ellipsoid(root, Vector3(side * 0.48, 1.11, -0.06), Vector3(0.105, 0.11, 0.105), jacket_light)
		_segment(root, Vector3(side * 0.48, 1.08, -0.06), Vector3(side * 0.37, 0.84, -0.28), 0.082, jacket)
		_ellipsoid(root, Vector3(side * 0.37, 0.81, -0.29), Vector3(0.085, 0.105, 0.075), glove)
	# Belt and modular pouches.
	_box(root, Vector3(0, 0.79, 0), Vector3(0.61, 0.12, 0.34), webbing)
	for side in [-1.0, 1.0]:
		_box(root, Vector3(side * 0.22, 0.78, -0.19), Vector3(0.13, 0.17, 0.09), vest)
		_box(root, Vector3(side * 0.22, 0.78, -0.242), Vector3(0.10, 0.025, 0.015), metal)
	# Backpack silhouette.
	_ellipsoid(root, Vector3(0, 1.23, 0.20), Vector3(0.29, 0.39, 0.16), webbing)
	_box(root, Vector3(0, 1.16, 0.335), Vector3(0.28, 0.20, 0.07), vest)
	# Trousers, articulated knees, knee pads and boots.
	for side in [-1.0, 1.0]:
		_ellipsoid(root, Vector3(side * 0.17, 0.68, 0), Vector3(0.17, 0.23, 0.19), pants)
		_segment(root, Vector3(side * 0.17, 0.65, 0), Vector3(side * 0.18, 0.30, -0.015), 0.115, pants)
		_ellipsoid(root, Vector3(side * 0.18, 0.34, -0.10), Vector3(0.12, 0.12, 0.055), webbing)
		_segment(root, Vector3(side * 0.18, 0.29, -0.015), Vector3(side * 0.18, 0.12, -0.04), 0.105, pants)
		_ellipsoid(root, Vector3(side * 0.18, 0.095, -0.12), Vector3(0.13, 0.085, 0.22), boot)
		_box(root, Vector3(side * 0.18, 0.035, -0.12), Vector3(0.25, 0.045, 0.39), glove)
	_weapon(root, metal, webbing)
	return root

static func build_zombie(variant: int = 0) -> Node3D:
	var imported := _load_cc0_character(["zombie", "infected", "enemy"])
	if imported != null:
		play_animation(imported, ["idle", "walk"])
		return imported
	var root := Node3D.new()
	var skins := [Color(0.25, 0.36, 0.25), Color(0.40, 0.32, 0.24), Color(0.22, 0.34, 0.35)]
	var shirts := [Color(0.19, 0.095, 0.075), Color(0.12, 0.16, 0.13), Color(0.15, 0.12, 0.19)]
	var skin := _mat(skins[variant % 3], 0.94)
	var skin_dark := _mat(skins[variant % 3].darkened(0.32), 0.96)
	var shirt := _mat(shirts[variant % 3], 0.98)
	var torn := _mat(Color(0.075, 0.065, 0.055), 0.96)
	var bone := _mat(Color(0.62, 0.55, 0.40), 0.82)
	var wound := _mat(Color(0.19, 0.018, 0.012), 0.6)
	var eyes := _mat(Color(0.85, 0.035, 0.012), 0.22, 0.2)
	var pants := _mat(Color(0.10, 0.105, 0.09), 0.98)

	# Crooked torso and neck.
	_ellipsoid(root, Vector3(0, 1.10, 0), Vector3(0.35, 0.43, 0.23), shirt)
	_ellipsoid(root, Vector3(-0.04, 1.43, 0.01), Vector3(0.39, 0.22, 0.22), shirt)
	_ellipsoid(root, Vector3(0.02, 1.55, 0), Vector3(0.12, 0.17, 0.12), skin)
	# Asymmetric skull, cheekbones, jaw and exposed teeth.
	_ellipsoid(root, Vector3(0.025, 1.79, -0.025), Vector3(0.205, 0.235, 0.18), skin)
	_ellipsoid(root, Vector3(0.03, 1.66, -0.10), Vector3(0.16, 0.11, 0.12), skin_dark)
	_ellipsoid(root, Vector3(-0.11, 1.75, -0.16), Vector3(0.085, 0.08, 0.055), skin_dark)
	_ellipsoid(root, Vector3(0.13, 1.75, -0.15), Vector3(0.07, 0.065, 0.05), skin)
	_box(root, Vector3(0.03, 1.66, -0.205), Vector3(0.19, 0.045, 0.025), bone)
	for side in [-1.0, 1.0]:
		_ellipsoid(root, Vector3(side * 0.078, 1.84, -0.19), Vector3(0.035, 0.025, 0.018), eyes, 12)
		_ellipsoid(root, Vector3(side * 0.078, 1.875, -0.17), Vector3(0.055, 0.025, 0.025), wound, 12)
	# Uneven hanging arms with shoulder, elbow and wrist forms.
	for side in [-1.0, 1.0]:
		_ellipsoid(root, Vector3(side * 0.36, 1.43, 0), Vector3(0.19, 0.19, 0.19), shirt)
		var elbow := Vector3(side * (0.53 if side > 0 else 0.48), 0.93, -0.08)
		var wrist := Vector3(side * (0.62 if side > 0 else 0.52), 0.52, -0.20)
		_segment(root, Vector3(side * 0.39, 1.36, 0), elbow, 0.115, skin)
		_ellipsoid(root, elbow, Vector3(0.11, 0.12, 0.11), skin_dark)
		_segment(root, elbow, wrist, 0.085, skin)
		_ellipsoid(root, wrist, Vector3(0.09, 0.13, 0.07), skin)
		for finger in range(3):
			_segment(root, wrist + Vector3((finger - 1) * 0.045, -0.04, -0.015), wrist + Vector3((finger - 1) * 0.07, -0.17, -0.055), 0.022, skin, 10)
	# Torn shirt and visible rib/wound detail.
	_box(root, Vector3(-0.12, 1.15, -0.205), Vector3(0.13, 0.36, 0.035), torn)
	for rib in range(3):
		_segment(root, Vector3(-0.04, 1.22 - rib * 0.095, -0.225), Vector3(0.18, 1.18 - rib * 0.095, -0.225), 0.018, bone, 10)
	_ellipsoid(root, Vector3(0.18, 1.02, -0.21), Vector3(0.075, 0.11, 0.025), wound, 16)
	_ellipsoid(root, Vector3(-0.22, 1.34, -0.12), Vector3(0.055, 0.09, 0.035), wound, 16)
	# Lopsided trousers and feet.
	for side in [-1.0, 1.0]:
		_ellipsoid(root, Vector3(side * 0.16, 0.69, 0), Vector3(0.15, 0.22, 0.17), pants)
		_segment(root, Vector3(side * 0.16, 0.63, 0), Vector3(side * 0.18, 0.30, -0.02), 0.095, pants)
		_ellipsoid(root, Vector3(side * 0.18, 0.31, -0.02), Vector3(0.10, 0.11, 0.11), skin_dark)
		_segment(root, Vector3(side * 0.18, 0.28, -0.02), Vector3(side * 0.20, 0.10, -0.06), 0.085, skin)
		_ellipsoid(root, Vector3(side * 0.20, 0.075, -0.13), Vector3(0.12, 0.075, 0.18), torn)
	return root
