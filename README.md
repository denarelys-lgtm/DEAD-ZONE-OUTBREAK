# DEAD ZONE: OUTBREAK

**Proyecto desarrollado exclusivamente en Godot 4.8.** El repositorio ya no mantiene el prototipo legacy de Unity.

## Proyecto activo
Todo el juego está en [GodotProject/](GodotProject/):
- Arena 3D, jugador, cámara de seguimiento y controles táctiles.
- Zombis con persecución, ataques, salud, oleadas y puntuación.
- Modo de realidad aumentada (AR) con PocketAR para Android/iOS compatibles.
- Puente Android de GPS y brújula.

Consulta [GodotProject/README.md](GodotProject/README.md) para requisitos, controles, limitaciones conocidas y compilación APK.

## Android
La compilación Android se realiza mediante **GitHub Actions → Godot Android APK (AR + GPS)**. El flujo usa Godot 4.8, Java 17, Android SDK y exporta ARM64.

## Estado
La base jugable y la primera integración AR están en desarrollo. La compatibilidad ARCore depende de la certificación del dispositivo y debe verificarse en hardware real. El modo AR actual usa anclajes locales; no ofrece todavía Geospatial API ni anclajes persistentes.
