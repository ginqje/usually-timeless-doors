# Usually Timeless Doors

Usually Timeless Doors is an offline, single-player first-person 3D exploration game for macOS, Linux, and Windows. The product contains two independent experiences, **Timeless Doors** and **Doorless Times**. This private repository is for development.

Stage 0.1 contains the Godot project and a temporary launch confirmation screen. See [GAME_DESIGN.md](GAME_DESIGN.md) for the internal design, including ending spoilers, [ROADMAP.md](ROADMAP.md) for the stage sequence, [AGENTS.md](AGENTS.md) for contributor instructions, and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for the asset register.

## Open and test on macOS

The foundation was validated with Godot **4.7.2.stable.official.ed1daf0bf**, Standard edition, on Apple Silicon. Use the Godot 4 Standard editor installed in Applications. The project uses GDScript for future scripting and has no additional dependencies.

1. Open **Godot** from **Applications**. In the Project Manager, click **Import**.
2. Select `project.godot` inside `~/Documents/Usually Timeless Doors`, then click **Import & Edit**.
3. Click **Run Project** (the triangle icon at the upper right of the editor). The game window should display “Usually Timeless Doors” and “Stage 0.1 bootstrap.”
4. Click **Stop** (the square icon) in the editor to end the run. The **Output** panel should contain no project errors.

## Command-line validation

Run these commands in Terminal on the development Mac.

```sh
cd "$HOME/Documents/Usually Timeless Doors"
/Applications/Godot.app/Contents/MacOS/Godot --version
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --editor --import
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --quit-after 5
git check-ignore -v .godot/editor/project_metadata.cfg
```

The editor import checks project discovery and resources. The startup command runs the configured main scene and exits after five frames. The final command identifies the rule excluding Godot's generated editor cache.

## Renderer

The project uses Godot's **Compatibility** renderer (`gl_compatibility`). It supports core 3D features and a broad range of desktop hardware, which suits the game's low-poly geometry and lightweight performance goals across macOS, Linux, and Windows. This choice is a foundation setting. Later visual prototypes will establish the lighting and retro rendering treatment. [Godot renderer overview](https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html)

## Project layout

- `project.godot` defines the engine configuration and main scene.
- `scenes/bootstrap/bootstrap.tscn` holds the temporary startup screen.
- The root Markdown files hold the design, roadmap, development instructions, and third-party notices.

Development takes place on `utd-stage-0` during Stage 0. Stage 0.2 requires explicit project owner approval.
