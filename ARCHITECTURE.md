# Usually Timeless Doors architecture

The owner approved the Stage 0 foundation, Stage 1.1 movement, and Stage 1.2 interactions including the UI readability refinement. The owner manually reviewed and explicitly approved Stage 1.3. The owner manually playtested and explicitly approved Stage 1.4, with a visual observation about possible overlapping surfaces in its lab. The owner approved the refined Stage 2.1 artistic direction and Pixel Operator typography after playtesting the separate development prototype. Introduce future components when an approved stage first needs them.

## Project organization

Keep a feature's scenes, attached scripts, and feature-specific resources together. Put reusable assets in the shared asset folders and keep mode-specific assets with their owning feature until a second consumer needs them.

| Path | Responsibility |
| --- | --- |
| `scenes/bootstrap/` | Temporary project entry point and launch confirmation. |
| `scenes/development/` | Development-only scenes for exercising features independently. |
| `scenes/app/` | Future application root. Mounts the selected mode, owns navigation to and from the menu, and passes settings to the active session. |
| `scenes/shared/player/` | Reusable player scene. The body owns motion and collision, the camera rig owns view orientation, and the camera's ray queries nearby targets. |
| `scenes/shared/rendering/` | Shared world display, render profile, and presentation and unlit palette shaders. |
| `scenes/shared/recovery/` | Environment-scoped recovery rules and a window-resolution fade and hold overlay. |
| `scenes/shared/transitions/` | Reusable screen fades and scene-change presentation. |
| `scenes/shared/audio/` | Reusable sound playback helpers, spatial emitters, and ambience components as needed. |
| `scenes/ui/` | Reusable interaction indicator and future main menu, pause screen, and settings UI. Mode-specific text and prompts belong with their modes. |
| `scenes/timeless_doors/` | Primary session, environment scenes, door appearance and destination rules, progression, and endings. |
| `scenes/doorless_times/` | Separate session, house scene, scripted visitors and escalation, collapse, and ending. |
| `resources/settings/` | Shared defaults for audio, graphics, mouse sensitivity, and field of view. Use Godot's input actions for control bindings and `user://` for local preferences when persistence is implemented. |
| `assets/` | Reusable materials, shaders, models, textures, and audio. Keep sound effects, ambience, and future owner-supplied music in separate subfolders under `assets/audio/` when assets arrive. |
| `tests/` | Dependency-free GDScript checks, including a graphical extension to the headless rendering suite. |

## Planned scene hierarchy

```text
App
├── ModeHost
│   └── ActiveSession (TimelessDoorsSession or DoorlessTimesSession)
│       ├── WorldHost
│       │   └── ActiveEnvironment
│       └── Player
│           └── CameraRig
│               └── Camera3D
│                   └── InteractionRay
└── UILayer
    ├── Menu or Pause UI
    └── TransitionOverlay
```

The application root selects one mode and frees its session on return to the menu. Each session owns its own temporary state and decides which environment or ending comes next. A session can keep the player alive while swapping the environment beneath it. The session requests shared transition presentation through the application root. Doorless Times owns its timed events and its ending, without any dependency on the Timeless Doors graph or progression state.

The Stage 1.1 player uses a `CharacterBody3D` with a capsule and child camera rig. Physics ticks sample Godot's movement actions and resolve acceleration, braking, gravity, and collisions. The rig applies mouse rotation as input arrives. Godot interpolates the body position between physics ticks and the rig inherits that position while applying its own rotation directly. This keeps movement aligned with physics and avoids adding smoothing delay to mouse look. [Godot interpolation guide](https://docs.godotengine.org/en/4.7/tutorials/physics/interpolation/advanced_physics_interpolation.html)

Stage 1.2 validates the existing capsule, ground contact, wall sliding, and camera near-plane clearance against the test geometry. The approved movement and camera values carry forward.

Use ordinary scenes and nodes for objects with a lifetime or behavior, and Godot resources for editable definitions and defaults. The session owns mutable visit history and progression. Connect local signals at the scene that owns both sides, and pass specific references or values when creating a node. Compose these pieces with the scene tree. An autoload needs a demonstrated lifetime requirement beyond that of the application root.

For future audio, let environment scenes own spatial emitters and ambience settings. Keep mix controls shared at the application level when the scheduled audio work starts. Supply music through its own bus and integration points at the scheduled stages. The owner supplies all tracks.

## Interaction

The camera's `InteractionRay` samples the first hit each physics tick, up to the exported 2.5 m default measured from the camera to the hit surface. The player capsule is excluded. Layer 1 is the default solid geometry layer and layer 2 can hold dedicated interaction colliders. Any first hit blocks objects behind it, including hits on disabled interactables. Include any other blocking geometry layers in the ray mask when authoring a scene. [Godot RayCast3D](https://docs.godotengine.org/en/4.7/classes/class_raycast3d.html)

