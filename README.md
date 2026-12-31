# Echoes of Tomorrow v0.74

Development build. Import project.godot with Godot 4.8 standard edition and press F5. Read PLAY.txt for controls. The Windows package is distributed separately. F11 toggles fullscreen. Losing application focus pauses active gameplay. The city clock, residents, traffic and guard pursuit progress persist across saves.

Run bash tools/test.sh or tools/test.ps1 with Godot on PATH. The Windows export requires the matching Godot 4.8 export templates. Engine notices are in docs/GODOT-NOTICES.txt.

## Historical development notes
Earlier entries describe prior versions and may no longer apply.

# Echoes of Tomorrow — Phase 1
Development prototype, not a finished game. Requires Godot 4.3+ (standard edition). Import project.godot in Godot Project Manager and press F6/F5 (F5 runs main scene). No external assets or dependencies required. Compatibility renderer selected for unknown hardware.

WASD movement, Shift sprint, mouse camera, F enter/exit car nearby, E interact at gold marker, 1/2 select branch at garage, F6 save and F9 load while game has focus, Escape toggle mouse capture. Follow five objectives. After the last objective, E toggles the future view. Save stores story state only, not position. Restart the game to start fresh.

The city uses procedural primitive meshes, not realistic production assets. Pedestrians are visual path prototypes, not intelligent NPCs. Vehicle movement is kinematic, not wheel physics. Future Echo is a two-branch proof of concept, not a full simulation.

Validation: run `godot --headless --path . --editor --import --quit` then `godot --headless --path . --script res://tests/test_state.gd`. Run the game in editor and manually test both branches, collisions, camera and saves. Godot was unavailable in the generation environment; runtime behavior and performance have not been verified.

## v0.2 development update
25 visual pedestrians, 25 simulated resident records, district employment and funds, rumor propagation, non-mutating ten-day forecast (T), changing sunlight and overcast lighting toggle (R). F6 saves story progress. City simulation is currently session-only and not yet linked to individual visual pedestrian behavior. Run tools/test.ps1 with the path to the Godot executable or tools/test.sh on Linux. Runtime validation remains pending.

## v0.3 — persistent citizens
- F6/F9 now save and restore story, district economy, citizen memories, rumors, weather and Future Echo mode. Uses a separate v3 save file; old saves are not migrated. Player/vehicle positions are not saved.
- G near a pedestrian displays that citizen's employment, trust and latest memory. Employment changes their simple walking route.
- Added JSON round-trip and invalid-save regression tests. Godot runtime execution remains required.

## v0.4 campaign prototype
After the five Awakening objectives, follow the gold markers for six additional authored chapter decisions. E opens a briefing; 1/2 selects an option. Y toggles the future view. Four ending labels are available. F6/F9 use a new v4 save; v3 saves are not migrated. This is a compact branching campaign prototype, not a full cinematic campaign. No external assets are bundled. Godot runtime validation remains pending.

## v0.5 Workshop economy
Press B near Arjun's garage to purchase a workshop ($100), near the east depot to buy supplies ($20), and near Maya to deliver supplies ($45 reward, +2 trust). Stock capacity is three. This repeatable loop persists in v5 saves; older saves are not migrated. Business regression tests are included, but Godot runtime execution is pending.

## v0.6 — Traffic and spatial persistence
Four autonomous prototype cars follow perimeter routes, brake for detected obstacles and use character-body collision. Saves retain player and car coordinates and car heading; existing v5 saves remain readable with fallback coordinates. Loading exits the vehicle. Coordinates are range checked, not checked for overlap with geometry. Traffic uses simple ray sensing, not a full lane or intersection planner. Runtime validation remains pending.

## v0.7 gameplay interface
- Live north-up minimap: white player heading, blue traffic, gold objective.
- Escape opens a pause menu with resume, save, load and quit.
- Space applies a stronger vehicle brake. High-speed side impacts reduce health; zero health returns the active actor to the safe zone.
- Health is saved in the existing v5-compatible save format; old saves default to full health.
- Runtime verification remains pending; no Godot executable is installed in the build environment.

## v0.8 — Title screen and streetscape
New game, continue saved game and quit options on startup. Simulation waits until a menu selection. Added procedural sidewalks, streetlights, trees and articulated-looking pedestrian meshes (not animated or realistic assets). Existing save format retained. Runtime verification remains pending.

