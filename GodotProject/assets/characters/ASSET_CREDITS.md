# Third-party character assets

Character models are downloaded during the Android CI build from the official Poly Pizza API and stored under `GodotProject/assets/characters/quaternius/`.

- Creator: Quaternius
- Original pack: https://quaternius.com/packs/zombieapocalypsekit.html
- Poly Pizza bundle: https://poly.pizza/bundle/Post-Apocolypse-Pack-jg0We8Clu0
- Individual models used: Characters Sam (survivor) and Zombie.
- The pack page identifies the source models as CC0 / Public Domain.
- The Android workflow verifies the returned model licence metadata and the GLB binary header before packaging.
- No third-party asset files are committed to this repository; CI downloads them using the `POLY_PIZZA_API_KEY` Actions secret.

The pack contains animated characters and enemies, but it is stylized low-poly art, not photorealistic Call of Duty artwork. The assets are a substantial upgrade from the procedural capsule/ellipsoid prototypes; higher-fidelity art and on-device profiling remain separate future work.
