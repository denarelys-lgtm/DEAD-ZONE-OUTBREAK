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

func _ready() -> void:
	health = max_health
	visual = VisualFactory.build_survivor()
	visual.position.y = -0.02
	add_child(visual)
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
	var direction := Vector3(input_dir.x, 0, input_dir.y).rotated(Vector3.UP, camera_yaw).normalized()
	var move_speed := speed
	if Input.is_key_pressed(KEY_SHIFT):
		move_speed *= sprint_multiplier
	velocity.x = direction.x * move_speed
	velocity.z = direction.z * move_speed
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0
	move_and_slide()
	rotation.y = camera_yaw
	if direction.length_squared() > 0.02:
		VisualFactory.play_animation(visual, ["run", "sprint", "walk"] if move_speed > speed else ["walk", "run"])
		walk_phase += delta * (11.0 if move_speed > speed else 8.0)
		visual.rotation.z = sin(walk_phase) * 0.025
		visual.position.y = -0.02 + absf(sin(walk_phase * 2.0)) * 0.035
	else:
		VisualFactory.play_animation(visual, ["idle", "stand"])
		visual.rotation.z = move_toward(visual.rotation.z, 0.0, delta * 0.12)
		visual.position.y = move_toward(visual.position.y, -0.02, delta * 0.08)
	camera_pivot.rotation.x = camera_pitch
	if Input.is_action_just_pressed("attack"):
		attack()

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
	attack_cooldown = 0.55
	var hit_count := 0
	for zombie in get_tree().get_nodes_in_group("zombies"):
		if is_instance_valid(zombie) and global_position.distance_to(zombie.global_position) <= 2.4:
			zombie.take_damage(1)
			hit_count += 1
	if hit_count > 0:
		var game := get_tree().current_scene
		if game.has_node("HUD"):
			game.get_node("HUD").show_message("IMPACTO x%d" % hit_count, 0.6)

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