## v0.9 combat prototype
Three hostile guards activate near the western district after the redevelopment choice. Q performs a short-range melee attack; H consumes a medkit for 40 health; J buys a medkit for $25 near the garage. Guard health and medkit counts persist in the existing save format. Old saves default to three active guards and one medkit. No combat animations or runtime verification yet.

## v0.10 — procedural animation and audio
Player, pedestrians and guards now use articulated primitive limbs with speed-dependent walking motion. Original synthesized engine loop and attack, impact and healing effects are included. M toggles audio mute. These are placeholders, not motion-captured animation or realistic recordings. Save format unchanged. Godot runtime validation remains pending.

## v0.11 — Driving model
Player driving now uses an arcade bicycle steering model with speed-sensitive steering, reverse steering, coasting, distinct forward/reverse speed caps, and reduced braking and steering grip in overcast weather (used as a wet-road proxy). The HUD shows speed in km/h. Existing saves are unchanged. This is not a suspension or tire simulation. `tests/test_drive.gd` covers acceleration, braking and steering; runtime execution requires Godot 4.

## v0.12 — Atmosphere
- Continuous four-minute day/night lighting cycle with sky and ambient color changes.
- R toggles local procedural rain and overcast lighting; existing wet-road handling remains active.
- Streetlamp meshes glow at night (emissive material, not individual light sources).
- Compatibility renderer retained. Particle rendering and lighting require Godot runtime verification.

## v0.13 — Walk-in venues
Three open-front buildings: Meridian Clinic ($15 full heal), Public Archive (lore), Community Cafe (district statistics). Walk inside and press V. Blue minimap markers identify venues. Existing save schema retained. Runtime verification pending.

## v0.14 — Citizen routes
Citizens now follow deterministic central sidewalk routes at walking speed. Employment changes route length; citizen inspection includes a time-based activity label. This is not full navigation or a simulated workplace. Added route bounds regression test. Existing save format unchanged. Runtime verification requires Godot 4.

## v0.15 — Outer districts
Expanded the world from 120 × 120 m to 200 × 200 m. Added procedural industrial, residential, park and market scenery, district HUD labels, scaled minimap and expanded save bounds. Existing missions and traffic remain in the central district. No external assets or runtime validation.

## v0.16 — District jobs
Four repeatable jobs in the outer districts. Press K within five metres of a purple marker to accept a job, then K at the orange destination to collect $35–50 and one trust point. Only one job can be active. Active job and completed count persist; old v5 saves default to no job. Regression test included; Godot runtime execution pending.

## v0.17 integrated update
P purchases property near the market, residential and industrial job markers. Owned properties generate income on district ticks and are saved. Added generated asphalt texture, ambient synthesized drone, material reuse, throttled minimap redraw, speed-dependent traffic lookahead, smoothed pedestrian movement and a short chapter camera transition. These are prototype improvements, not realistic asset integration or full cinematics. Original generated assets only. Windows export preset and `tools/build-windows.ps1` require Godot 4 and matching export templates installed locally. No executable or runtime validation is included.

## v0.18 — Multi-stage district missions
Each district job now requires a midpoint checkpoint before final delivery. The orange marker and minimap update automatically. The HUD displays objective progress; checkpoint state persists in saves. Older active jobs resume at checkpoint one. Runtime verification is pending.

## v0.19 — procedural surface and vehicle detail
Original generated concrete, grass and metal textures are applied to selected city surfaces using triplanar mapping. Cars now have cylindrical tires and front/rear light geometry. These are stylized procedural assets, not photorealistic or imported models. No runtime verification was possible. Save format unchanged.

## v0.20
Traffic uses three forward rays, clearance-based speed, corner slowdown and wet-weather speed limits. Added traffic policy regression test. Runtime not verified.

## v0.21 — Pedestrian yielding
Citizens slow for nearby pedestrians and vehicles ahead, and limb animation follows actual movement. Citizen inspection shows waiting/walking. This is local yielding, not full pathfinding; opposing pedestrians can deadlock. Added policy regression test; Godot execution pending.

## v0.22 — Intersection policy and release automation
Traffic slows for alternating timed approach phases at route corners. This is a preliminary stop-line policy, not a complete intersection reservation system or visible traffic lights. Added regression test and manually triggered GitHub Actions Windows export workflow, gated on tests. Workflow has not been executed; matching export templates are required. Godot is unavailable locally.