Attach an `Interactable` child named `Interactable` to the relevant physics body or area, set its label and availability, and connect its `interacted` signal to that object's own behavior. The ray rechecks eligibility on the physics tick when it consumes an InputMap press, skips key echoes, and clears the target and any queued presses when gameplay input is disabled. The player supplies that input state from mouse capture. Future menus can release capture to suppress interaction.

The separate indicator scene listens to the ray's `prompt_changed` signal and reads its displayed keyboard binding from InputMap. The test scene wires the signal directly. Future game scenes can choose their own presentation and refresh the prompt when applying new bindings. InputMap actions also support future movement customization. Stage 7.3 will own persistence and expose only display capabilities supported on the current platform.

Temporary development overlays use window-resolution canvas items with a 1152 × 648 layout reference. Anchors keep the aiming dot centered and give labels room to wrap at different aspect ratios. Godot keeps HiDPI support enabled. The rendering lab mounts these overlays on the root canvas so screen-space text stays sharp at the window's output resolution. [Godot multiple-resolution guide](https://docs.godotengine.org/en/4.7/tutorials/rendering/multiple_resolutions.html)

## Shared retro rendering

Either session can instance `retro_display.tscn` as a full-rect control and mount its environment and player under `Surface/World`. This SubViewport owns the 3D world, the active camera and its physics ray. Its SubViewportContainer routes input to the player, whose mouse look uses physical screen motion. Put screen-space indicators in a CanvasLayer on the outer viewport and connect the same prompt signal as in the interaction scene. Resizing the render target keeps the player, physics world and camera alive.

`RetroProfile` is an Inspector-editable Resource. Assign a profile to the display and call `refresh()` after changing its values. Duplicate a shared profile first if changes should belong to one session. The display recalculates on window or layout changes. Presets target 240, 360 (default), or 480 internal rows, capped at the output height. Native uses both output dimensions. Width is rounded from the actual output aspect ratio. An explicitly sized viewport keeps these targets independent of window resolution and the engine's 3D scale limits. Nearest sampling fills the window. At fractional scales, adjacent source pixels may occupy different numbers of output pixels.

The normal path draws the world once and presents its texture directly. Optional canvas shading runs on that same presentation draw with no screen copy. Quantization rounds each RGB channel to 32 levels by default (configurable from 2 to 256). Ordered dithering uses a fixed 4 × 4 Bayer pattern anchored to internal pixels and also works independently. Quantization defaults on and dithering defaults off. Materials can use nearest-filtered low-resolution textures and flat faces. The lab uses two original 16 × 16 textures and ordinary Godot materials. Distance fog defaults on. Assign the active Godot Environment to the display and call `refresh()` to apply the profile. Use a profile override to disable fog and author its color and density in the Environment resource. Vertex snapping and affine texture distortion are outside this implementation.

For a strict-palette environment, author opaque surfaces with `palette_flat.gdshader`, choose one of the four approved inks for each surface and background, use neutral tonemapping, and disable environment fog and color adjustments. The material ignores lighting, shadows and fog. Enable `preserve_palette` on that environment's display profile. It disables distance fog, supersedes both optional color effects, and maps the final world sample to the nearest of the four exact RGB values. This corrects single-byte framebuffer rounding even on flat surfaces. Other environments use the ordinary profile. The graphical test checks every window pixel in an isolated four-swatch scene. Screen-space UI is composed separately.

Compatibility is the renderer for all three desktop targets. The shaders use ordinary canvas and spatial features. Validate actual output on each target GPU before release, especially for exact RGB values. The lab supplies no frame-time or power benchmark.

## Advanced movement and recovery

The player retains the approved walk, camera, and collision dimensions. Left Shift selects a 5.5 m/s sprint target while held, with the same normalized movement input and acceleration or braking. A fresh Space press queues one jump on a grounded tick. Jump velocity derives from configured gravity and the target height of 0.8 m. Air control defaults to 35% of the ground response, with horizontal momentum carried when releasing directional input in the air. The controller uses Godot's grounded movement, 0.25 m floor snap, constant slope speed, wall blocking, and stationary slope stopping. The 45° walkable limit is configurable. Small discontinuities within snap range can be followed downhill. Upward steps and abrupt ledges require suitable geometry or a jump. The recovery and jump defaults assume upright environments with downward gravity.

