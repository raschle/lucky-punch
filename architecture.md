# Structure for a small Godot game

Use one main scene to coordinate the game. Keep the rules independent of the scene tree so you can test a full turn without rendering a frame.

## Engine and tools

This project's settings are a starting point for a small 2D game.

- **Engine** — Godot 4.8 Standard with GDScript and the GL Compatibility renderer.
- **Display** — 960×540 landscape viewport with viewport stretching and nearest-neighbor filtering for pixel art.
- **Scene** — A `Node2D` root handles input, advances playback in `_process()` and draws in `_draw()`. Plain `RefCounted` objects hold game state and rules.
- **Storage** — Read JSON content from `res://data/`. Write saves and settings under `user://`.
- **Build** — Run logic tests with Godot in headless mode. Use `export_presets.cfg` and matching export templates for Linux, Windows and Web.

## Project layout

| Path | Responsibility |
| --- | --- |
| `project.godot`, `main.tscn` | Project settings and the entry scene |
| `src/` | Scripts grouped by responsibility, described below |
| `data/` | Balance values, content definitions and translated text |
| `assets/` | Art, fonts and audio |
| `tests/` | Rule tests, save and resume checks, and playthroughs |
| `design/`, `docs/` | Visual references, decisions and screenshots |
| `website/`, `build/` | Optional site source and generated outputs, respectively |

## Responsibilities inside `src/`

- **Scene controller** routes input, tracks selection and open menus, and coordinates saves and playback.
- **Game state** owns the current run, validates actions and applies their results.
- **Rules** calculate what an action would do and return an outcome with ordered events.
- **Presentation** draws the current view and plays animations and sounds from those events.
- **Persistence** saves and restores runs and keeps long-term progress separate from player preferences.

## How a turn works

1. The controller translates input into a game action.
2. The game validates the action and simulates its effects. A preview stops here, leaving state and random number generation untouched.
3. On confirmation, the game applies the outcome once. The controller saves the updated state.
4. Presentation plays the events in order. Skipping an animation leaves the result unchanged.

For a new game, start with one playable action. Test that previewing it changes nothing, committing it produces the expected state, and reloading restores that state.
