# Usually Timeless Doors contributor instructions

- Work on the explicitly approved stage only. Use [ROADMAP.md](ROADMAP.md) as the stage sequence and [GAME_DESIGN.md](GAME_DESIGN.md) as the design reference. Get explicit project owner approval before starting the next stage and before implementing each environment.
- The project owner is the creative director and composer. Explain technical decisions and local test steps in plain language. Preserve the approved narrative and artistic direction and record unresolved decisions without implementing them as settled features.
- Develop locally in Godot 4 Standard using GDScript. Verify the installed engine version. Keep the game offline and single-player, with minimal dependencies and support for macOS, Linux, and Windows. Prefer simple, modular implementations and lightweight performance.
- Work on `utd-stage-0` during Stage 0. Keep the repository private, preserve existing work, and use clear stage commits. Do not force-push or automatically merge into `main`. Project licensing is unresolved.
- Stage 0.1 covers repository setup, project settings, the temporary bootstrap scene, and foundation documentation. Gameplay, movement, environments, finished menus, doors, music, and sound effects belong to later stages. Stage 0.2 covers architecture and development standards.
- The owner supplies all music. Do not compose, generate, or add music without explicit authorization. Record third-party asset provenance and license obligations in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
- Keep the hidden ending out of player-facing promotional material.
- Run applicable local Godot import and startup checks before reporting a stage complete. Report visual and interactive testing only when performed, and keep generated caches out of Git.