Mount an `EnvironmentRecovery` under the active world and assign its player and ordered child markers. The first valid marker is the safe entry. Author markers upright and slightly above clear, walkable floor. The component skips foreign, obstructed, out-of-bounds, or unsupported markers, then checks again at the fade midpoint. A missing usable marker produces a diagnostic and leaves the player where they are. Recovery restores the marker's position and yaw, levels the camera, zeroes velocity, and resets interpolation. Use one active recovery component per player. A future session should swap its recovery policy together with the environment during a door transition.

The `recover` InputMap action requires a two-second hold and captured gameplay input. A release or loss of gameplay input cancels it. The automatic rules independently check local vertical bounds and a continuous descending airborne interval of three seconds. An environment can change the bounds or threshold or turn either rule off. After an automatic attempt, recovery rearms once the player is grounded within the bounds. The overlay uses window-resolution canvas items, displays hold progress, and fades through black over about half a second. Movement and interaction pause during the fade. The component repositions the existing player in the same scene, so the session retains ownership of progression, door connections, visit history, and endings.

## Opening room integration

`scenes/timeless_doors/environments/opening_room.tscn` owns the shell, the single light, the closed door geometry and the environment recovery policy. Its `Recovery/Entry` marker serves both arrival and safe recovery. It is at local `(-0.36, 0.06, 1.55)` with yaw −8°, aimed toward the door. The room's vertical safety bounds are −1.0 to 3.5 m. Manual hold, fade and prolonged-fall recovery use the shared defaults of 2 s, 0.5 s and 3 s.

`scenes/timeless_doors/opening_room_preview.tscn` is the direct review entry. It composes the room, shared player, retro viewport and full-resolution recovery overlay. It binds the player and overlay to the room's recovery policy. Its local profile starts at 360p with 32-level quantization on and dithering off. It disables distance fog for this compact interior. Keys 1–4 live on this review wrapper.

The future session can mount the same room under its world host and place the existing player at the entry marker. The marker supplies only a pose. The door's left-side `Door/Hinge` pivot carries the leaf, leaf collision, rails and handle. The frame stays on the room side of that boundary. Stage 2.2 uses static geometry and existing recovery signals.

## Opening sequence and input handoff

`scenes/timeless_doors/opening/opening_sequence.tscn` composes the approved room preview and the full-window memory canvas. The memory layer owns answer input and presentation. It fades in over 0.50 s, animates each YES refusal over 0.34 s, dismisses the text over 0.38 s, and fades the opaque shade over 1.00 s. A queued NO confirmation resolves on the next process step. A YES attempt in the same input batch cancels it. During rejection the selection cannot confirm, and held keys and echoes cannot substitute for a fresh press.

The host locks the player before its initial capture and suspends automatic and manual recovery. The opaque shade stays up through text dismissal. At the end of the room reveal the host discards pending input, resumes recovery and unlocks gameplay. The pointer is captured when the window has focus. Directions held at handoff must be released before movement resumes. Jump and ray interaction accept fresh presses. The shared recovery component likewise requires release of a held recovery input before it can arm again.

The host's `door_available` state changes once per completed reveal and emits `door_availability_changed`. A future door system can read that state on initialization and listen for changes. The room still uses its solid authored leaf and has no production interaction attached to it. The host's `restart_opening()` explicitly re-covers the room, resets the pose to the entry marker, and starts the question again. A future normal-ending return should call this boundary. Ordinary recovery uses the same pose without restarting the sequence.

## Future Timeless Doors routing

Handcraft each environment as an enclosed or spatially self-contained interior. The session resolves authored door links and eligible randomized destinations independently of scene coordinates. Views and transitions must preserve uncertainty about the exterior, the overall structure, and how environments physically relate to one another.

1. Give each environment, exit and arrival point a stable authored ID. A route identifies an environment and a named arrival marker, so a room can have many entry points and exits. Model arrivals and departures independently. Two ordinary doors need no reciprocal connection, and a route may revisit a room through a different marker.
2. Let the Timeless Doors session resolve a traversal request. Fixed routes declare explicit destinations or ending events. For dynamic routes, filter an authored pool by hidden progression conditions, then choose among eligible destinations with a session-owned random generator. Use recent visits to reduce repetition, while keeping revisits possible. Make empty-pool behavior explicit and cover it with tests so a progression gate cannot strand the player. Supply a known seed in tests to reproduce a route selection.
3. Keep destination selection separate from the shared transition overlay. A session resolves and verifies the destination scene and arrival marker before replacing the active world. Hold input or reject duplicate requests during the swap, position and orient the player at the marker while covered, and record the visit after successful arrival. On a load or marker failure, keep the current world available, report the error, and restore control. This supports black doorways, invisible teleportation, and spatial illusions with one active environment at a time.
4. Gate access to the final corridor through the primary session's hidden progression conditions. The ordinary side doors use dynamic routing. The fixed `TO TIME` door starts the normal ending and returns the player to the wooden room in the same mode with an explicit opening-sequence restart. The player can repeat the loop indefinitely.
5. Give the subtle hidden entrance a fixed route and its own appearance. Give its return door a fixed corridor arrival point at the entrance. Only the separate progression door inside requests the hidden ending, which finishes the primary session and returns to the main menu. Validate that the environment's materials, lighting and post-processing preserve exactly `#FCF434`, `#FFFFFF`, `#9C59D1`, and `#2C2C2C`.