## v0.22 hotfix
Explicit traffic variable and ray exclusion types address the reported Godot parser error. Runtime compilation has not been verified locally.

### Hotfix 2
Corrected all four ray-query constructor calls to pass the collision mask before the exclusion array. Runtime verification remains pending.

## Hotfix 4
All four ray query sites use a shared typed constructor helper. Static checks only; Godot compilation and runtime not verified. Extract into a fresh writable folder.

## v0.23 — presentation pass
Based on Hotfix 4, whose startup was confirmed by the user on Windows. F1 toggles the full diagnostic HUD; the default HUD is compact and includes a separate health bar. Characters now have rounded low-poly heads and limbs, hair, hands and shoes. These are procedural placeholder meshes, not realistic imported assets. New changes require Godot runtime verification.

## v0.24 — hardware-aware graphics
F2 cycles Low (default, shadows off, shorter camera range), Medium (shadows), High (shadows and 2x MSAA). Live FPS appears near the health bar. Vehicles have separate hood, trunk, roof, bumpers, mirrors and handles. These are procedural models. Runtime testing and performance measurement are required on the target PC.

## v0.25
Central buildings now have individual framed windows, sills, doors and roof trim. Residential buildings use an original procedural masonry texture. These are decorative, not enterable additions. Runtime and FPS not verified.

## v0.26
Visible phase-synchronized signal indicators and zebra crossings at four outer traffic junctions. Signals are decorative indicators, not independent intersection controllers. Runtime and FPS validation pending.

## v0.27
Added rolling procedural wheels, smoothed player steering, synthesized rain and footstep audio, guard line-of-sight checks, and short camera transitions for Arjun and Maya. Added a Blender GLB export helper (`tools/export_blender.py`); it requires Blender and an existing model. No external character or car models are bundled. These are incremental features, not professional cinematics or full NPC navigation. Runtime testing remains pending.

## v0.28
Guards remember the last visible player location for five seconds, investigate it, and return to their spawn when memory expires. Movement uses existing collision handling, not navmesh pathfinding. Engine pitch is bounded and uses absolute speed in reverse. Godot runtime verification pending.

## v0.29 — Guard navigation
Guards probe three parallel rays per candidate heading, choosing forward travel or a local detour around obstacles. Loading a save resets transient guard pursuit and restores guard positions to their posts. This is local steering, not global pathfinding; runtime testing remains pending.

### v0.30 — Pedestrian circulation
- Four-point sidewalk loops separate inbound and outbound pedestrians, replacing head-on out-and-back routes.
- Route target speed reduced to 1.2 m/s so the existing 1.5 m/s movement policy can catch up after yielding.
- Citizen activity labels now use the same noon/midnight cycle as lighting.
- Route regression tests cover corridor bounds, loop continuity and activity clock. Godot execution remains unverified in the packaging environment.
- This is local circulation, not full navigation or physical home/work simulation.

## v0.31 — Front wheel steering
Front wheel pivots now steer with the same speed-dependent angle used by the arcade bicycle model. Rear wheels remain straight and all tires continue rolling. Added steering regression assertions. This is visual steering, not physical suspension. Godot runtime verification pending.

## v0.32
Original 16-second ambient musical score with loop playback and existing M mute control. Synthesized music, not recorded orchestral audio. Runtime verification pending.

## v0.33 — Mission presentation

Chapter briefings and the Arjun/Maya encounters now display timed subtitle panels and eased camera transitions. Enter dismisses the panel; successful choices and loading saves clear it. Camera shot is checked for obstacles. These are in-engine briefings, not fully animated cutscenes. Runtime verification pending.

## v0.34
Vehicle body now visually pitches during acceleration/braking and rolls during steering, with bounded angles and gradual recovery. Wheel pivots and collision remain independent. Cosmetic only, not physical suspension. Added body lean regression assertions; Godot runtime not available for execution.

## v0.35 — Original sedan mesh
Includes an original low-poly GLB sedan shell with sloped glass, tapered body and roof. Integrated with existing animated wheels, lights, suspension and collision; primitive fallback retained. `tools/generate_models.py` regenerates the asset using Python, NumPy and trimesh (not required to play). Asset is original, not extracted from GTA. GLB geometry validated; Godot runtime not verified.

