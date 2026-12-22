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
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.055, 0.085, 0.095)
	sky_material.sky_horizon_color = Color(0.42, 0.30, 0.22)
	sky_material.ground_bottom_color = Color(0.035, 0.045, 0.04)
	sky_material.ground_horizon_color = Color(0.20, 0.19, 0.15)
	sky.sky_material = sky_material
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.48, 0.48, 0.40)
	env.ambient_light_energy = 0.82
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.ssao_enabled = true
	env.ssao_radius = 1.1
	env.ssao_intensity = 1.15
	env.fog_enabled = true
	env.fog_light_color = Color(0.30, 0.28, 0.23)
	env.fog_density = 0.008
	# Atardecer apocalíptico: sombras frías, sol cálido y brillo.
	env.ambient_light_color = Color(0.32, 0.40, 0.55)
	env.ambient_light_energy = 0.75
	env.tonemap_exposure = 1.1
	env.glow_enabled = true
	env.glow_intensity = 0.6
	env.glow_bloom = 0.08
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.12
	env.adjustment_saturation = 1.15
	env.fog_light_color = Color(0.38, 0.27, 0.24)
	env.fog_density = 0.012
	environment.environment = env
	add_child(environment)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -28, 0)
	sun.light_energy = 1.18
	sun.light_angular_distance = 0.65
	sun.shadow_bias = 0.045
	sun.shadow_normal_bias = 1.1
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 36.0
	sun.light_color = Color(1.0, 0.68, 0.42)
	sun.light_energy = 1.5
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-25, 150, 0)
	rim.light_color = Color(0.4, 0.55, 1.0)
	rim.light_energy = 0.6
	add_child(rim)
	add_child(sun)

	# Main cracked asphalt lot and road markings.
	_add_box("Ground", Vector3(0, -0.5, 0), Vector3(38, 1, 38), Color(0.105, 0.12, 0.115))
	_add_box("RoadStripe", Vector3(0, 0.012, 0), Vector3(0.10, 0.018, 31), Color(0.72, 0.61, 0.34))
	for i in range(12):
		_add_box("LaneMark", Vector3(-0.75, 0.018, -15 + i * 2.7), Vector3(0.07, 0.025, 1.15), Color(0.48, 0.45, 0.35))

	# Concrete perimeter walls and broken-looking corner structures.
	for x in [-18.0, 18.0]:
		_add_box("Boundary", Vector3(x, 1.1, 0), Vector3(0.8, 2.2, 38), Color(0.20, 0.22, 0.20))
	for z in [-18.0, 18.0]:
		_add_box("Boundary", Vector3(0, 1.1, z), Vector3(38, 2.2, 0.8), Color(0.20, 0.22, 0.20))
	_build_ruined_building(Vector3(-12, 0, -12), Vector3(7, 5.2, 6), 0)
	_build_ruined_building(Vector3(12, 0, 12), Vector3(7, 4.2, 6), 1)
	_build_ruined_building(Vector3(12, 0, -12), Vector3(5, 3.8, 5), 2)

	# Cover, abandoned barricades, pallets and scattered debris.
	for i in range(7):
		var x := -10.0 + i * 3.2
		var z := -2.0 if i % 2 == 0 else -7.0
		_add_box("ConcreteCover", Vector3(x, 0.65, z), Vector3(2.0, 1.3, 1.5), Color(0.27, 0.28, 0.25))
	for i in range(18):
		var px := randf_range(-15.5, 15.5)
		var pz := randf_range(-15.5, 15.5)
		if Vector2(px, pz).length() < 5.5:
			continue
		var debris := _add_box("Rubble", Vector3(px, 0.12, pz), Vector3(randf_range(0.25, 0.8), randf_range(0.15, 0.34), randf_range(0.25, 0.75)), Color(0.24, 0.23, 0.20))
		debris.rotation.y = randf_range(0.0, TAU)
	_build_lamp(Vector3(-5, 0, -14))
	_build_lamp(Vector3(7, 0, 14))
	_build_dead_tree(Vector3(-15, 0, 4))
	_build_dead_tree(Vector3(15, 0, -4))
	_build_wrecked_vehicle(Vector3(-10.5, 0, 2.5), -0.42, 0)
	_build_wrecked_vehicle(Vector3(9.0, 0, -5.5), 2.72, 1)
	_build_roadside_details()

func _add_box(node_name: String, at: Vector3, dimensions: Vector3, color: Color) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = at
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = dimensions
	mesh.mesh = box
	var material := _surface_material(node_name, color)
	mesh.material_override = material
	body.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
	return body

func _surface_material(node_name: String, color: Color) -> Material:
	if node_name != "Ground" and node_name != "RuinedWall" and node_name != "Boundary" and node_name != "ConcreteCover":
		var simple := StandardMaterial3D.new()
		simple.albedo_color = color
		simple.roughness = 0.94
		return simple

	var shader_material := ShaderMaterial.new()
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec4 base_color : source_color = vec4(0.12, 0.13, 0.12, 1.0);
uniform float detail_scale = 1.0;
varying vec3 world_position;

