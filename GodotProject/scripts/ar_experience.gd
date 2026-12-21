extends Control
## PocketAR camera session with explicit startup diagnostics and recovery.
## GPS is displayed independently: a location fix never implies that camera AR is running.

const GeoSpawnManager = preload("res://scripts/geo_spawn_manager.gd")

var ar_view: ARView
var status_label: Label
var gps_label: Label
var back_button: Button
var retry_button: Button
var _anchor_nodes: Array[Node] = []
var _origin_set := false
var _origin_lat := 0.0
var _origin_lon := 0.0
var _origin_heading := 0.0
var _last_camera_packet_ms := 0

func _ready() -> void:
	_build_overlay()
	GeoLocation.start_location()
	_start_ar()

func _process(_delta: float) -> void:
	if gps_label != null:
		if GeoLocation.has_fix:
			gps_label.text = "GPS ±%.0f m | %.5f, %.5f | Brújula %.0f°" % [
				GeoLocation.accuracy_m,
				GeoLocation.latitude,
				GeoLocation.longitude,
				GeoLocation.heading_degrees
			]
			if not _origin_set and GeoLocation.has_heading:
				_origin_lat = GeoLocation.latitude
				_origin_lon = GeoLocation.longitude
				_origin_heading = GeoLocation.heading_degrees
				_origin_set = true
		else:
			gps_label.text = "GPS: esperando permiso o señal..."

	if is_instance_valid(ar_view):
		_update_ar_status()

func _build_overlay() -> void:
	status_label = Label.new()
	status_label.text = "Preparando cámara AR..."
	status_label.position = Vector2(24, 24)
	status_label.size = Vector2(900, 54)
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.add_theme_font_size_override("font_size", 22)
	status_label.add_theme_color_override("font_color", Color.WHITE)
	status_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	status_label.add_theme_constant_override("shadow_offset_x", 2)
	status_label.add_theme_constant_override("shadow_offset_y", 2)
	add_child(status_label)

	back_button = Button.new()
	back_button.text = "VOLVER"
	back_button.position = Vector2(24, 92)
	back_button.size = Vector2(150, 58)
	back_button.pressed.connect(_return_to_game)
	add_child(back_button)

	retry_button = Button.new()
	retry_button.text = "REINTENTAR CÁMARA"
	retry_button.position = Vector2(190, 92)
	retry_button.size = Vector2(245, 58)
	retry_button.pressed.connect(_retry_ar)
	retry_button.visible = false
	add_child(retry_button)

	gps_label = Label.new()
	gps_label.position = Vector2(24, 164)
	gps_label.size = Vector2(900, 34)
	gps_label.add_theme_font_size_override("font_size", 17)
	gps_label.add_theme_color_override("font_color", Color.WHITE)
	add_child(gps_label)

func _start_ar() -> void:
	if OS.get_name() != "Android" and OS.get_name() != "iOS":
		status_label.text = "Vista AR simulada: la cámara real requiere Android ARCore o iOS ARKit."
		return

	if not ResourceLoader.exists("res://addons/pocketar/ar_view.tscn"):
		status_label.text = "FALTA POCKETAR: el complemento AR no está dentro del APK."
		retry_button.visible = false
		return

	ar_view = preload("res://addons/pocketar/ar_view.tscn").instantiate() as ARView
	if ar_view == null:
		status_label.text = "ERROR: no se pudo crear ARView."
		return

	match OS.get_name():
		"Android":
			ar_view.backend = ARView.Backend.ARCORE
		"iOS":
			ar_view.backend = ARView.Backend.ARKIT

	# Keep the live camera separate from the virtual scene's HDR/tonemapping.
	ar_view.composition = ARView.Composition.ISOLATED_CAMERA
	ar_view.plane_finding_mode = PocketAR.PLANE_FINDING_HORIZONTAL_AND_VERTICAL
	ar_view.handle_presses = true
	ar_view.screen_pressed.connect(_on_ar_screen_pressed)
	ar_view.session_generation_changed.connect(_clear_anchors)
	ar_view.session_state_changed.connect(_on_session_state_changed)
	ar_view.tracking_reason_changed.connect(_on_tracking_reason_changed)
	ar_view.packet_applied.connect(_on_camera_packet_applied)

	# PocketAR requires backend/composition to be selected before entering the tree.
	add_child(ar_view)
	ar_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	move_child(ar_view, 0)
	retry_button.visible = true
	status_label.text = "Comprobando ARCore y preparando la cámara..."
	_update_ar_status()

func _update_ar_status() -> void:
	if not is_instance_valid(ar_view):
		return
	var state := int(ar_view.session_state)
	var reason := int(ar_view.tracking_reason)
	match state:
		PocketAR.SessionState.UNSUPPORTED:
			status_label.text = "AR NO COMPATIBLE: este dispositivo o servicio no ofrece ARCore/ARKit."
		PocketAR.SessionState.CHECKING:
			status_label.text = "Comprobando compatibilidad de realidad aumentada..."
		PocketAR.SessionState.NEEDS_INSTALL:
			status_label.text = "FALTA ARCORE: instala o actualiza Servicios de Google Play para RA."
		PocketAR.SessionState.INSTALLING:
			status_label.text = "Instalando/actualizando el servicio ARCore..."
		PocketAR.SessionState.PERMISSION_DENIED:
			status_label.text = "PERMISO DE CÁMARA DENEGADO: habilítalo en Ajustes de Android para esta app."
		PocketAR.SessionState.READY:
			status_label.text = "ARCore listo. Esperando que se inicie la cámara..."
		PocketAR.SessionState.INITIALIZING:
			status_label.text = "Iniciando cámara y seguimiento AR..."
		PocketAR.SessionState.TRACKING:
			status_label.text = "CÁMARA AR ACTIVA. Mueve el teléfono lentamente para detectar superficies."
		PocketAR.SessionState.PAUSED:
			status_label.text = "AR EN PAUSA: recuperando seguimiento. Mantén el teléfono estable."
		PocketAR.SessionState.FAILED:
			status_label.text = "ERROR DE ARCORE: no se pudo iniciar la cámara. Revisa compatibilidad y servicio AR."
		_:
			status_label.text = "Esperando respuesta del servicio AR..."
	if state == PocketAR.SessionState.TRACKING and reason != PocketAR.TrackingReason.NONE:
		status_label.text = "CÁMARA ACTIVA, seguimiento limitado: " + _tracking_reason_text(reason)
	if _last_camera_packet_ms > 0 and Time.get_ticks_msec() - _last_camera_packet_ms > 4000:
		status_label.text = "AR SIN IMAGEN RECIENTE: la cámara dejó de entregar fotogramas. Pulsa REINTENTAR CÁMARA."

