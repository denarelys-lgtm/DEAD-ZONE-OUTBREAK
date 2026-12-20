extends RefCounted
## Convierte coordenadas GPS a posiciones locales respecto al punto de inicio AR.
## Nunca permite una aparición sin validación explícita de zona segura.

const MAX_GPS_ACCURACY_METERS := 15.0
const MAX_SPAWN_DISTANCE_METERS := 80.0
const EARTH_RADIUS_METERS := 6371000.0

static func project_spawn(
    origin_lat: float,
    origin_lon: float,
    target_lat: float,
    target_lon: float,
    initial_heading_degrees: float,
    gps_accuracy_m: float,
    safe_zone_verified: bool
) -> Dictionary:
    if not safe_zone_verified:
        return {"ok": false, "reason": "La zona no está verificada como segura."}
    if gps_accuracy_m > MAX_GPS_ACCURACY_METERS:
        return {"ok": false, "reason": "La precisión GPS es insuficiente."}

    var distance := _distance_meters(origin_lat, origin_lon, target_lat, target_lon)
    if distance > MAX_SPAWN_DISTANCE_METERS:
        return {"ok": false, "reason": "El punto está fuera del radio AR."}

    var bearing := _bearing_degrees(origin_lat, origin_lon, target_lat, target_lon)
    var relative := deg_to_rad(bearing - initial_heading_degrees)
    var local_position := Vector3(sin(relative) * distance, 0.0, -cos(relative) * distance)
    return {"ok": true, "position": local_position, "distance_m": distance}

static func _distance_meters(lat1: float, lon1: float, lat2: float, lon2: float) -> float:
    var p1 := deg_to_rad(lat1)
    var p2 := deg_to_rad(lat2)
    var dp := deg_to_rad(lat2 - lat1)
    var dl := deg_to_rad(lon2 - lon1)
    var a := sin(dp * 0.5) * sin(dp * 0.5) + cos(p1) * cos(p2) * sin(dl * 0.5) * sin(dl * 0.5)
    return EARTH_RADIUS_METERS * 2.0 * atan2(sqrt(a), sqrt(maxf(0.0, 1.0 - a)))

static func _bearing_degrees(lat1: float, lon1: float, lat2: float, lon2: float) -> float:
    var p1 := deg_to_rad(lat1)
    var p2 := deg_to_rad(lat2)
    var dl := deg_to_rad(lon2 - lon1)
    var y := sin(dl) * cos(p2)
    var x := cos(p1) * sin(p2) - sin(p1) * cos(p2) * cos(dl)
    return fposmod(rad_to_deg(atan2(y, x)), 360.0)
