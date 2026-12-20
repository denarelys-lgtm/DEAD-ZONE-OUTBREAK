extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
const ZombieScript = preload("res://scripts/zombie.gd")
const HudScript = preload("res://scripts/hud.gd")

@export var arena_half_size: float = 17.0
var player: CharacterBody3D
var hud: CanvasLayer
var wave: int = 0
var kills: int = 0
var score: int = 0
var zombies_alive: int = 0
var intermission: float = 0.0
var game_over: bool = false

func _ready() -> void:
	_build_world()
	player = CharacterBody3D.new()
	player.name = "Player"
	player.set_script(PlayerScript)
	player.position = Vector3(0, 1, 5)
	player.add_to_group("player")
	add_child(player)

	hud = CanvasLayer.new()
	hud.name = "HUD"
	hud.set_script(HudScript)
	add_child(hud)
	_start_next_wave()

func _process(delta: float) -> void:
	if game_over:
		return
	if zombies_alive <= 0:
		intermission -= delta
		if intermission <= 0.0:
			_start_next_wave()

func _start_next_wave() -> void:
	if game_over:
		return
	wave += 1
	var count := mini(4 + wave * 2, 30)
	for i in range(count):
		_spawn_zombie(i, count)
	if is_instance_valid(hud):
		hud.show_message("OLEADA %d" % wave, 2.0)

func _spawn_zombie(index: int, total: int) -> void:
	var angle := TAU * float(index) / float(maxi(total, 1))
	var distance := randf_range(11.0, 14.5)
	var zombie := CharacterBody3D.new()
	zombie.name = "Zombie_%d_%d" % [wave, index]
	zombie.set_script(ZombieScript)
	zombie.position = Vector3(cos(angle) * distance, 1.0, sin(angle) * distance)
	zombie.speed = 1.55 + minf(float(wave - 1) * 0.12, 1.5)
	zombie.health = 2 + int((wave - 1) / 4)
	add_child(zombie)
	zombies_alive += 1

func on_zombie_killed() -> void:
	zombies_alive = maxi(0, zombies_alive - 1)
	kills += 1
	score += 100
	if zombies_alive == 0 and not game_over:
		intermission = 3.0
		if is_instance_valid(hud):
			hud.show_message("OLEADA COMPLETADA", 2.5)

func on_player_died() -> void:
	if game_over:
		return
	game_over = true
	if is_instance_valid(hud):
		hud.show_game_over(score, wave, kills)

func restart_game() -> void:
	get_tree().reload_current_scene()

func _build_world() -> void:
	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.42, 0.46, 0.40)
	env.ambient_light_energy = 0.7
	environment.environment = env
	add_child(environment)

	var sun := DirectionalLight3D.new()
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
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = at
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = dimensions
	mesh.mesh = box
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	mesh.material_override = material
	body.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
