# Usually Timeless Doors game design

Internal development reference. This file contains ending spoilers.

## Confirmed direction

Usually Timeless Doors contains two independent experiences. **Timeless Doors** is the primary, serious experience. **Doorless Times** is a hidden, absurd comedic alternative. The goal is a polished, artistically distinctive short indie game suitable for itch.io, with an intentional visual identity and minimal visual clutter.

The game is offline, single-player, and first-person 3D. Development is local on an Apple Silicon MacBook Air with Godot 4 Standard and GDScript. The target platforms are macOS, Linux, and Windows. The game has no external network services or mandatory online features.

## Timeless Doors

### Experience and visual identity

Explore surreal, psychedelic spaces outside conventional time and space. Aim for approximately 30 minutes on a first playthrough, with an intended minimum of approximately 15 minutes. Avoid padding. There is no dialogue. Environments, interactions, visual symbolism, sound design, and short written messages carry the narrative.

Use minimalist retro 3D, low-poly geometric architecture, distinct palettes across spaces, impossible architecture, non-Euclidean spatial illusions, and deliberate lighting and composition. Movement and camera controls should feel smooth and responsive. The mood may be unsettling or fascinating without conventional horror being a requirement.

The movement, interaction, and rendering labs are temporary development fixtures. Dreamcore is the central emotional reference. LSD: Dream Emulator informs bold color and unexpected relationships. Treat mathematical contradictions and domestic objects of unreliable scale as sources of spatial unease. Vary saturation between spaces. Early 3D games, including the PS1 era, inform the use of crisp pixels, geometric silhouettes, restrained effects, and carefully controlled lighting. Each environment can have its own palette. The final visual direction remains minimalist retro low-poly, surreal, psychedelic, colorful, and artistically distinctive. Stage 1.3 covers retro rendering infrastructure. The owner approved the artistic direction in Stage 2.1. The provisional internal descriptor is Oneiric Retro Surrealism. Dreamcore nostalgia and tranquility coexist with psychological unease across familiar, monumental, and abstract spaces. See [ART_DIRECTION.md](ART_DIRECTION.md) for the approved direction and the experimental studies.

The approved rendering defaults are 360p internal world resolution, 32-level color quantization, and environment-specific distance fog enabled. Ordered dithering defaults off. The world and UI render independently. The hidden environment uses its dedicated exact-palette overrides.

The approved emotional principle is **“Everything feels beautiful. Nothing feels right.”**

Every main-game environment is an enclosed space or a spatially self-contained interior. The player must never gain a reliable understanding of the exterior world, the overall structure, or the physical relationship between environments. Large interiors, apparent infinity, artificial nature, impossible architecture, and unreasonable object scales remain available.

The owner approved Pixel Operator as the primary typeface. VT323 is retained for development comparison. Keep UI text readable at its own output resolution.

### Opening wooden room

The player begins on an opaque dark gray screen. It reveals “Do you remember anything?” with the answers “YES” and “NO”. NO is the initial selection. Every YES attempt visibly returns to NO. The player must deliberately confirm NO after the rejection has finished. Keep this behavior unexplained on screen.

Confirming NO dismisses the question and gradually reveals the windowless wooden room. Movement, camera, interaction and recovery become available after the reveal. The door stays closed. Once the production door system is implemented, the player will approach the door and open it manually with the existing interaction action (E by default).

The owner manually approved all ten Stage 2.2 acceptance criteria. The empty, 4.0 × 5.0 × 2.8 m wooden interior has exactly one visible door. The player faces it on entry under warm ceiling light. The closed door has collision. The same room scene and facing marker can serve the initial arrival and eventual loop return.

### Doors and exploration

Each environment is individually handcrafted and requires project owner approval before implementation. The planned controlled randomness assigns door destinations. The network supports multiple doors in environments, unpredictable destinations, revisits, spatial contradictions, and non-linear exploration. A door need not return the player to the previous location. Hidden progression rules prevent excessive repetition and premature completion. Avoid a repeated sequence of searching each room for its sole exit.

Use invisible teleportation, scene transitions, and spatial illusions to create impossible connections. Ordinary doors share a consistent appearance and color throughout the primary experience. An open doorway can initially show a completely black void.

### Final corridor

A large corridor has many functioning doors along both sides. Ordinary doors there use the dynamic destination system and can lead back to other environments. A special door at the far end reads “TO TIME”. Passing through it triggers the normal ending.

### Normal ending

