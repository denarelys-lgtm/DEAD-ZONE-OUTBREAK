# DEAD ZONE: OUTBREAK — Godot 4

A third-person, wave-survival zombie game prototype built with Godot 4. The active game project is this folder; open **`GodotProject/project.godot`** in Godot 4.3 or newer.

> The Unity files at the repository root are legacy material. They are not used by this Godot project.

## Current playable systems

- 3D survival arena with boundaries, cover, lighting, and collision.
- Third-person player controller and follow camera.
- Keyboard movement, sprint, mouse camera look, and touch camera drag.
- Virtual touch joystick and on-screen attack button.
- Zombies that pursue the player, attack at close range, take damage, and die.
- Progressive survival waves: each new wave increases the enemy count and gradually raises zombie speed and health.
- Player health, score, kill count, wave counter, short status messages, game-over screen, and restart button.
- Desktop controls and mobile touch controls share the same gameplay systems.

## Run the game

1. Install Godot **4.3 or newer**.
2. In Godot Project Manager, choose **Import**.
3. Select `GodotProject/project.godot`.
4. Open the project and press **F6** to run the main scene, or **F5** to run the project.

## Controls

| Action | Desktop | Touch |
|---|---|---|
| Move | WASD / arrow keys | Virtual joystick, lower-left |
| Sprint | Hold Shift | Not mapped yet |
| Look | Hold right mouse button and drag | Drag on the right side |
| Attack | Space | ATACAR button |

## Gameplay loop

- Survive the current wave and eliminate every zombie.
- Each kill awards 100 points.
- A short break follows a cleared wave.
- The next wave spawns more zombies with stronger stats.
- When health reaches zero, the game-over panel shows the run summary.
- Select **VOLVER A JUGAR** to restart from wave one.

## Project structure

- `project.godot` — project settings and input actions.
- `scenes/main.tscn` — main scene entry point.
- `scripts/main.gd` — arena setup, wave spawning, score, and game state.
- `scripts/player.gd` — player movement, camera, health, and melee attack.
- `scripts/zombie.gd` — enemy movement, attack, and damage handling.
- `scripts/hud.gd` — HUD, touch attack button, and game-over interface.
- `scripts/virtual_joystick.gd` — on-screen movement joystick.

## Remaining work before release

This is an expanded playable foundation, **not yet a finished commercial release**. It still needs in-engine playtesting, final character and environment art, animations, audio, ranged weapons and ammunition, pickups, additional maps, settings, save/high-score persistence, accessibility and performance passes, and Android export configuration/testing.

## Android export

Use a matching Godot 4 export template and configure the Android SDK, JDK, package identifier, and signing key in Godot's export settings. Create and test a dedicated Android export preset on a real device. Do not commit private signing keys or passwords to the repository.
