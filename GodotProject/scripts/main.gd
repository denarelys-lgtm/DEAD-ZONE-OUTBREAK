extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
const ZombieScript = preload("res://scripts/zombie.gd")
const HudScript = preload("res://scripts/hud.gd")

func _ready() -> void:
	_build_world()
	var player = CharacterBody3D.new()
	player.name = "Player"
	player.set_script(PlayerScript)
	player.position = Vector3(0, 1, 5)
	player.add_to_group("player")
	add_child(player)

	var hud = CanvasLayer.new()
	hud.name = "HUD"
	hud.set_script(HudScript)
	add_child(hud)

	for i in range(5):
		var zombie = CharacterBody3D.new()
		zombie.name = "Zombie_%d" % i
		zombie.set_script(ZombieScript)
		zombie.position = Vector3(-8.0 + float(i) * 4.0, 1, -9.0 - float(i % 2) * 3.0)
		add_child(zombie)

func _build_world() -> void:
	var environment = WorldEnvironment.new()
	var env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.42, 0.46, 0.40)
	env.ambient_light_energy = 0.7
	environment.environment = env
	add_child(environment)

	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -25, 0)
	sun.light_energy = 1.1
	add_child(sun)

	_add_box("Ground", Vector3(0, -0.5, 0), Vector3(36, 1, 36), Color(0.19, 0.23, 0.18))
	for x in [-17.0, 17.0]:
		_add_box("Boundary", Vector3(x, 1, 0), Vector3(1, 2, 36), Color(0.28, 0.29, 0.27))
	for z in [-17.0, 17.0]:
		_add_box("Boundary", Vector3(0, 1, z), Vector3(36, 2, 1), Color(0.28, 0.29, 0.27))
	for i in range(7):
		_add_box("Cover", Vector3(-10 + i * 3.2, 0.65, -2 if i % 2 == 0 else -7), Vector3(2, 1.3, 1.5), Color(0.32, 0.30, 0.25))

func _add_box(node_name: String, at: Vector3, dimensions: Vector3, color: Color) -> void:
	var body = StaticBody3D.new()
	body.name = node_name
	body.position = at
	var mesh = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = dimensions
	mesh.mesh = box
	var material = StandardMaterial3D.new()
	material.albedo_color = color
	mesh.material_override = material
	body.add_child(mesh)
	var collision = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
