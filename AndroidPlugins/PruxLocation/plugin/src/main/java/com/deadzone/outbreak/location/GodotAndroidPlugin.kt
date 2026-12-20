package com.deadzone.outbreak.location

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.os.Bundle
import android.os.Looper
import org.godotengine.godot.Godot
import org.godotengine.godot.plugin.GodotPlugin
import org.godotengine.godot.plugin.UsedByGodot

class GodotAndroidPlugin(godot: Godot) : GodotPlugin(godot) {
    override fun getPluginName() = "PruxLocation"

    private var locationManager: LocationManager? = null
    private var latestLocation: Location? = null
    private var headingDegrees = 0.0
    private var hasHeading = false

    private val locationListener = object : LocationListener {
        override fun onLocationChanged(location: Location) {
            val current = latestLocation
            if (current == null || location.time >= current.time || location.accuracy < current.accuracy) {
                latestLocation = location
            }
        }

        override fun onProviderEnabled(provider: String) {}
        override fun onProviderDisabled(provider: String) {}
        @Suppress("DEPRECATION")
        override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) {}
    }

    private val sensorManager: SensorManager?
        get() = activity?.getSystemService(Context.SENSOR_SERVICE) as? SensorManager

    private val rotationListener = object : SensorEventListener {
        override fun onSensorChanged(event: SensorEvent) {
            if (event.sensor.type != Sensor.TYPE_ROTATION_VECTOR) return
            val matrix = FloatArray(9)
            val orientation = FloatArray(3)
            SensorManager.getRotationMatrixFromVector(matrix, event.values)
            SensorManager.getOrientation(matrix, orientation)
            headingDegrees = (Math.toDegrees(orientation[0].toDouble()) + 360.0) % 360.0
            hasHeading = true
        }

        override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}
    }

    @UsedByGodot
    fun startLocationUpdates(): Boolean {
        val currentActivity = activity ?: return false
        val fineGranted = currentActivity.checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED
        val coarseGranted = currentActivity.checkSelfPermission(Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED
        if (!fineGranted && !coarseGranted) return false

        return try {
            val manager = currentActivity.getSystemService(Context.LOCATION_SERVICE) as LocationManager
            locationManager = manager

            val providers = listOf(LocationManager.GPS_PROVIDER, LocationManager.NETWORK_PROVIDER)
            for (provider in providers) {
                try {
                    if (!manager.isProviderEnabled(provider)) continue
                    val last = manager.getLastKnownLocation(provider)
                    if (last != null) {
                        val current = latestLocation
                        if (current == null || last.time > current.time) latestLocation = last
                    }
                    manager.requestLocationUpdates(provider, 1500L, 1.5f, locationListener, Looper.getMainLooper())
                } catch (_: SecurityException) {
                    // The provider may be unavailable under the granted permission level.
                } catch (_: IllegalArgumentException) {
                    // Some devices do not expose every provider.
                }
            }

            val sensors = sensorManager
            val rotationSensor = sensors?.getDefaultSensor(Sensor.TYPE_ROTATION_VECTOR)
            if (sensors != null && rotationSensor != null) {
                sensors.registerListener(rotationListener, rotationSensor, SensorManager.SENSOR_DELAY_UI)
            }
            true
        } catch (_: Exception) {
            false
        }
    }

    @UsedByGodot
    fun stopLocationUpdates() {
        try {
            locationManager?.removeUpdates(locationListener)
        } catch (_: SecurityException) {
        }
        locationManager = null
        sensorManager?.unregisterListener(rotationListener)
    }

    @UsedByGodot
    fun hasLocationFix(): Boolean = latestLocation != null

    @UsedByGodot
    fun getLatitude(): Double = latestLocation?.latitude ?: 0.0

    @UsedByGodot
    fun getLongitude(): Double = latestLocation?.longitude ?: 0.0

    @UsedByGodot
    fun getAccuracyMeters(): Double = latestLocation?.accuracy?.toDouble() ?: 99999.0

    @UsedByGodot
    fun getLocationTimestampMs(): Long = latestLocation?.time ?: 0L

    @UsedByGodot
    fun hasHeading(): Boolean = hasHeading

    @UsedByGodot
    fun getHeadingDegrees(): Double = headingDegrees
}
