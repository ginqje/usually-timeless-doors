# Usually Timeless Doors

Usually Timeless Doors is an offline, single-player first-person 3D exploration game for macOS, Linux, and Windows. The product contains two independent experiences, **Timeless Doors** and **Doorless Times**. This public repository is for development.

The project opens a temporary launch confirmation screen. Separate movement, interaction, and rendering test scenes are available in the Godot editor. They use temporary development geometry and UI. See [ARCHITECTURE.md](ARCHITECTURE.md) for system boundaries, [GAME_DESIGN.md](GAME_DESIGN.md) for the design with ending spoilers, [ROADMAP.md](ROADMAP.md) for stage status, [AGENTS.md](AGENTS.md) for development standards, and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for the asset register.

## Open and test on macOS

The foundation was validated with Godot **4.7.2.stable.official.ed1daf0bf**, Standard edition, on Apple Silicon. Use the Godot 4 Standard editor installed in Applications. The project and tests have no additional dependencies.

1. Open **Godot** from **Applications**. In the Project Manager, click **Import**.
2. Select `project.godot` inside `~/Documents/Usually Timeless Doors`, then click **Import & Edit**. If the project is already listed, open it directly.
3. Click **Run Project** (the triangle icon at the upper right of the editor). The game window should display two lines, “Usually Timeless Doors” and “Stage 0.1 bootstrap”.
4. Click **Stop** (the square icon) in the editor to end the run. The **Output** panel should contain no project errors.

## Playtest first-person movement

1. In Godot's **FileSystem** panel, open `scenes/development/movement_test.tscn`.
2. Click **Run Current Scene** in the toolbar. The window displays **Movement test — development only**.
3. Walk with **WASD** and look with the mouse. Press **Esc** to free the pointer, then left-click inside the game to recapture it.
4. Check a straight walk and a diagonal walk, release the keys to feel the stop, and walk against a wall or block. Move the mouse to the upper and lower view limits and verify the view stays upright. Stop the scene with the editor's **Stop** button.

Preliminary values for owner playtesting are listed below. Select the **Player** instance and use the **Inspector** to adjust speed, acceleration, deceleration, mouse sensitivity, and vertical FOV.

| Parameter | Initial value |
| --- | --- |
| Walking speed | 3.5 m/s |
| Acceleration and deceleration | 18 and 22 m/s² |
| Eye height and vertical FOV | 1.65 m and 75° |
| Vertical look limit | ±89° |
| Mouse sensitivity | 0.12° per screen pixel |
| Capsule height and radius | 1.8 m and 0.32 m |

The rounded capsule fits a person-scale player and leaves clearance in the corridor. Mouse sensitivity is a provisional setting for the owner to tune with their mouse or trackpad.

## Playtest interaction

1. In Godot's **FileSystem** panel, open `scenes/development/interaction_test.tscn` and click **Run Current Scene**. The window displays **Interaction test — development only**.
2. Walk up to **COLOR**, aim the center dot at the block, and press **E** when **[E] Change color** appears. Hold **E** to check that it activates once. Aim away or back out of range to clear the prompt.
3. Try **STATE** and check that one press toggles **OFF** and **ON**. Aim at **DISABLED** and then at **BEHIND WALL** from directly in front of the wall. Both should keep the prompt hidden and ignore **E**. Walk around the wall to reach the hidden block.
4. While aiming at an available block, press **Esc** and then **E**. The prompt should disappear and the block stay in its current state. Left-click inside the game to recapture the pointer and test **E** again.
5. Walk through the narrow passage behind the blocks, then walk diagonally into a wall and check that you slide along it. Stop with the editor's **Stop** button.

The interaction distance is **2.5 m** from the camera to the hit surface by default. Select **InteractionRay** under **Player → CameraRig → Camera3D** to inspect the distance. The development prompt displays the interaction action's keyboard binding from InputMap.

To verify readability on Retina, release the pointer with **Esc** and resize the game window from compact to large. Check that the top-left instructions remain in view and the aiming dot stays centered. Click to recapture the pointer, then aim at **COLOR** and check that **[E] Change color** is readable at both sizes. The movement test uses the same instruction style.

## Compare retro rendering

