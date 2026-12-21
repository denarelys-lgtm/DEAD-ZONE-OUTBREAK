# DEAD ZONE: OUTBREAK

**Proyecto Android activo: [GodotProject](GodotProject/README.md) (Godot 4.8).**

El directorio `Assets/` y la configuración de Unity que permanecen en la raíz son un prototipo legacy; no son el juego que compila el workflow Android actual.

## Abrir el proyecto correcto

1. Instala Godot 4.8 estable.
2. Abre la carpeta `GodotProject/` como proyecto.
3. La escena principal es `res://scenes/main.tscn`.
4. Para exportar Android, consulta [GodotProject/README.md](GodotProject/README.md) y ejecuta **Actions → Godot Android APK (AR + GPS)** en GitHub.

## Estado actual

El proyecto Godot contiene un prototipo 3D de supervivencia con jugador, oleadas de zombis, controles táctiles y un modo AR separado. La rama de mejora visual incorpora modelos humanoides low-poly procedurales y una arena urbana en ruinas. No debe confundirse con una versión final comercial: todavía requiere pruebas de compilación, rendimiento y cámara ARCore en dispositivos físicos.

## Modo AR

La experiencia AR usa PocketAR 0.0.2, ARCore en Android y ARKit en iOS. La concesión del permiso de cámara no garantiza compatibilidad: el dispositivo debe estar certificado/soportado por ARCore. Consulta la sección de requisitos y limitaciones en el README del proyecto Godot.

## Compilación

El workflow activo es `.github/workflows/godot-android.yml`. El workflow Unity `.github/workflows/android-build.yml` pertenece al prototipo legacy.
