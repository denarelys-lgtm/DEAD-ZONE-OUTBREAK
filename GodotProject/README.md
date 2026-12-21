# DEAD ZONE: OUTBREAK — Godot 4

**Motor activo: Godot 4.8. Unity es un prototipo legacy y no forma parte del flujo Android actual.**

El proyecto jugable está en esta carpeta.

## Juego y arte

- Arena 3D de supervivencia con oleadas, puntuación, combate cuerpo a cuerpo y reinicio.
- Personaje superviviente y zombis humanoides construidos con mallas low-poly procedurales (sin cápsulas visibles ni paquetes de modelos externos).
- Variantes de zombis con piel, ropa rota, ojos infectados y siluetas asimétricas.
- Escenario de ciudad abandonada: edificios dañados, barricadas, escombros, farolas, árboles secos, iluminación direccional, cielo procedural y niebla.
- Cámara de seguimiento, joystick táctil, controles de cámara y botón de ataque.
- Modo AR separado del modo arena.

Los modelos procedurales son una mejora visual autocontenida y ligera para Android; no equivalen todavía a personajes AAA con esqueletos, texturas PBR y animaciones capturadas.

## Modo AR (PocketAR)

El modo AR usa PocketAR 0.0.2:
- Cámara ARCore en Android y ARKit en iOS.
- Detección de superficies horizontales y verticales.
- Raycast de toque y anclajes AR locales.
- Baliza de prueba para verificar cámara, planos y seguimiento.

PocketAR se descarga en GitHub Actions desde su release oficial y se verifica mediante SHA-256. No se copia el binario de 28 MB al repositorio.

### Requisitos AR

- Godot 4.8 estable (PocketAR requiere Godot 4.7.2+).
- Android arm64, API 29+, Vulkan y dispositivo certificado/compatible con ARCore.
- Google Play Services for AR instalado y actualizado.
- La concesión del permiso de cámara no garantiza que ARCore pueda iniciar: el dispositivo también debe estar certificado y el servicio AR debe estar disponible.

**Importante sobre el Redmi Note 14 Pro+ 5G:** el nombre exacto del modelo no aparece en la lista pública de dispositivos ARCore consultada. La compatibilidad no se puede dar por garantizada solo por tener Android, Vulkan o una cámara. Si ARCore no certifica la variante regional, el modo AR puede pedir permiso y aun así no entregar la imagen de cámara ni el seguimiento.

### Limitaciones AR y geoespaciales

- PocketAR no incluye Geospatial API, GPS ni anclajes persistentes en el mundo real. Los anclajes son locales a la sesión.
- La baliza roja es una prueba técnica, no un zombi AR final.
- El posicionamiento por coordenadas GPS, brújula y validación de zonas seguras necesita una integración geográfica adicional y datos fiables.
- No se debe presentar la aparición geográfica como funcional hasta implementarla y probarla en el dispositivo.

## Controles

| Acción | Escritorio | Táctil |
|---|---|---|
| Moverse | WASD / flechas | Joystick |
| Mirar | Arrastrar con botón derecho | Arrastrar lado derecho |
| Atacar | Espacio | ATACAR |
| Entrar en AR | Botón MODO AR | Botón MODO AR |
| Colocar baliza | Tocar superficie detectada | Tocar superficie detectada |

## Perfil gráfico Android

El proyecto usa el renderer Mobile y Vulkan. El objetivo inicial es mantener una calidad equilibrada en móviles de gama media:
- Geometría low-poly y materiales compartidos/procedurales.
- Sombras direccionales con distancia limitada.
- Niebla y luces locales puntuales, evitando postprocesado costoso.
- Resolución de render adaptable si las pruebas térmicas o de FPS lo requieren.

El Redmi Note 14 Pro+ 5G usa Snapdragon 7s Gen 3, GPU Adreno y pantalla AMOLED 1.5K de hasta 120 Hz. El objetivo práctico es empezar con 30–45 FPS estables y ajustar calidad según temperatura y memoria, no forzar 120 FPS.

## Compilación APK

No necesitas Android Studio. En GitHub abre **Actions → Godot Android APK (AR + GPS) → Run workflow**. El APK aparece como artefacto descargable al finalizar correctamente.

El workflow descarga Godot 4.8, templates Android y PocketAR 0.0.2, instala el template Gradle, importa el proyecto y exporta el APK debug ARM64.

## Estructura

- `scenes/main.tscn` y `scripts/main.gd`: modo arena y escenario.
- `scripts/visual_factory.gd`: modelos low-poly del superviviente y zombis.
- `scripts/player.gd`, `zombie.gd`, `hud.gd`, `virtual_joystick.gd`: juego.
- `scenes/ar_experience.tscn` y `scripts/ar_experience.gd`: cámara AR, detección de planos y anclajes.

## Estado

Esta rama mejora el aspecto del juego base, pero no es una versión final comercial. Aún faltan modelos y animaciones esqueléticas de alta calidad, armas a distancia, inventario persistente, audio, guardado, pruebas de rendimiento en el teléfono y validación física de ARCore en cada variante del dispositivo.


## Actualización AR y renderizado (diciembre de 2026)

La pantalla AR ya no debe anunciar que la cámara está activa solo por crear el nodo. La interfaz consulta el estado de sesión de PocketAR y distingue incompatibilidad, comprobación, instalación pendiente, permiso denegado, inicialización, seguimiento, pausa y error. También detecta si dejan de llegar fotogramas y ofrece reintentar la sesión. La composición se configura como `ISOLATED_CAMERA` para separar la imagen real del procesado HDR de la escena virtual.

El indicador de GPS es independiente del estado de la cámara. Tener coordenadas GPS no demuestra que ARCore esté transmitiendo vídeo.

Se añadieron variaciones procedurales de superficie para asfalto y hormigón, oclusión ambiental y mallas de personaje más suaves. Estos cambios mejoran el prototipo móvil, pero **no son todavía modelos fotorealistas**: el superviviente y los infectados siguen siendo modelos procedurales provisionales. Para una calidad realista hacen falta modelos GLB/GLTF riggeados, texturas PBR y animaciones con licencia adecuada.

La compilación automatizada no sustituye una prueba física. La cámara debe validarse en el teléfono con la variante exacta de ARCore, sus servicios actualizados y los registros de estado que ahora muestra la interfaz.


## Graphics overhaul: shooter-first milestone

The active gameplay branch is prioritizing the third-person shooter presentation. The unfinished AR entry is hidden from the HUD for this milestone; AR scripts and Android dependencies are retained for a later dedicated pass.

The procedural survivor and infected were rebuilt with smooth anatomical forms, layered clothing, separate limb segments, face details, tactical gear, a visible carbine prop, and three infected appearance variants. The arena now includes abandoned vehicle set pieces, damaged roadside barriers, debris dressing, softened lighting, and a more readable tactical HUD with a health bar and reticle.

These are still procedural meshes, not scanned or photorealistic Call of Duty assets. The next quality milestone is importing properly licensed rigged GLB characters, weapon models, animation clips, and authored PBR texture sets. Rendering is kept on Godot's mobile renderer to target modern Android hardware; actual frame rate and thermal behavior must be measured on the Redmi Note 14 Pro+ 5G before raising shadow, texture, or post-processing budgets.
