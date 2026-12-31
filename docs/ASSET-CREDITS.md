# Asset Credits & Provenance

All assets in **Echoes of Tomorrow v1.0** are either original project assets or locally generated with no third-party proprietary or leaked game content.

## CC0 Realistic PBR 3D Models (`assets/realistic/`)
All 26 models sourced from [mintdotgg/free-3d-models](https://github.com/mintdotgg/free-3d-models) under **CC0 1.0 Universal (Public Domain)** — commercial use allowed, no external attribution legally required (credited here for full provenance):
- **Skyscrapers & Buildings:** `skyscraper_futuristic.glb`, `skyscraper_deco.glb`, `apartment_tower.glb`, `apartment_modern.glb`, `apartment_deco.glb`, `shop_retail.glb`, `shop_pharmacy.glb`, `garage_repair.glb`, `cinema_modern.glb`
- **Vehicles:** `car_suv_red.glb`, `car_suv_black.glb`, `car_coupe_cyber.glb`, `car_van_white.glb`, `car_police.glb`, `car_sedan_silver.glb`
- **Environment & Street Props:** `tree_pine.glb`, `street_lamp.glb`, `traffic_light.glb`, `park_bench.glb`, `trash_can.glb`, `planter_cube.glb`
- **Characters:** `char_man.glb`, `char_arjun.glb`, `char_maya.glb`, `char_police.glb`, `char_shopkeeper.glb`
- **Walk-In Interiors:** `cafe_interior.glb`, `clinic_table.glb`, `clinic_monitor.glb`, `archive_lobby.glb`

## Original 3D Models (`assets/models/`)
- `sedan.glb`, `character.glb`: Echoes project procedural assets (`tools/generate_models.py`, `tools/generate_character.py`). No external attribution required.
- `alloy.glb`: Original five-spoke alloy wheel, Echoes project v0.52 (`tools/build_rim.py`, Blender 4.3.2). No external attribution required.
- `courier.glb`, `linden.glb`: Original courier backpack and tree, Echoes project v0.69 (`tools/build_field.py`, Blender 4.3.2). No external attribution required.
- `cabin.glb`: Original static sedan cabin interior, Echoes project v0.70 (`tools/build_field.py`, Blender 4.3.2). No external attribution required.
- `field_actor.glb`: Original parametric character head/jacket mesh, Echoes project v0.72 (`tools/build_actor.py`, Blender 4.3.2). No external attribution required.

## Original Textures (`assets/`)
- `asphalt.png`, `concrete.png`, `grass.png`, `masonry.png`, `metal.png`: Original procedural textures generated for this project.

## Audio & Voice Narration (`assets/`, `assets/voices/`)
- `ambient.wav`, `rain.wav`, `score.wav`, `step.wav`: Original synthesized audio loops and effects.
- `street.wav`: Original AI-generated city ambience (OpenAI Sound, v0.71, faded/resampled with FFmpeg).
- `arjun.wav`, `maya.wav`, `chapter0.wav`–`chapter5.wav`, `legacy0.wav`–`legacy11.wav`: Original AI-generated speech (OpenAI Sound, v0.72–v0.74, trimmed/resampled with FFmpeg).
- `assets/voices/*.wav` (34 clips, v1.0): Locally synthesized offline speech generated via Windows SAPI (`System.Speech.Synthesis`, `Microsoft David Desktop` / `Microsoft Zira Desktop`, 16 kHz mono 16-bit PCM) via `tools/generate_voices.ps1`. Lip-sync loudness envelopes computed in `game/voice_curve.gd`. No paid API or external audio source used.

## Localization Font
- Uses system-installed Unicode font (`Nirmala.ttf` on Windows, Noto Sans Devanagari fallback on Linux) at runtime when Hindi (`hi`) or Gujarati (`gu`) is selected. No font files are redistributed inside the repository.

## Engine
- Godot Engine 4.8 (`gl_compatibility` renderer). See `docs/GODOT-NOTICES.txt`.