Open `scenes/development/retro_render_test.tscn` in the FileSystem panel and click **Run Current Scene**. The top-left readout shows the world resolution and each effect. Start by looking at the striped slope, the tiled panel and the distant colored columns.

| Key | Development control |
| --- | --- |
| **1**, **2**, **3**, **4** | Select 240p, 360p (initial), 480p, or Native. |
| **Q** | Toggle color quantization (32 levels per channel). |
| **T** | Toggle ordered dithering. |
| **G** | Toggle distance fog. |

Color quantization and distance fog start on. Ordered dithering starts off. Compare **2** and **4** at the same viewing angle, then try each effect alone and in combination. Use **WASD** and the mouse to move and look. Aim at **SAMPLE** and press **E** to change its color. Release the pointer with **Esc**, resize to a different aspect ratio and confirm the dot stays centered and the instructions remain sharp. Left-click to resume. These comparison keys are local to the lab.

## Playtest advanced movement and recovery

1. In the Godot **FileSystem** panel, open `scenes/development/advanced_movement_test.tscn` and click **Run Current Scene**. The overlay should show **Color steps on**, **Dither off**, and **Fog on**. In a normal large window, the internal world height reads **360**.
2. Use **WASD** on the marked open area. Hold **Left Shift** to sprint and release it while still moving. Try a diagonal and check the speed readout. Press or hold **Space** at the low yellow block. One press gives one jump. Walk through the narrow passage.
3. Walk up and down the green 15°, 30°, and 45° ramps. Stop on each and check for drift. Push into the pink 50° and 60° ramps and the wall. Walk up the separate approach to **SAFE DROP** and step off onto the courtyard.
4. Aim at **SAMPLE** near the entry and press **E** to change its color. Move away, hold **R** briefly, and release it. Hold it again for two seconds and check that the fade returns you to **SAFE ENTRY** with the fixture still in its changed state.
5. Press **Esc** and hold **R** to check that recovery stays inactive. Left-click to recapture the pointer. Walk off the edge marked **VOID BEYOND EDGE** and wait for automatic recovery. Stop with the editor's **Stop** button.

The initial walk and sprint speeds are 3.5 and 5.5 m/s. Jump height targets 0.8 m and air control defaults to 35% of ground response. The walkable slope limit is 45° with 0.25 m floor snap. Select **Player** or **Recovery** in the Godot scene tree to adjust the defaults. The bindings are under **Project → Project Settings → Input Map**.

## Review the artistic prototype

1. Open `scenes/development/artistic_prototype.tscn` in Godot and click **Run Current Scene**. Follow the atrium's lettered passages to **A** Familiar Unfamiliarity, **B** Impossible Monument, **C** Quiet Dream, and **D** Broken Logic. The passages connect directly. Follow the same path back or hold **R** for two seconds.
2. Use **WASD** and the mouse, **Left Shift** to sprint and **Space** to jump. Aim at the atrium lamp from nearby and press **E** to change the shade. Press **Esc** to release the mouse, then left-click to recapture.
3. Press **1–4** for **240p, 360p, 480p, Native**. **Q**, **T**, and **G** toggle quantization, dithering, and fog. Compare the framing and surface joins while walking and turning, especially the atrium entrance returns, growing clotheslines, folding rulers, window frame, and tilted frames.
4. Press **Tab** for the Pixel Operator / VT323 development specimen (Pixel Operator is the primary font). Try every preset and resize the window. **Tab** or **Esc** returns to the study. A fall returns you to the atrium through the recovery fade.

For the entrance regression, select Native with **4**, keep quantization and fog on and dithering off, then move sideways and turn toward the inside side wall just past the brass jamb. The repeatable camera capture command is in the architecture guide. The atrium and studies are development scenes. The design, source palettes, and production checklist are in [ART_DIRECTION.md](ART_DIRECTION.md).

## Review the opening room

1. In Godot's **FileSystem** panel, open `scenes/timeless_doors/opening_room_preview.tscn` and click **Run Current Scene**. The shared player starts facing the closed door. The project-wide **Run Project** button still starts the bootstrap.
2. Walk with **WASD**, look with the mouse and use **Left Shift** and **Space** to sprint and jump. Try the door, the jambs and all four corners. Walk close to the wall and look along the floor and up at the ceiling as you turn. Inspect the handle from both sides.
3. Press **2** for 360p or **4** for Native and repeat the walk. **1** and **3** select 240p and 480p.
4. Hold **R** for two seconds to fade back to the entry facing the door. Use **Esc** to release the pointer and left-click to recapture. Stop the scene with the editor's **Stop** button.

