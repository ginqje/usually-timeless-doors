# Usually Timeless Doors

Usually Timeless Doors is an offline, single-player first-person 3D exploration game for macOS, Linux, and Windows. The product contains two independent experiences, **Timeless Doors** and **Doorless Times**. This public repository is for development.

The project opens a temporary launch confirmation screen. The separate Stage 1.1 movement test is available in the Godot editor. See [ARCHITECTURE.md](ARCHITECTURE.md) for system boundaries, [GAME_DESIGN.md](GAME_DESIGN.md) for the design with ending spoilers, [ROADMAP.md](ROADMAP.md) for stage status, [AGENTS.md](AGENTS.md) for development standards, and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for the asset register.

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
"$utd_godot" --headless --path . --quit-after 5
"$utd_godot" --headless --path . --scene res://scenes/development/movement_test.tscn --quit-after 30
"$utd_godot" --headless --path . --script res://tests/bootstrap_smoke_test.gd
"$utd_godot" --headless --path . --script res://tests/player_movement_test.gd
git check-ignore -v .godot/editor/project_metadata.cfg
```

These commands import the project, parse the scripts, start both scenes, and run the bootstrap and player tests. Each test prints `PASS` on success and exits nonzero on failure. Add `--fixed-fps 30` or `--fixed-fps 144` to the player test command to repeat it at different simulated render rates. The final command confirms that Git ignores Godot's editor cache. On Windows or Linux, use the same Godot arguments with the path to your installed Godot executable. [Godot command-line reference](https://docs.godotengine.org/en/stable/tutorials/editor/command_line_tutorial.html)

## Renderer

The project uses Godot's **Compatibility** renderer (`gl_compatibility`). It supports core 3D features and a broad range of desktop hardware, which suits the game's low-poly geometry and lightweight performance goals across macOS, Linux, and Windows. This choice is a foundation setting. Later visual prototypes will establish the lighting and retro rendering treatment. [Godot renderer overview](https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html)

## Project layout

- `project.godot` defines the engine configuration and main scene.
- `scenes/bootstrap/bootstrap.tscn` holds the temporary startup screen.
- `scenes/shared/player/` contains the reusable player.
- `scenes/development/movement_test.tscn` exercises the player in a simple test layout.
- `tests/` contains the headless checks for the bootstrap and player.
- The root Markdown files hold the architecture, design, roadmap, development standards, and third-party notices.

`main` starts from the approved Stage 0 foundation. Stage 1 work is on `utd-stage-1`. Stage 1.2 requires explicit project owner approval.
