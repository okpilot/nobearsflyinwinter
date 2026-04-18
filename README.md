# NO BEARS FLY IN WINTER

A flight school tycoon game where you are the flight school.
Aviation authenticity meets Two Point Hospital humor.

Working title. Do not fly during winter if your students like bears.

---

## Status

Scaffold — MVP v0.1 in progress. Cold-open intro and Day 1 obligations are playable; core loop (students, time, economy systems) lands next.

See `MVP_SPEC.md` for the full v0.1 brief, `IDEAS_BACKLOG.md` for what's parked, and `STYLE_NORTH_STAR.md` for tone/visual guidance.

## Requirements

- **Godot 4.4** (stable)
- Windows primary. Linux/Mac builds are a bonus, not a blocker.

## Run it

```
godot -e .              # open in editor
```

Then press `F5` (or click ▶) to run. The project's main scene is `scenes/Main.tscn`.

Headless check, without GUI:
```
godot --path . --headless --quit
```
Should exit cleanly with no parse errors.

## Repo layout

```
scenes/   Godot scenes (.tscn)
scripts/  GDScript (autoloads under scripts/autoload/)
data/     Tunable JSON — economy, regs, names, traits. Edit freely.
ui/       Theme resources
assets/   Fonts (JetBrains Mono, OFL-1.1)
references/  Visual references (wallpapers — TBD)
```

## Tuning without code

Balance numbers live in `data/*.json`. Change a fee, restart, see the new value. Sasha: this is for you.

## Privacy

100% local. No network calls, no accounts, no telemetry. Saves go to Godot's user-data directory on disk.
