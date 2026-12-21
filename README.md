# DEAD ZONE: OUTBREAK

**Proyecto Android activo: Godot 4.8.** El repositorio utiliza Godot como único motor; el prototipo antiguo de Unity fue retirado.

## Proyecto

Todo el juego está en [GodotProject/](GodotProject/):
- Arena 3D de supervivencia, jugador y cámara de seguimiento.
- Controles táctiles y joystick virtual.
- Zombis con persecución y ataque, salud, oleadas y puntuación.
- Experiencia de realidad aumentada (AR) mediante PocketAR para dispositivos compatibles.
- Integración Android de GPS y brújula.

Consulta [GodotProject/README.md](GodotProject/README.md) para instrucciones, controles, requisitos, limitaciones conocidas y exportación.

## Abrir y ejecutar

1. Instala Godot 4.8 estable.
2. Importa la carpeta `GodotProject/` como proyecto.
3. Abre la escena principal `res://scenes/main.tscn`.
4. Ejecuta el proyecto desde el editor.

## Compilar para Android

La compilación se realiza desde **GitHub Actions → Godot Android APK (AR + GPS)**. El workflow configura Godot 4.8, Java 17 y Android SDK, e intenta exportar un APK ARM64. Al terminar correctamente, descarga el artefacto desde la página de la ejecución.

## Realidad aumentada

La app solicita permiso de cámara, pero el permiso por sí solo no garantiza que ARCore pueda iniciar. Se requiere una variante de dispositivo certificada/compatible, Google Play Services for AR actualizado y pruebas físicas. La experiencia actual usa seguimiento y anclajes locales; no debe confundirse con una implementación geoespacial persistente.

## Estado del desarrollo

El proyecto es una base jugable en desarrollo, no una versión comercial terminada. La calidad gráfica, animaciones, armas, audio, rendimiento y compatibilidad AR deben validarse por etapas en hardware real.