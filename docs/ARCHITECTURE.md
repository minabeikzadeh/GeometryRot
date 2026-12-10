# Architecture

## Class hierarchy

```
Node2D
 └─ Shape (scripts/core/shape.gd)         health, sides, color, draws itself as a polygon
	 ├─ Tower  (scripts/towers/tower.gd)   player-owned, stats from shapes.json
	 └─ Zombie (scripts/zombies/zombie.gd) enemy, follows a Path2D, stats from zombies.json
```

## Scene tree (level.tscn)

```
Level            game_manager.gd  (state, placement, merge click flow)
├─ Grid          grid_manager.gd  (cells, occupied, path cells)
├─ Path2D        zombie route (generated: edit WAYPOINTS in tools/make_path.py)
├─ Core          core.gd (drawn at screen center; path ends here; Grid.core_cells blocks its 2 cells)
├─ Economy       economy_manager.gd (Edges, Core health)
├─ Spawner       wave_spawner.gd
├─ MergeManager  merge_manager.gd
├─ InfectionSystem infection_system.gd (skeleton)
└─ HUD           hud.tscn
```

## Autoloads

- `GameEvents`: signal bus. Add new signals in `scripts/core/game_events.gd`.
- `GameData`: loads `data/*.json` into dictionaries. `GameData.find_merge_result(a, b)` looks up a recipe.

## Main flows

**Place tower:** click → `GameManager._handle_click` → `Economy.spend` → instantiate `Tower` → `Grid.occupy` → `tower_placed`.

**Merge:** click tower A, click adjacent tower B → `merge_requested(A, B)` → `MergeManager` checks adjacency and recipe → frees both, spawns result → `merge_completed`.

**Feedback:** `placement_failed`, `merge_failed`, and `merge_completed` show as short messages in the HUD (`hud.gd: show_toast`). Selected towers get a white ring; the hovered cell shows green (can build), red (blocked), or faint white (tower, click to merge).

**Zombie specials:** Melting Circles drop `SlimePuddle` nodes (`scripts/zombies/slime_puddle.gd`, group `slime`); a tower multiplies its fire rate by `SlimePuddle.fire_rate_multiplier_at()` when it reloads. A dying Hexagon Host emits `zombie_split` (before `zombie_killed`), and the Spawner spawns its children at the spot on the path where it died. Details: `docs/specs/zombie_specials.md`.

**Wave:** `Spawner.start_next_wave` → spawns zombies on a timer → zombies killed (`zombie_killed` → Edges) or reach the Core (`zombie_reached_core` → Core health) → `wave_cleared` → next wave, or `level_won` after the last.

## Grid

32 px cells, 40 x 18, placed at (0, 72) on a 1280 x 720 screen. Towers are about one cell wide. The track is 2 cells wide. The Core covers the 4 cells around the screen center.

## Data files

| File | Keyed by | Used by |
|---|---|---|
| `shapes.json` | shape id (towers, base and merged) | `Tower.setup`, HUD |
| `merges.json` | list of `{inputs, result}` | `GameData.find_merge_result` |
| `zombies.json` | zombie id | `Zombie.setup` |
| `waves.json` | list of waves, each with groups `{zombie, count, interval}` | `WaveSpawner` |

## Known gaps in the skeleton

- Tower specials (splash, pierce, buffs, rolling) are TODOs.
- Infection system is an empty skeleton.
- Do not hand-edit the path in the Godot editor. Edit `WAYPOINTS` in `tools/make_path.py` and run it; it updates the Path2D curve and `Grid.path_cells` together.
