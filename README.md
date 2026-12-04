# Usually Timeless Doors

Usually Timeless Doors is an offline, single-player first-person 3D exploration game for macOS, Linux, and Windows. The product contains two independent experiences, **Timeless Doors** and **Doorless Times**. This public repository is for development.

The current build opens a temporary launch confirmation screen. See [ARCHITECTURE.md](ARCHITECTURE.md) for the Stage 0.2 architecture plan, [GAME_DESIGN.md](GAME_DESIGN.md) for the design with ending spoilers, [ROADMAP.md](ROADMAP.md) for stage status, [AGENTS.md](AGENTS.md) for development standards, and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for the asset register.

## Open and test on macOS

The foundation was validated with Godot **4.7.2.stable.official.ed1daf0bf**, Standard edition, on Apple Silicon. Use the Godot 4 Standard editor installed in Applications. The project and tests have no additional dependencies.

1. Open **Godot** from **Applications**. In the Project Manager, click **Import**.
2. Select `project.godot` inside `~/Documents/Usually Timeless Doors`, then click **Import & Edit**. If the project is already listed, open it directly.
3. Click **Run Project** (the triangle icon at the upper right of the editor). The game window should display two lines, “Usually Timeless Doors” and “Stage 0.1 bootstrap”.
4. Click **Stop** (the square icon) in the editor to end the run. The **Output** panel should contain no project errors.

## Command-line validation

Run these commands in Terminal on the development Mac.

```sh
cd "$HOME/Documents/Usually Timeless Doors"
utd_godot=/Applications/Godot.app/Contents/MacOS/Godot
"$utd_godot" --version
"$utd_godot" --headless --path . --editor --import
"$utd_godot" --headless --path . --script res://tests/bootstrap_smoke_test.gd --check-only
"$utd_godot" --headless --path . --quit-after 5
"$utd_godot" --headless --path . --script res://tests/bootstrap_smoke_test.gd
git check-ignore -v .godot/editor/project_metadata.cfg
```

These commands import the project, parse the test script, start the configured main scene for five frames, and run the smoke test. The test prints `PASS: Stage 0.1 bootstrap scene and launch message.` on success and returns a nonzero exit code on failure. The final command confirms that Git ignores Godot's editor cache. On Windows or Linux, run the same Godot arguments with the path to your installed Godot executable. [Godot command-line reference](https://docs.godotengine.org/en/stable/tutorials/editor/command_line_tutorial.html)

## Renderer

The project uses Godot's **Compatibility** renderer (`gl_compatibility`). It supports core 3D features and a broad range of desktop hardware, which suits the game's low-poly geometry and lightweight performance goals across macOS, Linux, and Windows. This choice is a foundation setting. Later visual prototypes will establish the lighting and retro rendering treatment. [Godot renderer overview](https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html)

## Project layout

- `project.godot` defines the engine configuration and main scene.
- `scenes/bootstrap/bootstrap.tscn` holds the temporary startup screen.
- `tests/bootstrap_smoke_test.gd` exercises the bootstrap in headless Godot.
- The root Markdown files hold the architecture, design, roadmap, development standards, and third-party notices.

Development takes place on `utd-stage-0` during Stage 0. The next work item is Stage 1.1, pending explicit project owner approval.
