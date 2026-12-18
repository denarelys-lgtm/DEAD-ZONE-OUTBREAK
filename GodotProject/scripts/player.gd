extends CharacterBody3D

@export var speed: float = 5.5
@export var gravity: float = 18.0
@export var health: int = 100
var attack_cooldown := 0.0
var camera_yaw := 0.0
var camera_pitch := -0.22
var look_touch := -1
var last_look_position := Vector2.ZERO
var camera_pivot: Node3D

func _ready() -> void:
	var capsule = CapsuleMesh.new()
	capsule.radius = 0.38
	capsule.height = 1.7
	var visual = MeshInstance3D.new()
	visual.mesh = capsule
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.22, 0.48, 0.28)
	visual.material_override = mat
	visual.position.y = 0.85
	add_child(visual)
	var collision = CollisionShape3D.new()
	var shape = CapsuleShape3D.new()
	shape.radius = 0.38
	shape.height = 1.7
	collision.shape = shape
	collision.position.y = 0.85
	add_child(collision)

	camera_pivot = Node3D.new()
	camera_pivot.position.y = 1.45
	add_child(camera_pivot)
	var arm = SpringArm3D.new()
	arm.spring_length = 5.0
	camera_pivot.add_child(arm)
	var camera = Camera3D.new()
	camera.current = true
	camera.position = Vector3(0, 0, 0.2)
	arm.add_child(camera)

func _physics_process(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	var input_dir := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	)
	var joystick = get_tree().get_first_node_in_group("virtual_joystick")
	if joystick and joystick.has_method("get_value"):
		var touch_value: Vector2 = joystick.get_value()
		if touch_value.length() > 0.1:
			input_dir = touch_value
	var direction = Vector3(input_dir.x, 0, input_dir.y).rotated(Vector3.UP, camera_yaw).normalized()
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0
	move_and_slide()
	rotation.y = camera_yaw
	camera_pivot.rotation.x = camera_pitch
	if Input.is_action_just_pressed("attack"):
		attack()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and event.position.x > get_viewport().get_visible_rect().size.x * 0.42:
			look_touch = event.index
			last_look_position = event.position
		elif not event.pressed and event.index == look_touch:
			look_touch = -1
	elif event is InputEventScreenDrag and event.index == look_touch:
		var delta = event.position - last_look_position
		last_look_position = event.position
		camera_yaw -= delta.x * 0.006
		camera_pitch = clampf(camera_pitch - delta.y * 0.004, -0.85, 0.25)
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		camera_yaw -= event.relative.x * 0.004
		camera_pitch = clampf(camera_pitch - event.relative.y * 0.004, -0.85, 0.25)

func attack() -> void:
	if attack_cooldown > 0:
		return
	attack_cooldown = 0.55
	for zombie in get_tree().get_nodes_in_group("zombies"):
		if global_position.distance_to(zombie.global_position) <= 2.4:
			zombie.take_damage(1)

func receive_damage(amount: int) -> void:
	health = maxi(0, health - amount)
	if health == 0:
		set_physics_process(false)
