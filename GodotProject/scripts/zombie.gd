extends CharacterBody3D

@export var speed: float = 1.7
@export var health: int = 2
var attack_timer := 0.0
var player: Node3D
var is_dead := false

func _ready() -> void:
	add_to_group("zombies")
	var mesh := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.42
	capsule.height = 1.75
	mesh.mesh = capsule
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.38, 0.43, 0.29)
	mesh.material_override = mat
	mesh.position.y = 0.88
	add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.42
	shape.height = 1.75
	collision.shape = shape
	collision.position.y = 0.88
	add_child(collision)
	player = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player")
		return
	attack_timer = maxf(0.0, attack_timer - delta)
	var offset := player.global_position - global_position
	offset.y = 0.0
	if offset.length() > 1.35:
		var direction := offset.normalized()
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
		if direction.length_squared() > 0.001:
			look_at(global_position + direction, Vector3.UP)
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed * 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, speed * 5.0 * delta)
		if attack_timer <= 0.0:
			attack_timer = 1.2
			if player.has_method("receive_damage"):
				player.receive_damage(8)
	if not is_on_floor():
		velocity.y -= 18.0 * delta
	else:
		velocity.y = 0.0
	move_and_slide()

func take_damage(amount: int) -> void:
	if is_dead:
		return
	health -= amount
	if health <= 0:
		is_dead = true
		var game := get_tree().current_scene
		if game.has_method("on_zombie_killed"):
			game.on_zombie_killed()
		queue_free()