### v0.36 — Character asset integration
Original GLB torso/head with jacket, collar, neck, ears, eyes, nose and mouth. Existing animated arm/leg pivots and collision shapes remain unchanged. Jacket color is assigned per actor. Procedural fallback remains available. Regenerate using `python tools/generate_character.py` (trimesh and numpy required only for regeneration). Low-poly, not photorealistic. GLB geometry checked; Godot runtime not verified.

## v0.37 internal
Independent guard attack cooldowns and procedural player/guard strike animations. Guard combat timers reset on load. Runtime verification pending.

## v0.38 — Rendering resource optimization
Shared box meshes by dimensions, quality-dependent rain particle counts (250/500/900), and bounded directional shadow distances. No measured FPS improvement claimed; runtime verification pending.

## v0.39
Garage vehicle repainting: park near Arjun, stand near the car and press F3. Five paint colors, $20 per change, saved with existing v5 saves. Runtime verification pending.

### v0.40
F4 at Arjun’s garage cycles five free jacket colors, including sleeves. Outfit selection persists in v5 saves; older saves default to the original jacket.

### v0.41 — Save resilience
Writes saves to a temporary file, checks write status, preserves the previous save as a backup, and attempts backup recovery when the primary is missing or cannot parse as a dictionary. Runtime verification pending.

### v0.42
Vehicle impact damage uses horizontal speed and collision angle, with a 40-point cap. Added regression cases. Runtime not verified.

### v0.43
Added sprint stamina, exhaustion recovery threshold, vehicle/rest recovery, HUD feedback and speed-based footstep cadence. Stamina resets on load and respawn.

### v0.45 — Navigation assistance
Personal vehicle marker, distance to parked car, bounded map markers and dotted direct objective guidance. The dotted line is a bearing, not a road route.

### v0.46
Minimap now selects a weighted grid-road route with short access legs. This is not obstacle-aware GPS. Runtime verification pending.

### v0.47 — Telegraph enemy attacks
Guard strikes now have a 0.3-second windup and recheck range, line of sight and vehicle state before applying damage. Loading resets pending strikes. Runtime validation pending.

### v0.48 development checkpoint
Godot 4.8 on Linux passed tools/test.sh. The scene test uses an isolated save and moves the player directly to objectives. It covers vehicle entry and exit, four ending paths, completed campaign reload and backup recovery. Windows x86-64 export succeeded. Linux Godot loaded the executable's embedded pack headlessly. Windows gameplay, rendering, audio and frame rates still require live validation. The earlier sections describe historical versions.

### v0.49 development checkpoint
The skyline, road markings and crossings use shared MultiMesh batches. Future Echo structures are translucent projections with no collision, so switching timelines cannot trap the car. Sky, fog and window materials respond to the scene lighting.

For a rendered benchmark the exported executable accepts `-- --benchmark`. It starts an isolated new session, rotates the camera at spawn for ten seconds per quality/weather combination after warmup, then exits. The user data folder receives benchmark.json and six PNG captures. The JSON records CPU, GPU, viewport, VSync, average FPS and 99th percentile and maximum frame times. A stationary camera orbit does not measure worst-case driving performance. Headless mode only exercises the scenario transitions and skips measurements.

### v0.50 combat checkpoint
After the garage decision, nearby guards can relay the player's last sighting to allies within 14 metres. Allies search for three seconds. Press C during a strike warning to spend 20 stamina and stagger one attacker for 1.5 seconds. Use Q to follow up. A missed block leaves a short recovery window. The closest visible guard in reach takes priority for melee.

### v0.51 traffic checkpoint
Four vehicles use separate inner and outer circuits with curved corners. All nine junctions have signals. Cars check the crossing halfway along each straight and the next corner. Pedestrians in the lane now affect braking even without physics colliders. Guards start off the road. The road test places a pedestrian ahead of a car, removes the obstruction, then runs traffic for 130 simulated seconds at 30 physics ticks per second with the rest of the gameplay controller stopped.

### v0.52 actor and vehicle visuals
Characters have articulated elbows and knees with individual stride phases. The sedan has working brake lights and coordinated paint on the body, roof and mirrors. Original five-spoke alloy wheel by the Echoes project, v0.52, generated with Blender 4.3.2 from tools/build_rim.py. This project asset uses no third-party geometry and has no external license or attribution requirements. Sidewalk elevation now follows the pedestrian routes. Visual review used an offline Blender export of the Godot geometry.

