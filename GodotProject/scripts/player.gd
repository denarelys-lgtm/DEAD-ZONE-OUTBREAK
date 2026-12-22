extends CharacterBody3D

const VisualFactory = preload("res://scripts/visual_factory.gd")
@export var speed: float = 5.5
@export var sprint_multiplier: float = 1.45
@export var gravity: float = 18.0
@export var max_health: int = 100
var health: int = 100
var attack_cooldown := 0.0
var damage_cooldown := 0.0
var camera_yaw := 0.0
var camera_pitch := -0.22
var look_touch := -1
var last_look_position := Vector2.ZERO
var camera_pivot: Node3D
var visual: Node3D
var dead := false
var walk_phase := 0.0
var firing := false
var shoot_time := 0.0
var body: Node3D
var muzzle: Node3D
var flash: OmniLight3D
var flash_ball: MeshInstance3D

func _ready() -> void:
	health = max_health
	visual = VisualFactory.build_survivor()
	visual.position.y = -0.02
	body = Node3D.new()
	add_child(body)
	body.add_child(visual)
	if visual.name == "CC0_Animated_Character":
		VisualFactory._weapon(body, VisualFactory._mat(Color(0.25, 0.27, 0.3), 0.35, 0.8), VisualFactory._mat(Color(0.07, 0.07, 0.07)))
	muzzle = Node3D.new()
	muzzle.position = Vector3(0.22, 1.26, -1.15)
	body.add_child(muzzle)
	flash = OmniLight3D.new()
	flash.light_color = Color(1.0, 0.65, 0.2)
	flash.light_energy = 4.0
	flash.omni_range = 6.0
	flash.visible = false
	muzzle.add_child(flash)
	flash_ball = _glow_mesh(Vector3(0.16, 0.16, 0.34))
	flash_ball.visible = false
	muzzle.add_child(flash_ball)
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.34
	shape.height = 1.75
	collision.shape = shape
	collision.position.y = 0.88
	add_child(collision)

	camera_pivot = Node3D.new()
	camera_pivot.position.y = 1.48
	add_child(camera_pivot)
	var arm := SpringArm3D.new()
	arm.spring_length = 4.2
	arm.margin = 0.2
	camera_pivot.add_child(arm)
	var camera := Camera3D.new()
	camera.current = true
	camera.position = Vector3(0, 0, 0.2)
	camera.fov = 72.0
	arm.add_child(camera)

func _physics_process(delta: float) -> void:
	if dead:
		return
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	damage_cooldown = maxf(0.0, damage_cooldown - delta)
	var input_dir := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	)
	var joystick := get_tree().get_first_node_in_group("virtual_joystick")
	if joystick and joystick.has_method("get_value"):
		var touch_value: Vector2 = joystick.get_value()
		if touch_value.length() > 0.1:
			input_dir = touch_value
	input_dir = input_dir.limit_length(1.0)
	var direction := Vector3(input_dir.x, 0, input_dir.y).rotated(Vector3.UP, camera_yaw)
	var strength := direction.length()
	var sprinting := Input.is_key_pressed(KEY_SHIFT) or strength > 0.92
	var move_speed := speed * (sprint_multiplier if sprinting else 1.0)
	# Aceleración y frenado suaves.
	velocity.x = move_toward(velocity.x, direction.x * move_speed, 32.0 * delta)
	velocity.z = move_toward(velocity.z, direction.z * move_speed, 32.0 * delta)
	velocity.y = velocity.y - gravity * delta if not is_on_floor() else 0.0
	move_and_slide()
	rotation.y = camera_yaw
	if firing or Input.is_action_pressed("attack"):
		attack()
	shoot_time = maxf(0.0, shoot_time - delta)
	flash.visible = shoot_time > 0.2
	flash_ball.visible = flash.visible
	# El cuerpo gira hacia donde corre; al disparar mira al frente.
	var target_angle := body.rotation.y
	if shoot_time > 0.0:
		target_angle = 0.0
	elif strength > 0.1:
		target_angle = atan2(-direction.x, -direction.z) - camera_yaw
	var turn := angle_difference(body.rotation.y, target_angle)
	body.rotation.y += turn * minf(1.0, 14.0 * delta)
	body.rotation.z = lerpf(body.rotation.z, clampf(turn * 0.12, -0.15, 0.15), 8.0 * delta)
	body.rotation.x = lerpf(body.rotation.x, -0.12 if sprinting and strength > 0.1 else 0.0, 8.0 * delta)
	body.position.z = lerpf(body.position.z, 0.0, 18.0 * delta)
	if strength > 0.1:
		VisualFactory.play_animation(visual, ["run_shoot", "run_gun", "run"] if shoot_time > 0.0 else ["run", "walk"])
		walk_phase += delta * (13.0 if sprinting else 10.0)
		visual.rotation.z = sin(walk_phase) * 0.04
		visual.position.y = -0.02 + absf(sin(walk_phase)) * 0.06
	else:
		VisualFactory.play_animation(visual, ["idle_shoot", "idle_gun", "idle"] if shoot_time > 0.0 else ["idle", "stand"])
		walk_phase += delta * 2.0
		visual.rotation.z = lerpf(visual.rotation.z, 0.0, 8.0 * delta)
		visual.position.y = -0.02 + sin(walk_phase) * 0.012
	camera_pivot.rotation.x = camera_pitch