func _tracking_reason_text(reason: int) -> String:
	match reason:
		PocketAR.TrackingReason.INSUFFICIENT_LIGHT:
			return "hay poca luz."
		PocketAR.TrackingReason.EXCESSIVE_MOTION:
			return "mueve el teléfono más despacio."
		PocketAR.TrackingReason.INSUFFICIENT_FEATURES:
			return "apunta a una superficie con textura y detalles."
		PocketAR.TrackingReason.CAMERA_UNAVAILABLE:
			return "la cámara no está disponible para ARCore."
		_:
			return "esperando una pose válida."

func _on_session_state_changed(_state: int) -> void:
	_update_ar_status()

func _on_tracking_reason_changed(_reason: int) -> void:
	_update_ar_status()

func _on_camera_packet_applied(_packet: ARFramePacket) -> void:
	_last_camera_packet_ms = Time.get_ticks_msec()
	_update_ar_status()

func _retry_ar() -> void:
	if OS.get_name() == "Android" and Engine.has_singleton("PocketARPlugin"):
		var plugin := Engine.get_singleton("PocketARPlugin")
		if plugin.has_method("requestSession"):
			plugin.requestSession()
	if is_instance_valid(ar_view):
		ar_view.reset()
		_last_camera_packet_ms = 0
	status_label.text = "Solicitando de nuevo ARCore y la cámara..."

func _on_ar_screen_pressed(point: Vector2, _ray: Dictionary) -> void:
	if ar_view == null:
		return
	var hits: Array[ARRaycastHit] = ar_view.raycast(point)
	if hits.is_empty():
		status_label.text = "No hay plano detectado. Ilumina la zona y barre el suelo lentamente."
		return

	var anchor: ARAnchorTracker = ar_view.create_anchor_from_hit(hits[0])
	if anchor == null:
		status_label.text = "No se pudo fijar el anclaje. Vuelve a tocar cuando el seguimiento esté activo."
		return

	var anchor_node: XRAnchor3D = ar_view.add_anchor_node(anchor)
	anchor_node.visible = anchor.tracking_state == ARAnchorTracker.TRACKING
	anchor_node.tracking_changed.connect(func(tracked: bool) -> void: anchor_node.visible = tracked)
	var beacon := _make_beacon()
	anchor_node.add_child(beacon)
	beacon.transform = Transform3D.IDENTITY
	_anchor_nodes.append(anchor_node)
	status_label.text = "Baliza de prueba colocada sobre el plano."

## Only accepts GPS points when the caller has verified the safe zone.
func place_geospatial_zombie(target_lat: float, target_lon: float, safe_zone_verified: bool) -> bool:
	if ar_view == null or not _origin_set or not GeoLocation.has_fix:
		return false
	var projected := GeoSpawnManager.project_spawn(
		_origin_lat, _origin_lon, target_lat, target_lon,
		_origin_heading, GeoLocation.accuracy_m, safe_zone_verified
	)
	if not projected.get("ok", false):
		status_label.text = str(projected.get("reason", "Punto GPS rechazado."))
		return false

	var pose := Transform3D(Basis.IDENTITY, projected["position"])
	var anchor: ARAnchorTracker = ar_view.create_anchor(pose)
	if anchor == null:
		status_label.text = "No se pudo crear el anclaje GPS."
		return false
	var anchor_node: XRAnchor3D = ar_view.add_anchor_node(anchor)
	anchor_node.visible = anchor.tracking_state == ARAnchorTracker.TRACKING
	anchor_node.add_child(_make_zombie_marker())
	_anchor_nodes.append(anchor_node)
	return true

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

func _make_zombie_marker() -> Node3D:
	var root := Node3D.new()
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.28
	capsule.height = 1.45
	body.mesh = capsule
	body.position.y = 0.72
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.24, 0.34, 0.22)
	body.material_override = skin
	root.add_child(body)

	var head := MeshInstance3D.new()
	var skull := SphereMesh.new()
	skull.radius = 0.23
	skull.height = 0.46
	head.mesh = skull
	head.position.y = 1.62
	var face := StandardMaterial3D.new()
	face.albedo_color = Color(0.42, 0.48, 0.30)
	head.material_override = face
	root.add_child(head)
	return root

func _clear_anchors(_generation: int) -> void:
	_anchor_nodes.clear()
	_origin_set = false

func _return_to_game() -> void:
	GeoLocation.stop_location()
	if is_instance_valid(ar_view):
		ar_view.queue_free()
	get_tree().change_scene_to_file("res://scenes/main.tscn")