### v0.53 campaign checkpoint
Each of six chapters now requires two operations before its decision. Follow the gold marker, use Y to switch years and press E to investigate. Vehicle transfers require a near stop in the driver seat. L recalls the latest two findings. F6 and F9 preserve the current step. Earlier v5 saves retain completed choices and begin the next unfinished chapter at its first operation.

The scene test places actors at mission sites directly. It checks progression, save recovery and all endings without measuring driving difficulty or route accessibility.

### v0.54 navigation
Walking and driving routes use separate one-metre grids built from static box colliders. Driving favors paved roads. N switches between an active district job and the story. Vehicle missions lead to the parked car before directing the driver to the transfer. The access test sweeps collision shapes along planned paths. It excludes moving actors and does not simulate steering, traffic or combat.

### v0.55 parking and impacts
At speeds up to 18 km/h, front and rear clearance sensors report obstacles and pedestrians within three metres. STOP appears below 45 cm. These warnings do not apply the brakes. Press F when stopped to exit through a clear side of the car. A body-sized sweep checks for low walls and other vehicles. Glancing collisions retain forward movement, while direct impacts stop the car even during the damage cooldown.

### v0.56 property management
O cycles five locations and shows a green route. N returns to the previous route. P buys the nearby site. U invests six days of base income to double future income once. Upgrades and progress toward the next 30-second payout survive saving. Market ownership raises workshop delivery revenue to $55 and warehouse ownership reduces supplies to $12. Visit the owned cafe or clinic on foot with V for stamina or treatment.

### v0.57 story checkpoints
The game writes a rolling checkpoint after each completed opening objective, investigation, equipment transfer and chapter choice. Restore checkpoint is available at the title screen and in the pause menu. A new playthrough replaces the checkpoint at the first completed objective. Continue saved game, F6 and F9 use the separate manual slot. Each slot has a backup. Use F6 for free-roam progress between objectives.

### v0.58 after the ending
Each ending opens one follow-up mission. Follow the gold marker in 2065 and investigate on foot with E. Switch to 2045 with Y and visit the second marker to change the outcome. Return to the original site in 2065 to see its status. The two steps create separate checkpoints. Completing the intervention awards five trust once and unlocks a permanent benefit for that playthrough. E replays the epilogue after completion.

### v0.59 resident conversations
Approach a resident on foot and press G to talk. Use G again to hear older memories. Residents distinguish eyewitness accounts from news passed along by neighbors. During a conversation with a job seeker, press I to spend $30 on training and create a job. This awards one district trust point and 15 personal trust points up to the resident cap, then writes a checkpoint. Job seekers become less common as the district reaches full employment.

### v0.60 camera
While driving, Z cycles standard, close and wide follow distances. Hold X to look behind. Mouse movement delays automatic recentering for two seconds. Forward driving gradually turns the camera with the car. Reverse keeps the chosen angle. The view angle and chase mode persist in both save slots. Camera collision uses a swept sphere. Dialogue, chapter briefings and endings use different camera paths.

### v0.61 settings
Settings is available on the title and pause screens. Back saves graphics quality, mouse sensitivity, master volume, automatic chase camera, inverted vertical look and reduced motion to user://preferences.cfg. Reduced motion disables scripted camera movement and speed zoom while keeping the captions. F2 also remembers the graphics preset.

### v0.62 controllers
Xbox-style labels are used. Move or steer with the left stick and look with the right. A interacts, Y enters or exits the car, LB switches year, RB talks, and D-pad left/right selects story options. On foot use X to strike, B to block and hold the left stick button to sprint. D-pad up heals and down handles jobs. In a car use RT/LT for forward/reverse, B to brake, X to cycle views and hold the right stick button to look behind. Start pauses. B dismisses cinematics. Hold Back/View to see additional actions including trade, properties and evidence. Disconnecting the active controller pauses gameplay.

### v0.63 field journal
Press Tab during play or select Field journal from the pause menu. Use left and right arrows, the D-pad or the page buttons to browse. Close with Escape, B or the Close button. The journal pauses simulation and returns to the screen it opened from. Pages are reconstructed from saved story progress, including completed chapter decisions, evidence, cash and trust changes, and the ending intervention.

