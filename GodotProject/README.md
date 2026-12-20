# DEAD ZONE: OUTBREAK — Godot 4

**Motor activo: Godot. Unity no forma parte del flujo de desarrollo ni del proceso de compilación.**

El proyecto jugable está en esta carpeta. El material Unity del directorio raíz se conserva como legacy y no se utiliza.

## Base de juego
- Arena 3D, jugador, cámara de seguimiento, joystick táctil y combate.
- Zombis con persecución, ataques, salud, oleadas, puntuación y reinicio.
- Modo AR separado para que la cámara no permanezca activa en el modo arena.

## Modo AR (PocketAR)
El modo AR usa PocketAR 0.0.2:
- Cámara ARCore en Android y ARKit en iOS.
- Detección de superficies horizontales y verticales.
- Raycast de toque y anclajes AR locales.
- Baliza de prueba para verificar colocación y seguimiento.

PocketAR se descarga en GitHub Actions desde su release oficial y se verifica mediante SHA-256. No se copia el binario de 28 MB al repositorio.

### Requisitos
- Godot 4.8 estable (PocketAR requiere Godot 4.7.2+).
- Android arm64, API 29+, Vulkan y dispositivo certificado/compatible con ARCore.
- Android SDK y Java 17, instalados automáticamente por GitHub Actions.
- PocketAR 0.0.2. En un editor local, descargar el ZIP de releases y extraer su carpeta `addons/pocketar` dentro de `GodotProject/`.

### Limitaciones importantes
- PocketAR **no incluye Geospatial API, GPS ni anclajes persistentes en el mundo real**. Los anclajes de esta primera integración son locales a la sesión.
- La baliza roja es una prueba de cámara/planos/anclaje, no un zombi final.
- El sistema de aparición por coordenadas GPS, brújula y validación de zonas seguras requiere una integración Android nativa adicional y datos geográficos fiables. No se debe presentar como funcional hasta implementarlo y probarlo en el dispositivo.
- ARCore requiere que el teléfono y su variante regional estén soportados. La versión Android/API por sí sola no garantiza compatibilidad.

## Controles
| Acción | Escritorio | Táctil |
|---|---|---|
| Moverse | WASD / flechas | Joystick |
| Mirar | Arrastrar con botón derecho | Arrastrar lado derecho |
| Atacar | Espacio | ATACAR |
| Entrar en AR | Botón MODO AR | Botón MODO AR |
| Colocar baliza | Tocar superficie detectada | Tocar superficie detectada |

## Compilación APK
No necesitas Android Studio. En GitHub abre **Actions → Godot Android APK (AR) → Run workflow**. El APK aparece como artefacto descargable al finalizar correctamente.

El workflow descarga Godot 4.8, templates Android y PocketAR 0.0.2, instala el template Gradle, importa el proyecto y exporta el APK debug ARM64.

## Estructura
- `scenes/main.tscn` y `scripts/main.gd`: modo arena.
- `scenes/ar_experience.tscn` y `scripts/ar_experience.gd`: cámara AR, detección de planos y anclajes.
- `scripts/player.gd`, `zombie.gd`, `hud.gd`, `virtual_joystick.gd`: juego existente.

## Estado
Esta rama establece la primera integración AR y el pipeline Android Gradle. No es todavía una versión final comercial: faltan GPS/geospatial real, zombis 3D con animaciones, zonas seguras verificadas, armas a distancia, inventario persistente, audio y pruebas físicas de ARCore.
