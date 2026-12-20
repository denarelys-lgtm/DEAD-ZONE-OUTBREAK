extends Node
## Puente de GPS y brújula. Solo solicita ubicación cuando el jugador entra en modo AR.

var latitude: float = 0.0
var longitude: float = 0.0
var accuracy_m: float = 99999.0
var heading_degrees: float = 0.0
var has_fix: bool = false
var has_heading: bool = false
var available: bool = false

var _plugin: Object
var _permission_requested := false
var _started := false
var _poll_elapsed := 0.0

func start_location() -> bool:
    if OS.get_name() != "Android":
        return false
    if not Engine.has_singleton("PruxLocation"):
        push_warning("PruxLocation no está incluido en este APK.")
        return false

    _plugin = Engine.get_singleton("PruxLocation")
    if not _permission_requested:
        OS.request_permissions()
        _permission_requested = true
    available = true
    _poll()
    return true

func stop_location() -> void:
    if _plugin != null and _started:
        _plugin.stopLocationUpdates()
    _started = false
    has_fix = false

func _process(delta: float) -> void:
    if _plugin == null:
        return
    _poll_elapsed += delta
    if _poll_elapsed < 0.5:
        return
    _poll_elapsed = 0.0
    _poll()

func _poll() -> void:
    if _plugin == null:
        return

    if not _started:
        var granted := OS.get_granted_permissions()
        var fine_ok := granted.has("android.permission.ACCESS_FINE_LOCATION")
        var coarse_ok := granted.has("android.permission.ACCESS_COARSE_LOCATION")
        if fine_ok or coarse_ok:
            _started = _plugin.startLocationUpdates()
        if not _started:
            return

    has_fix = _plugin.hasLocationFix()
    has_heading = _plugin.hasHeading()
    if has_fix:
        latitude = _plugin.getLatitude()
        longitude = _plugin.getLongitude()
        accuracy_m = _plugin.getAccuracyMeters()
    if has_heading:
        heading_degrees = _plugin.getHeadingDegrees()
