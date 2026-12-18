extends CanvasLayer

var health_label: Label
var joystick: Control
var player: Node

func _ready() -> void:
	var root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root)

	health_label = Label.new()
	health_label.position = Vector2(28, 22)
	health_label.add_theme_font_size_override("font_size", 28)
	health_label.text = "SALUD: 100"
	root.add_child(health_label)

	joystick = Control.new()
	joystick.set_script(load("res://scripts/virtual_joystick.gd"))
	joystick.position = Vector2(36, -190)
	joystick.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	joystick.size = Vector2(190, 190)
	root.add_child(joystick)

	var attack_button = Button.new()
	attack_button.text = "ATACAR"
	attack_button.position = Vector2(-170, -145)
	attack_button.size = Vector2(132, 88)
	attack_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	attack_button.add_theme_font_size_override("font_size", 22)
	attack_button.pressed.connect(_on_attack_pressed)
	root.add_child(attack_button)

	player = get_tree().get_first_node_in_group("player")

func _process(_delta: float) -> void:
	if is_instance_valid(player):
		health_label.text = "SALUD: %d" % player.health

func _on_attack_pressed() -> void:
	if is_instance_valid(player):
		player.attack()
