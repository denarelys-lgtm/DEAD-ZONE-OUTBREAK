extends CanvasLayer

var health_label: Label
var stats_label: Label
var message_label: Label
var joystick: Control
var player: Node
var game: Node
var message_time := 0.0
var overlay: ColorRect
var health_bar: ProgressBar

func _ready() -> void:
	game = get_tree().current_scene
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root)

	var top_panel := ColorRect.new()
	top_panel.position = Vector2(14, 12)
	top_panel.size = Vector2(430, 94)
	top_panel.color = Color(0.015, 0.022, 0.02, 0.72)
	top_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(top_panel)

	health_label = Label.new()
	health_label.position = Vector2(28, 20)
	health_label.add_theme_font_size_override("font_size", 28)
	health_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.72))
	root.add_child(health_label)

	health_bar = ProgressBar.new()
	health_bar.position = Vector2(28, 55)
	health_bar.size = Vector2(250, 10)
	health_bar.min_value = 0
	health_bar.max_value = 100
	health_bar.show_percentage = false
	var health_bg := StyleBoxFlat.new()
	health_bg.bg_color = Color(0.12, 0.14, 0.13, 0.95)
	health_bg.corner_radius_top_left = 4
	health_bg.corner_radius_top_right = 4
	health_bg.corner_radius_bottom_left = 4
	health_bg.corner_radius_bottom_right = 4
	health_bar.add_theme_stylebox_override("background", health_bg)
	var health_fill := StyleBoxFlat.new()
	health_fill.bg_color = Color(0.62, 0.12, 0.075)
	health_fill.corner_radius_top_left = 4
	health_fill.corner_radius_top_right = 4
	health_fill.corner_radius_bottom_left = 4
	health_fill.corner_radius_bottom_right = 4
	health_bar.add_theme_stylebox_override("fill", health_fill)
	root.add_child(health_bar)

	stats_label = Label.new()
	stats_label.position = Vector2(28, 73)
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

	# Subtle center reticle for the close-range combat prototype.
	var reticle := Control.new()
	reticle.set_anchors_preset(Control.PRESET_CENTER)
	reticle.position = Vector2(-9, -9)
	reticle.size = Vector2(18, 18)
	reticle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(reticle)
	for point in [Vector2(8, 0), Vector2(8, 14), Vector2(0, 8), Vector2(14, 8)]:
		var tick := ColorRect.new()
		tick.position = point
		tick.size = Vector2(4, 4)
		tick.color = Color(0.88, 0.88, 0.78, 0.72)
		reticle.add_child(tick)

	# AR is intentionally hidden while the core shooter visuals are being developed.

	joystick = Control.new()
	joystick.set_script(load("res://scripts/virtual_joystick.gd"))
	joystick.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	joystick.position = Vector2(36, -200)
	joystick.size = Vector2(190, 190)
	root.add_child(joystick)

	var attack_button := Button.new()
	attack_button.text = "DISPARAR"
	attack_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	attack_button.position = Vector2(-170, -145)
	attack_button.size = Vector2(132, 88)
	attack_button.add_theme_font_size_override("font_size", 22)
	fire_button = attack_button
	_style_button(attack_button)
	root.add_child(attack_button)

	# Match combat controls to a restrained military HUD palette.
	joystick.modulate = Color(0.84, 0.88, 0.82, 0.92)
	player = get_tree().get_first_node_in_group("player")

var fire_button: Button
var fire_touch := -1

# Táctil real: permite disparar mientras otro dedo mueve el joystick.
func _input(event: InputEvent) -> void:
	if not (event is InputEventScreenTouch) or not is_instance_valid(player):
		return
	if event.pressed and fire_button.get_global_rect().has_point(event.position):
		fire_touch = event.index
		player.firing = true
	elif not event.pressed and event.index == fire_touch:
		fire_touch = -1
		player.firing = false

func _process(delta: float) -> void:
	if is_instance_valid(player):
		health_label.text = "SALUD  %d / %d" % [player.health, player.max_health]
		health_bar.value = float(player.health) / float(maxi(player.max_health, 1)) * 100.0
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


func _on_restart_pressed() -> void:
	if is_instance_valid(game) and game.has_method("restart_game"):
		game.restart_game()

func _style_button(button: Button) -> void:
	button.add_theme_font_size_override("font_size", 19)
	button.add_theme_color_override("font_color", Color(0.92, 0.93, 0.87))
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color(1.0, 0.78, 0.45))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.025, 0.04, 0.035, 0.82)
	normal.border_color = Color(0.55, 0.50, 0.35, 0.72)
	normal.set_border_width_all(1)
	normal.corner_radius_top_left = 5
	normal.corner_radius_top_right = 5
	normal.corner_radius_bottom_left = 5
	normal.corner_radius_bottom_right = 5
	button.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.12, 0.15, 0.12, 0.94)
	button.add_theme_stylebox_override("hover", hover)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(0.24, 0.18, 0.09, 0.96)
	button.add_theme_stylebox_override("pressed", pressed)
