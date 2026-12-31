# Project-wide development rules
- Read README and docs before editing. Keep Godot as the primary runtime; no second game engine.
- Keep story state independent from scene rendering. Use stable event IDs, deterministic tests and versioned saves.
- Never import unlicensed assets or proprietary/leaked code. Record source, author, license, version and attribution for each asset.
- Prefer small working increments. Run headless import, tests and manual playthrough before claiming completion.
- Profile before optimizing; target 60 FPS only after selecting reference hardware.
- Next: validate prototype, split scene/controller modules, implement asset pipeline, then replace primitive art and add persistent NPCs.

v0.19: preserve procedural surface textures and vehicle details; validate appearance and compilation in Godot before release.
