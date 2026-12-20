# DEAD ZONE: OUTBREAK

**The active game project is Godot 4**, located in `GodotProject/`.

The old Unity starter instructions previously shown in this root README are obsolete. The current project does not use Unity or GameCI.

## Open the game

1. Install Godot 4.3 or newer.
2. Open Godot Project Manager.
3. Import `GodotProject/project.godot`.
4. Run the project with F6/F5.

See [GodotProject/README.md](GodotProject/README.md) for controls, gameplay systems, project structure, and remaining release work.

## Continuous integration

The GitHub Actions workflow validates and launches the Godot project headlessly. It no longer attempts to build the repository with Unity.

**Android APK export is not configured yet.** It requires a Godot Android export preset, Android SDK/JDK configuration, export templates, and signing configuration. Do not add signing passwords or private keystores to the repository.
