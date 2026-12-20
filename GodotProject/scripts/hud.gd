extends CanvasLayer

var health_label: Label
var stats_label: Label
var message_label: Label
var joystick: Control
var player: Node
var game: Node
var message_time := 0.0
var overlay: ColorRect

func _ready() -> void:
	game = get_tree().current_scene
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root)

	health_label = Label.new()
	health_label.position = Vector2(28, 20)
	health_label.add_theme_font_size_override("font_size", 28)
	health_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.72))
	root.add_child(health_label)

	stats_label = Label.new()
	stats_label.position = Vector2(28, 58)
	stats_label.add_theme_font_size_override("font_size", 20)
	root.add_child(stats_label)

	message_label = Label.new()
	message_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	message_label.position = Vector2(-220, 24)
	message_label.size = Vector2(440, 54)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.add_theme_font_size_override("font_size", 30)
	message_label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.45))
	root.add_child(message_label)

	var ar_button := Button.new()
	ar_button.text = "MODO AR"
	ar_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	ar_button.position = Vector2(-190, 24)
	ar_button.size = Vector2(160, 64)
	ar_button.add_theme_font_size_override("font_size", 22)
	ar_button.pressed.connect(_on_ar_pressed)
	root.add_child(ar_button)

	joystick = Control.new()
	joystick.set_script(load("res://scripts/virtual_joystick.gd"))
	joystick.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	joystick.position = Vector2(36, -200)
	joystick.size = Vector2(190, 190)
	root.add_child(joystick)

	var attack_button := Button.new()
	attack_button.text = "ATACAR"
	attack_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	attack_button.position = Vector2(-170, -145)
	attack_button.size = Vector2(132, 88)
	attack_button.add_theme_font_size_override("font_size", 22)
	attack_button.pressed.connect(_on_attack_pressed)
	root.add_child(attack_button)

	player = get_tree().get_first_node_in_group("player")

func _process(delta: float) -> void:
	if is_instance_valid(player):
		health_label.text = "SALUD: %d / %d" % [player.health, player.max_health]
	if is_instance_valid(game):
		stats_label.text = "OLEADA: %d    PUNTOS: %d    BAJAS: %d" % [game.wave, game.score, game.kills]
	if message_time > 0.0:
		message_time -= delta
		if message_time <= 0.0:
			message_label.text = ""

func show_message(message: String, duration: float = 1.5) -> void:
	message_label.text = message
	message_time = duration

func show_game_over(final_score: int, final_wave: int, final_kills: int) -> void:
	var panel := ColorRect.new()
	panel.color = Color(0.02, 0.025, 0.02, 0.88)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(panel)

	var title := Label.new()
	title.text = "HAS CAÍDO"
	title.set_anchors_preset(Control.PRESET_CENTER)
	title.position = Vector2(-220, -150)
	title.size = Vector2(440, 70)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 44)
	panel.add_child(title)

	var summary := Label.new()
	summary.text = "PUNTOS: %d\nOLEADA: %d\nBAJAS: %d" % [final_score, final_wave, final_kills]
	summary.set_anchors_preset(Control.PRESET_CENTER)
	summary.position = Vector2(-180, -65)
	summary.size = Vector2(360, 110)
	summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	summary.add_theme_font_size_override("font_size", 25)
	panel.add_child(summary)

	var restart := Button.new()
	restart.text = "VOLVER A JUGAR"
	restart.set_anchors_preset(Control.PRESET_CENTER)
	restart.position = Vector2(-125, 75)
	restart.size = Vector2(250, 64)
	restart.add_theme_font_size_override("font_size", 22)
	restart.pressed.connect(_on_restart_pressed)
	panel.add_child(restart)

func _on_attack_pressed() -> void:
	if is_instance_valid(player) and player.has_method("attack"):
		player.attack()

func _on_ar_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ar_experience.tscn")

func _on_restart_pressed() -> void:
	if is_instance_valid(game) and game.has_method("restart_game"):
		game.restart_game()
