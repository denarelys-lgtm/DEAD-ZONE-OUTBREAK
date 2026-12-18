# DEAD ZONE: OUTBREAK — Godot prototype

This folder is a separate Godot 4 project. The Unity project at the repository root remains untouched.

## Open the project
1. Install Godot 4.3.
2. Import/open `GodotProject/project.godot`.
3. Run the main scene.

## Included in this prototype
- Small 3D arena made from primitive geometry.
- Third-person player and follow camera.
- Keyboard movement and mouse camera look.
- Touch virtual joystick and attack button.
- Basic zombies that chase, damage, and can be defeated by close-range attacks.

## Controls
- Move: WASD or arrow keys; on touch, use the lower-left joystick.
- Look: drag the right side of the screen; on desktop, hold the right mouse button and move.
- Attack: Space or the on-screen ATACAR button.

## Android test build

The CI uses `android-actions/setup-android@v4` to avoid the retired Android SDK `tools` package.
The repository workflow **DEAD ZONE OUTBREAK - Android APK** exports a debug APK on pushes to `godot-prototype-stage1` that change `GodotProject/**`, or when manually started with GitHub Actions > Actions > workflow > Run workflow.

After a successful run, download the artifact named `DEAD-ZONE-OUTBREAK-Android-debug`. It contains `DEAD_ZONE_OUTBREAK-debug.apk`.

The APK is a debug/testing build, not a production release for Google Play. It uses the Android debug signing setup and the placeholder application ID `com.example.deadzoneoutbreak`. Change the application ID before publishing. No release keystore or signing secrets are stored in this repository.

## Technical target
- Godot 4.3.
- GL Compatibility renderer for broad mobile support.
- Landscape 1280×720 viewport.
- Android export targets ARMv7 and ARM64.

## Current limitations
This is an early greybox, not a finished game. Character animations, sound, weapons, missions, inventory, save system, multiplayer, final art, performance testing on physical Android devices, and a production signing configuration remain future tasks.
