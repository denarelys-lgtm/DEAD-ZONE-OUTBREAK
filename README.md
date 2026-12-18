# DEAD ZONE: OUTBREAK — GitHub-first Stage 1

Unity project starter designed to be generated and built by GitHub Actions without opening Unity on the Android phone.

## Engine baseline
- Unity Editor: `6000.0.23f1` (Unity 6)
- Render pipeline package: URP 17.0.3 included; Stage 1 greybox materials retain a safe fallback for CI rendering
- Android: ARM64, IL2CPP, landscape
- Input: legacy Input Manager + custom touch UI (no Input System package required)
- Build automation: GameCI Unity Builder

## What this stage creates
The Editor build method generates two scenes automatically:
- `MainMenu`: title screen and Play button.
- `Gameplay`: blockout test arena, capsule survivor, first-person and third-person cameras, touch joystick, look pad and camera toggle.

This is a functional greybox prototype, not the finished art/gameplay. The player is a capsule and the arena uses primitive geometry.

## Important
A successful APK build requires a valid Unity Personal license and the GitHub Actions secrets `UNITY_LICENSE`, `UNITY_EMAIL` and `UNITY_PASSWORD`. This repository does not contain a Unity license or any paid assets. GameCI's documented Personal-license setup requires Unity Hub activation to produce the `.ulf` file; because you only have an Android phone, you will need one-time access to a compatible computer with Unity Hub (or an already generated valid `.ulf`) before the first licensed CI build.

## Repository setup from Android
1. Create a **private** GitHub repository named `DEAD-ZONE-OUTBREAK`.
2. Upload the contents of this ZIP to the repository root (not the ZIP file itself).
3. In GitHub, open **Settings → Secrets and variables → Actions → New repository secret**.
4. Create three secrets: `UNITY_LICENSE` (contents of your `.ulf` license file), `UNITY_EMAIL` (Unity account email) and `UNITY_PASSWORD` (Unity account password). Never put these values in a source file or commit.
5. Open **Actions → Android Build → Run workflow**.
6. When it finishes, open the workflow run and download the `DEAD_ZONE_OUTBREAK-Android-APK` artifact.

GitHub Actions may need several minutes for the first Unity import/build. The generated APK is a development build and is not signed for Google Play release.

## Build settings
The editor build script:
- Generates scenes before building.
- Sets package ID to `com.deadzone.outbreak`.
- Sets landscape orientation.
- Sets ARM64 and IL2CPP.
- Sets Android minimum API to 26 (Android 8.0).
- Enables Vulkan and OpenGLES3 as graphics APIs.
- Builds `build/Android/DEAD_ZONE_OUTBREAK.apk`.

## Controls
### Android
- Left virtual joystick: move.
- Drag on the right look area: rotate camera/player.
- Camera button: switch first-person / third-person.

### Unity Editor
The generated APK is the primary target. Keyboard/mouse fallback is also included in the player controller for later Editor testing:
- WASD / arrows: move.
- Mouse: look.
- C: change camera.

## Project structure
- `Assets/Scripts/Runtime`: runtime gameplay code.
- `Assets/Editor`: scene generator and CI build entry point.
- `Packages/manifest.json`: URP and UGUI dependencies.
- `ProjectSettings/ProjectVersion.txt`: pinned Unity editor version.
- `.github/workflows/android-build.yml`: Android CI pipeline.

## Known stage-1 limitations
- No zombie AI, weapon system, GPS, ARCore, accounts, online backend, multiplayer or final art yet.
- GPS/AR are deliberately postponed until the base Android app and touch gameplay are verified.
- The first scene is a visual greybox for validating installation, input and camera behavior. The final URP renderer asset, lighting profiles and high-quality art direction will be locked in during the visual-production milestone after the first APK is verified.