[GAME_DESIGN.md](GAME_DESIGN.md) governs the exact player-facing text, atmosphere, and ending behavior for both modes.

## Testing and performance

Use the installed Godot editor for headless import and script parsing, then start the configured main scene and run the smoke test. The smoke test instantiates the configured scene and checks that its launch label is visible in the scene tree and contains the expected text. It exits with a nonzero status on failure. The repeatable commands are in [README.md](README.md). Headless checks cover load and execution. Verify composition, graphics, controls, and audio in an actual game window when the relevant features exist.

Add deterministic checks alongside future routing, progression, spawn, and lifecycle code. Use small test-only scenes or data when needed and keep test entry points separate from the game startup path. Before an export is approved, test the packaged build on its target OS.

Keep Compatibility as the baseline for lightweight, retro low-poly visuals. Use core Godot 3D features, author geometry and lighting deliberately, and profile representative scenes on Apple Silicon and ordinary desktop hardware before adding costly effects. Godot-native scenes, resources and signals keep the project editable in one toolchain and avoid additional runtime dependencies.

## Open decisions and current limits

The bootstrap remains the default startup scene. The standalone movement, interaction and rendering scenes use temporary development geometry and UI. The Stage 2.1 prototype can be run separately as a development reference. Production uses its own authored environments. It mounts an atrium and four authored study scenes in one ordinary walkable world, using a shared player and two atrium recovery markers. Covered thresholds select local lighting and fog profiles while preserving the display settings. Its typography sheet compares two licensed fonts on the outer canvas and pauses local gameplay while open. The architecture for future session navigation remains separate. Platform exports and renderer performance measurements remain open.

Environment count and exact designs, real-time portal rendering, save systems, puzzle mechanics, distribution pricing, and project licensing remain open. Candidate weighting, the exact progression gates, what visit history survives the normal loop, and whether any environment state persists across revisits will be decided when the relevant systems and approved environments can be tested.

## Future release packaging

Stage 11.1 will configure separate export packages for macOS, Windows, and Linux, each with an appropriate custom application icon. Stage 11.2 covers platform compatibility and independent playtesting. The remaining stages cover GitHub release presentation and downloads, itch.io and promotional materials, and publication of v1.0.0. Additional architectures and Steam Deck compatibility are future evaluations.

## Stage 2.1 motion diagnosis and typography

Run `tests/atrium_motion_capture.gd` graphically with an existing absolute output directory after `--`. Its 32 poses translate and rotate toward the same A-entrance return face. Replay the same path on both revisions. Native with quantization and fog is the control. Each other run changes one variable: 360p, quantization off, fog off, directional shadows off, or a 0.2 m near plane. The normal camera range is 0.05–110 m here. Inspect the center patch separately from moving silhouette and shadow edges.

From the project directory on the Mac, run:

```sh
utd_frames=$(mktemp -d)
/Applications/Godot.app/Contents/MacOS/Godot --path . --fixed-fps 60 --script res://tests/atrium_motion_capture.gd -- "$utd_frames"
open "$utd_frames"
```

On the M4 baseline the center pixel alternated between the two material families 10 times at Native, 16 at 360p, and 10, 10, 10 and 12 times in the remaining conditions respectively. Classification uses the gap between the two observed red-channel ranges (threshold 120 of 255). After the geometry correction all six runs stayed on cream. Both competing surfaces were untextured. Neither mip selection nor shadows are needed for this reproduction. The owner confirmed the entrance fix during playtesting and accepted the other localized flicker in the prototype.

For future owner-reported defects, use screenshots or recordings to identify the surface, camera path, and settings. Inspect actual gameplay while walking and turning. First distinguish overlapping coplanar faces from effects such as shadow or texture aliasing. Fix confirmed production defects at their root cause. If a defect reproduces in shared rendering, investigate and resolve it across the affected scenes. See the production checklist in [ART_DIRECTION.md](ART_DIRECTION.md).

Use `scenes/ui/primary_typography.tres` on UI roots and standalone labels. The scene-owned theme loads after font import and inherits existing per-control font sizes. The comparison sheet supplies explicit specimen overrides. Place all interface text on the window canvas.
