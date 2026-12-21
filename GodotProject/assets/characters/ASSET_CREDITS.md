# Third-party character assets

The Android build downloads the **Quaternius Zombie Apocalypse Kit** into this directory before Godot imports the project.

- Creator: Quaternius
- Source: https://quaternius.com/packs/zombieapocalypsekit.html
- License: CC0 1.0 (public-domain dedication)
- Pack description: 4 playable characters, 4 enemies, 2 dogs, 20 animations per playable character, environment and vehicle models.
- Original download folder: https://drive.google.com/drive/folders/1mWP6sCHun7OUMHQeDNZLrXTteXlzWg_t

The build keeps only GLTF/GLB character files whose filenames identify a soldier, survivor, player, zombie, infected, enemy, or character. Textures and binary buffers beside each model are copied with it. The game loads imported characters at runtime and retains the procedural fallback if no suitable asset is available.

CC0 source assets are stylized game-ready assets, not photorealistic military scans. They are a significant step beyond the hand-built capsule/ellipsoid prototypes, but should not be described as photorealistic Call of Duty-quality art.
