# Usually Timeless Doors roadmap

Work proceeds in order. Each new stage requires explicit project owner approval.

## Stage 0 — Foundation

- 0.1: Repository, Godot project, and foundation documentation. Implemented and approved by the project owner.
- 0.2: Architecture and development standards. Implemented and approved by the project owner.

## Stage 1 — Player foundation

- 1.1: First-person movement. Implemented, manually tested, and approved by the project owner.
- 1.2: Camera, collisions, and interactions. Implemented, including the UI readability refinement. Manually tested and explicitly approved by the project owner.
- 1.3: Retro rendering infrastructure. Shared resolution presets, nearest presentation, optional color effects and a development rendering lab implemented. Manually reviewed and explicitly approved by the project owner.
- 1.4: Advanced movement and recovery. Manually playtested and explicitly approved by the project owner. The owner observed flicker at overlapping surfaces in the development lab. The cause remains unconfirmed. See the geometry checklist in [ART_DIRECTION.md](ART_DIRECTION.md).
  - Exploration sprint without stamina, owner-approved grounded jumping, slope traversal, and support for customizable movement controls. Crouching requires explicit approval.
  - Deliberate manual recovery through a customizable input action and per-environment safe respawn points.
  - Automatic recovery outside safe bounds or after unintended prolonged falls, with configurable rules for intentional long falls and unusual spatial mechanics.
  - A short, smooth transition that preserves progression, door connections, and session state. No conventional death, health system, or respawn penalty.

## Stage 2 — Visual identity

- 2.1: Complete and approved by the project owner. All four refined studies earned 8/10. Pixel Operator is approved, and the owner verified the entrance Z-fighting fix. The owner accepted the remaining localized flicker in the development-only prototype and closed standalone refinement. See the [production art direction](ART_DIRECTION.md).
- 2.2: Opening wooden room implemented as a reusable production environment. The owner manually playtested and approved all ten acceptance criteria (10/10).
- 2.3: Memory question, impossible YES selection, and reveal into the opening room implemented. Awaiting owner playtest and approval.

## Stage 3 — Door system

- 3.1: Door models and animations.
- 3.2: Scene transitions.
- 3.3: Controlled randomized connections.
- 3.4: Non-Euclidean spatial illusions.

## Stage 4 — Environments

- 4.1: First environment group.
- 4.2: Second environment group.
- 4.3: Third environment group.
- 4.4: Additional environments and playtime balancing.

## Stage 5 — Timeless Doors endings

- 5.1: Final corridor.
- 5.2: Normal ending and infinite loop.
- 5.3: Hidden door.
- 5.4: Four-color peaceful environment.
- 5.5: Hidden ending.

## Stage 6 — Doorless Times

- 6.1: Doorless house.
- 6.2: Human characters and behavior.
- 6.3: Animal characters and behavior.
- 6.4: Escalating chaos.
- 6.5: House collapse and ending.

## Stage 7 — Menus

- 7.1: Main menu.
- 7.2: Reverse/swap button.
- 7.3: Settings and pause menu.
  - Customizable keyboard bindings, mouse sensitivity, and field of view.
  - Resolution, supported fullscreen, borderless, and windowed modes, and refresh rate selection where the OS and hardware support it. Unsupported display choices must never appear as functional settings.
  - Independent frame rate limits, VSync, and relevant retro rendering options.
  - Master, music, and sound effect volume, restore defaults, and persistent local settings storage.

## Stage 8 — Sound design

- 8.1: Doors and interactions.
- 8.2: Footsteps and ambience.
- 8.3: Doorless Times sound effects.
- 8.4: Audio mixing and music integration infrastructure.

## Stage 9 — Quality assurance

- 9.1: Visual polish.
- 9.2: Gameplay and playtime testing.
- 9.3: Performance optimization.
- 9.4: Bug fixing.

## Stage 10 — Original soundtrack

- 10.1: Owner-supplied music integration.
- 10.2: Final audio mixing.

## Stage 11 — Release

- 11.1: Platform-specific exports, packaging, and custom application icons for macOS, Windows, and Linux.
- 11.2: Platform compatibility and independent playtesting.
- 11.3: GitHub repository presentation, README, release documentation, and download links.
- 11.4: itch.io page and promotional materials.
- 11.5: Final v1.0.0 release.

Evaluate additional architectures and Steam Deck compatibility later.
