extends CharacterBody3D

const VisualFactory = preload("res://scripts/visual_factory.gd")
@export var speed: float = 1.7
@export var health: int = 2
var attack_timer := 0.0
var player: Node3D
var is_dead := false
var visual: Node3D
var stagger := 0.0
var walk_phase := 0.0
var variant := 0

func _ready() -> void:
	add_to_group("zombies")
	variant = randi_range(0, 2)
	visual = VisualFactory.build_zombie(variant)
	add_child(visual)
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.34
	shape.height = 1.75
	collision.shape = shape
	collision.position.y = 0.88
	add_child(collision)
	# Cada zombi se mueve a su propio ritmo.
	var animator := visual.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if animator:
		animator.speed_scale = randf_range(0.85, 1.3)
	player = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player")
		return
	attack_timer = maxf(0.0, attack_timer - delta)
	stagger = maxf(0.0, stagger - delta)
	var offset := player.global_position - global_position
	offset.y = 0.0
	if offset.length() > 1.35:
		var direction := offset.normalized()
		var current_speed := speed * (0.38 if stagger > 0.0 else 1.0)
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
		if direction.length_squared() > 0.001:
			VisualFactory.play_animation(visual, ["walk", "run", "move"])
			look_at(global_position + direction, Vector3.UP)
			walk_phase += delta * (5.0 + speed)
			visual.rotation.z = sin(walk_phase) * 0.045
			visual.position.y = absf(sin(walk_phase * 2.0)) * 0.025
	else:
		VisualFactory.play_animation(visual, ["attack", "idle", "stand"])
		velocity.x = move_toward(velocity.x, 0.0, speed * 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, speed * 5.0 * delta)
		visual.rotation.z = move_toward(visual.rotation.z, 0.0, delta * 0.1)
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
	stagger = 0.32
	visual.rotation.z = randf_range(-0.14, 0.14)
	if health <= 0:
		is_dead = true
		var game := get_tree().current_scene
		if game.has_method("on_zombie_killed"):
			game.on_zombie_killed()
		queue_free()