The door is closed and solid in this stage. The shared recovery hint uses Pixel Operator at window resolution. The room and its recovery marker are reusable for future session arrivals. [Palette and lighting](ART_DIRECTION.md#production-opening-room)

Stage 2.2 passed a clean import, script parsing, seven headless scene starts and all eight automated suites on the Apple M4 with Godot 4.7.2 Compatibility. The rendered review covered the door, handle, shell joins, fixture and corners along a scripted camera path at 360p and Native. The focused physics test used the shared player to sprint and jump into walls, the door and corners. The separate rendering suite verified the exact palette path on the GPU. Owner playtesting and Windows and Linux graphics checks remain pending.

## Review the opening sequence

1. In Godot's **FileSystem**, open `scenes/timeless_doors/opening/opening_sequence.tscn` and click **Run Current Scene**. Wait for the question to appear on the dark screen.
2. Press **A** or **Left Arrow**, and click **YES**. Repeat a few times and try **Enter** during a rejection. The indicator should return to **NO** each time. Hover over the options to compare feedback.
3. Press **D** or **Right Arrow**, then deliberately press **Enter** or **Space**. Clicking **NO** also confirms it. The question fades first, then the room appears. Try holding **W** or **Space** during the reveal. Movement should require fresh input after it finishes.
4. Approach the closed door with **WASD**. Press **Esc** to release the pointer and left-click to recapture it. Hold **R** for two seconds to return to the room entry. The question only replays when you relaunch the review scene or when a future session explicitly restarts the opening.
5. Try a small and a large window. **1–4** select 240p, 360p, 480p, and Native in the review host. The text stays at window resolution.

Use the separate opening room preview for direct room inspection. The project-wide launch still starts the bootstrap. The door stays closed and solid until the future door system is integrated.

Stage 2.3 passed a clean import, script parsing, eight scene startups and all nine headless suites on Godot 4.7.2. The Apple M4 Compatibility run used scripted keyboard and pointer events to check the rejection, reveal, and return to gameplay, including release and recapture of the pointer. The rendered question matched pixel for pixel at all four world presets. The review exercised window sizes from 420 × 280 up to 1920 × 1080. Owner playtesting and Windows and Linux graphics checks remain pending.

## Command-line validation

Run these commands in Terminal on the development Mac.

```sh
cd "$HOME/Documents/Usually Timeless Doors"
utd_godot=/Applications/Godot.app/Contents/MacOS/Godot
"$utd_godot" --version
"$utd_godot" --headless --path . --editor --import
"$utd_godot" --headless --path . --script res://tests/bootstrap_smoke_test.gd --check-only
"$utd_godot" --headless --path . --script res://scenes/shared/player/player.gd --check-only
"$utd_godot" --headless --path . --script res://tests/player_movement_test.gd --check-only
"$utd_godot" --headless --path . --script res://tests/player_interaction_test.gd --check-only
"$utd_godot" --headless --path . --script res://tests/development_ui_layout_test.gd --check-only
"$utd_godot" --headless --path . --quit-after 5
"$utd_godot" --headless --path . --scene res://scenes/development/movement_test.tscn --quit-after 30
"$utd_godot" --headless --path . --scene res://scenes/development/interaction_test.tscn --quit-after 30
"$utd_godot" --headless --path . --script res://tests/bootstrap_smoke_test.gd
"$utd_godot" --headless --path . --script res://tests/player_movement_test.gd
"$utd_godot" --headless --path . --script res://tests/player_interaction_test.gd
"$utd_godot" --headless --path . --script res://tests/development_ui_layout_test.gd
"$utd_godot" --headless --path . --scene res://scenes/development/retro_render_test.tscn --quit-after 30
"$utd_godot" --headless --path . --script res://tests/retro_render_test.gd
"$utd_godot" --headless --path . --scene res://scenes/development/advanced_movement_test.tscn --quit-after 30
"$utd_godot" --headless --path . --script res://tests/advanced_movement_test.gd
"$utd_godot" --headless --path . --scene res://scenes/development/artistic_prototype.tscn --quit-after 30
"$utd_godot" --headless --path . --script res://tests/artistic_prototype_test.gd
"$utd_godot" --headless --path . --scene res://scenes/timeless_doors/opening_room_preview.tscn --quit-after 30
"$utd_godot" --headless --path . --fixed-fps 60 --script res://tests/opening_room_test.gd
"$utd_godot" --headless --path . --scene res://scenes/timeless_doors/opening/opening_sequence.tscn --quit-after 60
"$utd_godot" --headless --path . --fixed-fps 60 --script res://tests/memory_question_test.gd
git check-ignore -v .godot/editor/project_metadata.cfg
```

These commands import the project, parse the scripts, start the bootstrap, development scenes, and both opening reviews, and run the automated tests. Each test prints `PASS` on success and exits nonzero on failure. Add `--fixed-fps 30` or `--fixed-fps 144` to the player test command to repeat it at different simulated render rates. The final command confirms that Git ignores Godot's editor cache. On Windows or Linux, use the same Godot arguments with the path to your installed Godot executable. [Godot command-line reference](https://docs.godotengine.org/en/stable/tutorials/editor/command_line_tutorial.html)

To exercise the actual GPU, run the following in the same terminal. The test opens a window, compares output sizes and interaction behavior, checks the exact four-color result, and saves PNGs for inspection. Keep the game window in focus during the test.

```sh
utd_captures=$(mktemp -d)
"$utd_godot" --path . --script res://tests/retro_render_test.gd -- "$utd_captures"
"$utd_godot" --path . --script res://tests/advanced_movement_test.gd -- "$utd_captures"
"$utd_godot" --path . --fixed-fps 60 --script res://tests/artistic_prototype_test.gd -- "$utd_captures"
"$utd_godot" --path . --fixed-fps 60 --script res://tests/opening_room_test.gd -- "$utd_captures"
"$utd_godot" --path . --fixed-fps 60 --script res://tests/memory_question_test.gd -- "$utd_captures"
open "$utd_captures"
```

## Renderer

The project uses Godot's **Compatibility** renderer (`gl_compatibility`). It supports core 3D features and a broad range of desktop hardware, which suits the game's low-poly geometry and lightweight performance goals across macOS, Linux, and Windows. The rendering lab presents a separately sized 3D world with nearest filtering and draws the HUD at window resolution. The Stage 2.1 prototype uses the same display for its four visual studies and clean typography comparison. [Godot renderer overview](https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html)

## Project layout

- `project.godot` defines the engine configuration and main scene.
- `scenes/bootstrap/bootstrap.tscn` holds the temporary startup screen.
- `scenes/shared/player/` contains the reusable player.
- `scenes/development/movement_test.tscn` exercises the player in a simple test layout.
- `scenes/development/interaction_test.tscn` exercises interaction and a narrow passage.
- `scenes/ui/interaction_indicator.tscn` provides the temporary aiming dot and contextual prompt.
- `scenes/shared/rendering/` holds the world display, configurable render profile, and shaders.
- `scenes/development/retro_render_test.tscn` exercises rendering, resizing, and interaction.
- `scenes/shared/recovery/` contains the per-environment policy and screen overlay.
- `scenes/development/advanced_movement_test.tscn` exercises sprinting, jumps, ramps, recovery, and the approved rendering defaults.
- `scenes/development/artistic_prototype.tscn` assembles the four Stage 2.1 studies, with library assets under `assets/art_prototype/`.
- `scenes/timeless_doors/` contains the production opening room, its direct preview, and the opening sequence.
- `tests/` contains the bootstrap, movement, interaction, development UI layout, retro rendering, advanced movement, artistic prototype, opening room, and memory question checks.
- The root Markdown files hold the architecture, design, roadmap, development standards, and third-party notices.

`main` starts from the approved Stage 0 foundation. Stage 1 work is on `utd-stage-1`. The owner approved Stage 1.2 and its readability refinement and manually reviewed and approved Stage 1.3. The owner manually playtested and explicitly approved Stage 1.4. The owner approved the refined Stage 2.1 artistic direction and Pixel Operator. The prototype remains a development reference. Production environments follow the [art direction and geometry standards](ART_DIRECTION.md).
