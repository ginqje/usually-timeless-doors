# Usually Timeless Doors contributor instructions

- Work on the explicitly approved stage only. Use [ROADMAP.md](ROADMAP.md) as the stage sequence and [GAME_DESIGN.md](GAME_DESIGN.md) as the design reference. Get explicit project owner approval before starting the next stage and before implementing each environment.
- The project owner is the creative director and composer. Explain technical decisions and local test steps in plain language. Preserve the approved narrative and artistic direction and record unresolved decisions without implementing them as settled features.
- Develop locally in Godot 4 Standard using GDScript. Verify the installed engine version. Keep the game offline and single-player, with minimal dependencies and support for macOS, Linux, and Windows. Prefer simple, modular implementations and lightweight performance.
- The repository is public. Preserve its configured visibility. Project licensing is unresolved.
- Stage 0.1 covers repository setup, project settings, the temporary bootstrap scene, and foundation documentation. Gameplay, movement, environments, finished menus, doors, music, and sound effects belong to later stages. Stage 0.2 covers architecture and development standards.
- The owner supplies all music. Do not compose, generate, or add music without explicit authorization. Record third-party asset provenance and license obligations in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
- Keep the hidden ending out of player-facing promotional material.
- Run applicable local Godot import and startup checks before reporting a stage complete. Report visual and interactive testing only when performed, and keep generated caches out of Git.

## Godot conventions

- Follow the [Godot GDScript style guide](https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/gdscript_styleguide.html). Use tabs for indentation, `snake_case` for functions, variables and signals, `PascalCase` for named classes and scene nodes, and `CONSTANT_CASE` for constants. Prefix private members with an underscore and use types at component boundaries.
- Use lowercase `snake_case` for directories and Godot source filenames, including scripts, scenes, resources, and assets. Match reference casing exactly. Keep scripts, scenes and resources with their feature and colocate reusable systems under the documented shared paths. See [ARCHITECTURE.md](ARCHITECTURE.md) for ownership and directory conventions.
- Compose native scenes, nodes, and resources. Pass explicit references or values for commands and use signals for events. Connect them from the owning scene and scope connections to the lifetime of their participants. Keep mode state in its session. Require a concrete cross-scene lifetime need before adding an autoload.

## Errors and diagnostics

- Validate external inputs, scene destinations, and optional references at the boundary. Handle recoverable errors by retaining a usable game state. Reserve assertions for developer invariants and tests. Use `push_warning()` for degraded behavior and `push_error()` for failures, including the relevant object, path, or route ID. Keep temporary traces debug-only and avoid per-frame logging.

## Testing, assets, and platforms

- Follow the headless commands in [README.md](README.md). Put focused test scripts in `tests/` and exit nonzero with a useful diagnostic on failure. Keep randomized tests deterministic with known seeds. Use separate manual checks for visuals, controls, and audio.
- Keep Godot `.uid` files with their source scripts and exclude the generated `.godot/` directory. Keep Settings data under Godot's `user://` path when persistence is introduced. Use `res://` for project resources and avoid hard-coding machine-specific paths in game code.
- Check that new rendering features work in Compatibility. Preserve the approved low-poly direction and profile before adding expensive effects. Treat macOS, Linux, and Windows as export targets and record the platforms actually tested.
- Organize assets with their feature or in the shared asset folders when reused. Check terms before adding a third-party asset and record provenance and license obligations in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## Git

- Use the branch for the active stage. `main` starts from the owner-approved Stage 0 foundation, `utd-stage-0` records that work, and `utd-stage-1` is the development branch for Stage 1. Preserve existing work, review the staged diff, and use focused, descriptive commits that identify the stage. Push normally and verify the remote branch when publishing a stage. Do not force-push or automatically merge into `main`.