float hash31(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}
float noise3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float n000 = hash31(i + vec3(0.0,0.0,0.0));
	float n100 = hash31(i + vec3(1.0,0.0,0.0));
	float n010 = hash31(i + vec3(0.0,1.0,0.0));
	float n110 = hash31(i + vec3(1.0,1.0,0.0));
	float n001 = hash31(i + vec3(0.0,0.0,1.0));
	float n101 = hash31(i + vec3(1.0,0.0,1.0));
	float n011 = hash31(i + vec3(0.0,1.0,1.0));
	float n111 = hash31(i + vec3(1.0,1.0,1.0));
	float a = mix(mix(n000,n100,f.x),mix(n010,n110,f.x),f.y);
	float b = mix(mix(n001,n101,f.x),mix(n011,n111,f.x),f.y);
	return mix(a,b,f.z);
}
void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	float broad = noise3(world_position * 0.22 * detail_scale);
	float stains = noise3(world_position * 1.7 * detail_scale);
	float grain = hash31(floor(world_position * 74.0 * detail_scale));
	float variation = 0.70 + broad * 0.20 + stains * 0.12 + grain * 0.07;
	ALBEDO = base_color.rgb * variation;
	ROUGHNESS = 0.94;
	METALLIC = 0.0;
}
"""
	shader_material.shader = shader
	shader_material.set_shader_parameter("base_color", Color(color.r, color.g, color.b, 1.0))
	shader_material.set_shader_parameter("detail_scale", 1.0 if node_name == "Ground" else 0.7)
	return shader_material

func _build_ruined_building(origin: Vector3, dimensions: Vector3, style: int) -> void:
	var concrete := Color(0.23, 0.24, 0.22) if style != 1 else Color(0.27, 0.22, 0.19)
	var dark := Color(0.055, 0.07, 0.065)
	var w := dimensions.x
	var d := dimensions.z
	var h := dimensions.y
	_add_box("RuinedWall", origin + Vector3(0, h * 0.5, -d * 0.5), Vector3(w, h, 0.32), concrete)
	_add_box("RuinedWall", origin + Vector3(-w * 0.5, h * 0.5, 0), Vector3(0.32, h, d), concrete)
	_add_box("RuinedWall", origin + Vector3(w * 0.5, h * 0.42, d * 0.12), Vector3(0.32, h * 0.84, d * 0.72), concrete)
	_add_box("WindowVoid", origin + Vector3(0.0, h * 0.48, -d * 0.29), Vector3(w * 0.30, h * 0.28, 0.12), dark)
	_add_box("RoofSlab", origin + Vector3(0, h, -d * 0.1), Vector3(w + 0.4, 0.28, d * 0.82), concrete)
	_add_box("Door", origin + Vector3(w * 0.22, 1.0, -d * 0.31), Vector3(1.05, 2.0, 0.10), dark)
	_add_box("BrokenLintel", origin + Vector3(-w * 0.18, h + 0.18, 0), Vector3(w * 0.46, 0.25, d * 0.32), concrete)

func _build_lamp(at: Vector3) -> void:
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.10, 0.12, 0.12)
	metal.metallic = 0.72
	_add_box("LampPost", at + Vector3(0, 2.0, 0), Vector3(0.10, 4.0, 0.10), Color(0.10, 0.12, 0.12))
	_add_box("LampArm", at + Vector3(0.48, 3.85, 0), Vector3(1.0, 0.08, 0.08), Color(0.10, 0.12, 0.12))
	var light := OmniLight3D.new()
	light.position = at + Vector3(0.86, 3.65, 0)
	light.light_color = Color(1.0, 0.55, 0.25)
	light.light_energy = 1.2
	light.omni_range = 7.0
	add_child(light)

func _build_dead_tree(at: Vector3) -> void:
	var trunk := _add_box("DeadTreeTrunk", at + Vector3(0, 1.3, 0), Vector3(0.30, 2.6, 0.30), Color(0.16, 0.13, 0.10))
	trunk.rotation.z = 0.12
	for side in [-1.0, 1.0]:
		var branch := _add_box("DeadBranch", at + Vector3(side * 0.62, 2.1, 0), Vector3(1.35, 0.13, 0.14), Color(0.17, 0.13, 0.10))
		branch.rotation.z = side * -0.55


func _build_wrecked_vehicle(at: Vector3, yaw: float, variant: int) -> void:
	var car := Node3D.new()
	car.name = "WreckedVehicle"
	car.position = at
	car.rotation.y = yaw
	add_child(car)
	var paint_colors := [Color(0.16, 0.20, 0.19), Color(0.24, 0.12, 0.085)]
	var paint := StandardMaterial3D.new()
	paint.albedo_color = paint_colors[variant % 2]
	paint.metallic = 0.62
	paint.roughness = 0.48
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.035, 0.065, 0.065, 0.72)
	glass.metallic = 0.38
	glass.roughness = 0.18
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var rubber := StandardMaterial3D.new()
	rubber.albedo_color = Color(0.025, 0.028, 0.026)
	rubber.roughness = 0.96
	var rust := StandardMaterial3D.new()
	rust.albedo_color = Color(0.22, 0.075, 0.035)
	rust.roughness = 0.92
	# Main chassis and slumped hood/trunk.
	_add_car_box(car, Vector3(0, 0.64, 0), Vector3(2.15, 0.66, 4.25), paint, true)
	_add_car_box(car, Vector3(0, 1.18, 0.25), Vector3(1.72, 0.76, 2.05), paint, false)
	_add_car_box(car, Vector3(0, 1.15, -1.13), Vector3(1.88, 0.20, 1.0), rust, false)
	_add_car_box(car, Vector3(0, 1.13, 1.72), Vector3(1.92, 0.18, 0.75), paint, false)
	# Dark windscreen and side windows.
	_add_car_box(car, Vector3(0, 1.55, -0.48), Vector3(1.60, 0.58, 0.055), glass, false)
	_add_car_box(car, Vector3(-0.88, 1.54, 0.23), Vector3(0.045, 0.52, 1.08), glass, false)
	_add_car_box(car, Vector3(0.88, 1.54, 0.23), Vector3(0.045, 0.52, 1.08), glass, false)
	_add_car_box(car, Vector3(0, 1.54, 1.12), Vector3(1.58, 0.53, 0.05), glass, false)
	# Four tires, wheel hubs, damaged bumpers and lights.
	for side in [-1.0, 1.0]:
		for z in [-1.35, 1.35]:
			var wheel := MeshInstance3D.new()
			var tire := CylinderMesh.new()
			tire.top_radius = 0.39
			tire.bottom_radius = 0.39
			tire.height = 0.22
			tire.radial_segments = 20
			wheel.mesh = tire
			wheel.position = Vector3(side * 1.02, 0.43, z)
			wheel.rotation.z = PI * 0.5
			wheel.material_override = rubber
			car.add_child(wheel)
			var hub := MeshInstance3D.new()
			var hub_mesh := CylinderMesh.new()
			hub_mesh.top_radius = 0.19
			hub_mesh.bottom_radius = 0.19
			hub_mesh.height = 0.235
			hub_mesh.radial_segments = 16
			hub.mesh = hub_mesh
			hub.position = wheel.position
			hub.rotation.z = PI * 0.5
			hub.material_override = rust
			car.add_child(hub)
	_add_car_box(car, Vector3(0, 0.50, -2.13), Vector3(2.22, 0.18, 0.16), rust, false)
	_add_car_box(car, Vector3(0, 0.55, 2.12), Vector3(2.15, 0.17, 0.16), rust, false)
	var headlamp := StandardMaterial3D.new()
	headlamp.albedo_color = Color(0.78, 0.55, 0.25)
	headlamp.emission_enabled = true
	headlamp.emission = Color(0.22, 0.09, 0.025)
	for side in [-1.0, 1.0]:
		_add_car_box(car, Vector3(side * 0.72, 0.91, -2.15), Vector3(0.32, 0.17, 0.035), headlamp, false)
	_add_car_box(car, Vector3(0.50, 1.03, -0.95), Vector3(0.08, 0.035, 0.30), rust, false)

func _add_car_box(parent: Node3D, at: Vector3, dimensions: Vector3, material: Material, collision: bool) -> void:
	if collision:
		var body := StaticBody3D.new()
		body.position = at
		var mesh := MeshInstance3D.new()
		var shape_mesh := BoxMesh.new()
		shape_mesh.size = dimensions
		mesh.mesh = shape_mesh
		mesh.material_override = material
		body.add_child(mesh)
		var collider := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = dimensions
		collider.shape = shape
		body.add_child(collider)
		parent.add_child(body)
	else:
		var mesh := MeshInstance3D.new()
		var shape_mesh := BoxMesh.new()
		shape_mesh.size = dimensions
		mesh.mesh = shape_mesh
		mesh.position = at
		mesh.material_override = material
		parent.add_child(mesh)

func _build_roadside_details() -> void:
	var concrete := StandardMaterial3D.new()
	concrete.albedo_color = Color(0.25, 0.24, 0.20)
	concrete.roughness = 0.98
	var hazard := StandardMaterial3D.new()
	hazard.albedo_color = Color(0.68, 0.34, 0.08)
	hazard.roughness = 0.9
	for i in range(5):
		var barrier := _add_box("RoadBarrier", Vector3(-13.5 + i * 1.2, 0.32, 10.8), Vector3(1.05, 0.64, 0.34), Color(0.25, 0.24, 0.20))
		barrier.rotation.y = 0.08
		var stripe := _add_box("BarrierStripe", Vector3(-13.5 + i * 1.2, 0.43, 10.60), Vector3(0.22, 0.34, 0.025), Color(0.68, 0.34, 0.08))
		stripe.rotation.y = 0.08
	for i in range(10):
		var slab := _add_box("AsphaltDebris", Vector3(randf_range(-16, 16), 0.025, randf_range(-16, 16)), Vector3(randf_range(0.35, 0.85), 0.05, randf_range(0.12, 0.28)), Color(0.16, 0.16, 0.14))
		slab.rotation.y = randf_range(0.0, TAU)