A short transition leads to a black screen displaying “You will not remember this.” A white screen is an optional part of the transition. The player returns to the original wooden room and the session explicitly restarts the memory question on the opaque screen. Confirming NO reveals the room and makes the same manual door interaction available after the reveal. The player retains control and may continue indefinitely. The game stays in the experience without automatically returning to the main menu.

### Hidden ending

One corridor door is subtly different from ordinary doors. Its difference rewards careful observation, with no obvious marker. It always leads to the same peaceful, hypnotic, visually comforting environment independently of the randomized connections. The entrance and internal doors are exceptions to the ordinary door appearance rule.

The environment references non-binary identity through exactly four colors. Every visible environmental element, including doors, uses this palette. Lighting and post-processing must preserve it.

| Color |
| --- |
| `#FCF434` |
| `#FFFFFF` |
| `#9C59D1` |
| `#2C2C2C` |

The player can leave through the entrance and return to the final corridor. The hidden ending requires deliberately entering the progression door inside the environment. It displays a black screen reading “Do not deny who you are.” and returns directly to the main menu, breaking the loop. Keep this ending out of player-facing promotional material.

## Doorless Times

The main menu normally displays “Timeless Doors”. A subtle reverse/swap button changes the title to “Doorless Times”. Starting from that mode launches a separate experience lasting approximately five minutes.

The player is in a relatively peaceful house without doors. Strangers, animals, and unexpected visitors enter freely over time. The situation escalates into absurd chaos and the house eventually collapses. Use simple scripted NPC behavior and predetermined events where appropriate. Complex AI and physically accurate structural destruction are unnecessary. Retain the minimalist retro low-poly visuals and give the experience a contrasting comedic atmosphere.

After the collapse, show a black screen reading “Maybe doors are important.” and return to the main menu.

## Audio

The project owner will compose the entire soundtrack after the main game is complete. Creating, generating, or including music requires explicit authorization. Build the music integration infrastructure at the scheduled stage and leave it empty until the owner supplies original music.

Development covers non-musical sound design for door opening and closing, creaks, footsteps, environmental ambience, spatial audio and reverberation, interactions, menus, animals, object impacts, and the house collapse. Effects can be generated procedurally or sourced under compatible terms. Prefer CC0 or other clearly licensed assets and record provenance and obligations in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## Technical and artistic principles

Keep dependencies minimal, the architecture modular and extensible, and the implementations simple and reliable. Favor lightweight performance, responsive first-person controls, and deliberate art direction over development speed. Support future audio, graphics, mouse sensitivity, and field-of-view settings. Preserve the approved narrative and artistic decisions. Multiplayer, combat, inventory, crafting, and puzzle systems require an explicit request.

### Movement, recovery, and future settings

Stage 1.4 adds an exploration sprint without stamina, a restrained grounded jump explicitly approved by the owner, and walkable inclines. Crouching remains optional and requires explicit approval. Movement and recovery controls use customizable actions.

Recovery in Stage 1.4 returns the player to an authored safe recovery point in the current environment with a short, smooth transition. Players request manual recovery with a customizable input action that requires deliberate activation. Leaving safe bounds or falling for an unintended prolonged period triggers automatic recovery. Each environment can configure recovery rules for intentional long falls or unusual spatial mechanics. Recovery preserves progression, door connections, and session state. The game has no conventional death mechanic, health system, or respawn penalty.

Stage 7.3 settings will offer customizable keyboard bindings, mouse sensitivity, field of view, display resolution, supported fullscreen, borderless, and windowed modes, and display refresh rate selection where the OS and hardware allow it. Frame rate limits and VSync have their own controls. Include master, music, and sound effect volume, relevant retro rendering options, and a restore-defaults action. Store preferences locally across launches and surface only supported display choices as functional settings.

### Release

The first release targets macOS, Windows, and Linux. Each supported platform's package must use a custom application icon suited to that platform. Evaluate additional architectures and Steam Deck compatibility later.

## Optional ideas

- Candidate interiors include apparently infinite staircases, interior landscapes filled with doors, upside-down rooms, surreal swimming pools, floating geometric architecture, and repeating artificial forests. These are preliminary concepts. Each environment requires approval before implementation.
- Real-time portal rendering is a possible future enhancement. Black voids suffice for open doorways initially.
- A white screen may be part of the normal ending transition.

## Unresolved decisions

- Final environment count and exact environment designs.
- Whether to add real-time portal rendering.
- Whether to implement a save system and how it would work.
- Whether to add puzzle mechanics, pending an explicit request.
- Distribution pricing.
- Project licensing.