### v0.64 recovery
Recover player and car in the pause menu moves both to the nearest clear bay. Six locations are checked for obstructions, pedestrians and nearby guards. Defeat restores health and stamina. Leaving the map or requesting recovery preserves current health. The player returns on foot with the car nearby. Cash, story decisions, current investigation and district job progress stay intact. Recovery does not load or overwrite a save.

### v0.65 city time
One full day lasts four minutes. Each 30-second shift advances employment and property payouts. T forecasts the next ten shifts. Saves include the city clock, traffic signal timer and the positions and facing directions of all 25 residents. Earlier saves reconstruct city time from completed shifts and the payout timer. Traffic vehicles retain road position, heading, speed and route progress. The four aftermath signs now use the correct world coordinates.

### v0.66 encounter continuity
Manual saves and automatic checkpoints retain guard locations, search targets, cooldowns, stuns, stamina and exhaustion. Reloading cancels pending strikes. Older saves without encounter data still reset guards to their home positions. Both test runners discover tests/test_*.gd and treat engine error output as a failure.

### v0.68 Future Echo
Use T before choosing the garage policy or after both operations in a chapter. The journal compares both outcomes using copies of current story and city data. In 2065 each chapter adds a non-solid landmark based on the chosen option. See docs/STATUS.txt for remaining work.

### v0.69 Quiet approach
Hold Ctrl on foot for quiet movement. Q from behind within two metres disables
an unaware guard. Rain limits initial detection. Squad alerts override concealment.
The pack and twelve trees are decorative and have no separate collision.
Original assets courier.glb and linden.glb by Echoes project, v0.69, supplied
for project use with no external attribution. Rebuild with Blender 4.3.2
using blender -b -P tools/build_field.py. No external models or textures used
for these two meshes.

### v0.70 The missing manifest
A fifth district route uses both years. See PLAY.txt for directions.
Original project asset cabin.glb v0.70 by the Echoes project, supplied for
project use without external attribution. Rebuild with Blender 4.3.2 using
blender -b -P tools/build_field.py. The cabin is static, with no seated driver.

### v0.71 Rescue service
Shared-keyboard support drone, first aid and guard interruption. Charge persists
in saves. F7 toggles local control per session. No networking.
Traffic now anticipates pedestrians moving into the lane up to 1.5 seconds ahead.
The clinic, archive and cafe use original procedural fixtures. The street.wav
asset is original AI-generated city ambience created with OpenAI Sound for this
project, faded and resampled with FFmpeg, v0.71. No external attribution required.

### v0.72
The new field_actor.glb is an original parametric head, jacket and trim by
the Echoes project. Rebuild with blender -b -P tools/build_actor.py in
Blender 4.3.2. The older character.glb remains for historical tooling.
Arjun, Maya and chapter0 through chapter5 WAV clips are original AI-generated
speech using OpenAI Sound for the game, trimmed and resampled with FFmpeg.
These project assets have no external attribution requirement. The opening
voices cover selected lines and the decision prompts have short narration.
Character mouth motion uses a 24 Hz loudness envelope. There is no phoneme rig.
Host and Pilot launchers use direct ENet co-op. See PLAY.txt for restrictions.
For local testing run godot --headless -s tools/network/link_test.gd -- --host
then in a second process use the same command ending in --pilot 127.0.0.1
instead of --host. Run them within eight seconds of each other.

### v0.73
Added neck tracking, dialogue nods and ankle animation. The pilot radar now
shows facing, alert state and stun countdown. The packet format changed,
so use matching builds. Stale commands clear after 350 ms, with control
returned to the host after two seconds without pilot input packets.
The two-process test covers pause, rearming controls, healing and release.

### v0.74
The title screen supports hosting and joining on a trusted private network.
F8 approves the current request and F10 rejects or disconnects it. Approval
does not authenticate identity or encrypt traffic. Match versions on both ends.
The police record interaction has persistent clearance and recharge timers.
Older saves default both timers to zero. Four ending camera paths use the
existing camera obstacle checks. Twenty-five residents use five accessory
styles and varied proportions. The original AI narration in legacy0.wav to
legacy11.wav was generated for this project using OpenAI Sound and split
with FFmpeg. Clips 0–3 cover endings and 4–11 cover both legacy steps for
each ending. No external attribution required.