func _unhandled_input(event: InputEvent) -> void:
	if dead:
		return
	if event is InputEventScreenTouch:
		if event.pressed and event.position.x > get_viewport().get_visible_rect().size.x * 0.42:
			look_touch = event.index
			last_look_position = event.position
		elif not event.pressed and event.index == look_touch:
			look_touch = -1
	elif event is InputEventScreenDrag and event.index == look_touch:
		var drag: Vector2 = event.position - last_look_position
		last_look_position = event.position
		camera_yaw -= drag.x * 0.006
		camera_pitch = clampf(camera_pitch - drag.y * 0.004, -0.85, 0.25)
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		camera_yaw -= event.relative.x * 0.004
		camera_pitch = clampf(camera_pitch - event.relative.y * 0.004, -0.85, 0.25)

func attack() -> void:
	if dead or attack_cooldown > 0.0:
		return
	attack_cooldown = 0.22
	shoot_time = 0.28
	body.rotation.y = 0.0
	body.position.z = 0.09 # retroceso
	# Apunta solo al zombi más cercano que tengas delante.
	var forward := -global_transform.basis.z
	var target: Node3D = null
	var best := 22.0
	for zombie in get_tree().get_nodes_in_group("zombies"):
		var offset: Vector3 = zombie.global_position - global_position
		var distance := offset.length()
		if distance < best and (distance < 2.4 or forward.angle_to(offset) < 0.6):
			best = distance
			target = zombie
	var start := muzzle.global_position
	var end := start + forward * 22.0
	if target:
		end = target.global_position + Vector3.UP * 1.1
		target.take_damage(1)
	_tracer(start, end)

func _glow_mesh(size: Vector3) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(1.0, 0.8, 0.3)
	material.emission_enabled = true
	material.emission = Color(1.0, 0.6, 0.15)
	material.emission_energy_multiplier = 4.0
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.material_override = material
	return item

func _tracer(start: Vector3, end: Vector3) -> void:
	var line := _glow_mesh(Vector3(0.035, 0.035, start.distance_to(end)))
	get_tree().current_scene.add_child(line)
	line.look_at_from_position((start + end) * 0.5, end, Vector3.UP)
	get_tree().create_timer(0.06).timeout.connect(line.queue_free)

func receive_damage(amount: int) -> void:
	if dead or damage_cooldown > 0.0:
		return
	damage_cooldown = 0.35
	health = maxi(0, health - amount)
	if health <= 0:
		dead = true
		velocity = Vector3.ZERO
		set_physics_process(false)
		var game := get_tree().current_scene
		if game.has_method("on_player_died"):
			game.on_player_died()
