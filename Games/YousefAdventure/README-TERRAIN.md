# Yousef Adventure — Arar-inspired Terrain

This change replaces the rendered neighborhood with a procedural northern-Saudi natural landscape only. It does not create buildings, roads, cars, street furniture, or decorative structures.

## Integration
- `ArarTerrainBuilder.swift` creates a 104 m × 104 m SceneKit terrain mesh with vertex color variation.
- `AdventureGame.buildWorld()` now adds the terrain and keeps the existing Yousef character, animation, customization, joystick, run/jump controls, and third-person camera.
- The player is grounded using `ArarTerrainBuilder.height(x:z:)`; the terrain uses the same deterministic height function.
- `COL_GROUND` is the named terrain collision surface. `TERRAIN_FALLBACK` is a safety floor below the terrain.

## Coordinate convention
SceneKit units are meters, +Y is up, and the player spawn is (0, terrainHeight(0, 5) + 0.04, 5). World bounds are approximately ±52 m.

## Performance
The main terrain is one indexed mesh (150 × 150 quads), with per-vertex colors and one physically based material. Distant ridge silhouettes are intentionally minimal. This avoids large numbers of individual terrain objects and draw calls.

## Export note
The world is generated natively at runtime in SceneKit; no placeholder USDZ or Blender file is included. This keeps the terrain editable in Swift and avoids claiming a USDZ export that has not been generated or validated.

## Build
The repository's `.github/workflows/build-adventure-ipa.yml` builds the `YousefAdventure` XcodeGen target and uploads an unsigned IPA artifact. The artifact still requires valid Apple signing/provisioning to install as a normally signed app.
