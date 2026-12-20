extends Control
## Pantalla AR basada en PocketAR. Se crea únicamente cuando el jugador entra
## al modo AR, para no mantener la cámara activa en menús ni en el modo arena.

var ar_view: ARView
var status_label: Label
var back_button: Button
var _anchor_nodes: Array[Node] = []

func _ready() -> void:
	_build_overlay()
	_start_ar()

func _build_overlay() -> void:
	status_label = Label.new()
	status_label.text = "Preparando realidad aumentada..."
	status_label.position = Vector2(24, 24)
	status_label.add_theme_font_size_override("font_size", 22)
	status_label.add_theme_color_override("font_color", Color.WHITE)
	status_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	status_label.add_theme_constant_override("shadow_offset_x", 2)
	status_label.add_theme_constant_override("shadow_offset_y", 2)
	add_child(status_label)

	back_button = Button.new()
	back_button.text = "VOLVER"
	back_button.position = Vector2(24, 82)
	back_button.size = Vector2(150, 58)
	back_button.pressed.connect(_return_to_game)
	add_child(back_button)

func _start_ar() -> void:
	if not ResourceLoader.exists("res://addons/pocketar/ar_view.tscn"):
		status_label.text = "PocketAR no está instalado. Consulta GodotProject/README.md."
		return

	ar_view = preload("res://addons/pocketar/ar_view.tscn").instantiate() as ARView
	if ar_view == null:
		status_label.text = "No se pudo crear la vista AR."
		return

	match OS.get_name():
		"Android":
			ar_view.backend = ARView.Backend.ARCORE
		"iOS":
			ar_view.backend = ARView.Backend.ARKIT
		_:
			ar_view.backend = ARView.Backend.SYNTHETIC

	ar_view.composition = ARView.Composition.IN_SCENE
	ar_view.plane_finding_mode = PocketAR.PLANE_FINDING_HORIZONTAL_AND_VERTICAL
	ar_view.handle_presses = true
	ar_view.screen_pressed.connect(_on_ar_screen_pressed)
	ar_view.session_generation_changed.connect(_clear_anchors)
	add_child(ar_view)
	ar_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	move_child(ar_view, 0)
	status_label.text = "AR activa: apunta a una superficie y toca para colocar una baliza."
	if OS.get_name() != "Android" and OS.get_name() != "iOS":
		status_label.text = "Vista AR simulada. El seguimiento real requiere un móvil compatible."

func _on_ar_screen_pressed(point: Vector2, _ray: Dictionary) -> void:
	if ar_view == null:
		return
	var hits: Array[ARRaycastHit] = ar_view.raycast(point)
	if hits.is_empty():
		status_label.text = "No se detectó una superficie. Mueve el teléfono lentamente."
		return

	var anchor: ARAnchorTracker = ar_view.create_anchor_from_hit(hits[0])
	if anchor == null:
		status_label.text = "No se pudo fijar el anclaje AR."
		return

	var anchor_node: XRAnchor3D = ar_view.add_anchor_node(anchor)
	anchor_node.visible = anchor.tracking_state == ARAnchorTracker.TRACKING
	var beacon := _make_beacon()
	anchor_node.add_child(beacon)
	beacon.transform = Transform3D.IDENTITY
	_anchor_nodes.append(anchor_node)
	status_label.text = "Baliza AR colocada. Los puntos GPS se conectarán a este sistema en la siguiente capa."

func _make_beacon() -> Node3D:
	var root := Node3D.new()
	var mesh_node := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.12
	mesh.height = 0.24
	mesh_node.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.85, 0.08, 0.06)
	material.emission_enabled = true
	material.emission = Color(0.45, 0.015, 0.01)
	mesh_node.material_override = material
	root.add_child(mesh_node)
	return root

func _clear_anchors(_generation: int) -> void:
	_anchor_nodes.clear()

func _return_to_game() -> void:
	if is_instance_valid(ar_view):
		ar_view.queue_free()
	get_tree().change_scene_to_file("res://scenes/main.tscn")
