# Zombie specials: slime trail and Hexagon Host splitting

Issue: "Zombie specials: slime trail and splitting" (docs/ISSUES.md #2).
Files: `scripts/zombies/slime_puddle.gd` (new), `scripts/zombies/zombie.gd`,
`scripts/systems/wave_spawner.gd`, `scripts/core/game_events.gd`, `data/zombies.json`,
one line in `scripts/towers/tower.gd`, tests in `tests/`.

## Slime trail (Melting Circle, `"special": "slime_trail"`)

**Behavior.** While it walks, a Melting Circle drops a slime puddle every `slime_interval`
seconds. Each puddle stays on the path for `slime_lifetime` seconds and fades out. A tower
whose center is within `slime_radius` of a puddle fires slower: its fire rate is multiplied
by `slime_fire_rate_mult`. Puddles stay after the circle dies.

**Rules.**
- Puddles do not stack. A tower in several puddles takes the strongest (lowest) multiplier,
  so a wave of 8 circles cannot freeze a tower (0.6 x 0.6 x 0.6... would).
- Slime stacks with Pentagon buffs by multiplying: `fire_rate * buff_multiplier * slime`.
- The slow is checked when the tower reloads (right after it fires), not every frame. That
  is cheaper and still feels immediate, because reloads happen about once a second.

**Numbers (data/zombies.json).**

| Key | Value | Why |
|---|---|---|
| `slime_interval` | 0.35 s | At speed 115 that is a puddle every ~40 px, a continuous-looking trail. |
| `slime_lifetime` | 4.0 s | Long enough that a slimed lane matters for the next wave group. |
| `slime_radius` | 56 px | The track is 2 cells wide, so a tower in the cell next to the path is 48 px from the center line. 56 px reaches that row only, not the row behind it (80 px). |
| `slime_fire_rate_mult` | 0.6 | 40% slower firing. A guess; tune in playtests. |

**Design choices.**
- Puddles are their own nodes added to the level (not children of the zombie), so they
  outlive the zombie that dropped them.
- The tower asks `SlimePuddle.fire_rate_multiplier_at(position, tree)` instead of the puddle
  pushing a value into towers. If puddles set a variable on towers, each one would also have
  to undo it when it expired or the tower moved, and overlapping puddles would fight over it.
  Asking on reload has no state to clean up.
- Puddles draw at `z_index = -1`, under towers and zombies, with a faint ring showing the
  area they affect.

## Hexagon Host splitting (`"special": "split_on_death"`)

**Behavior.** When a Hexagon Host dies it splits into `split_count` zombies of type
`split_into` (2 Jagged Triangles). They appear on the path where the host died, spread
`split_spread` px apart (18 px) along the path, and grow in with a short pop. The host still
gives its own kill reward; each child gives its normal reward when killed.

**Flow.**
1. `Zombie._on_death` emits `GameEvents.zombie_split(zombie, split_into, split_count)`.
2. `WaveSpawner._on_zombie_split` calls `spawn_zombie(child_id, progress)` for each child,
   at the host's `path_follow.progress` plus an offset. Each child adds 1 to `alive_in_wave`.
3. Then `Zombie._on_death` emits `zombie_killed`, which subtracts 1 for the host.

**Why the order matters.** Godot signals run their handlers immediately, so step 2 finishes
before step 3. If the kill were emitted first and the host were the last zombie in the wave,
`alive_in_wave` would hit 0 and the wave would clear while two triangles were still about to
spawn. The test `wave does not clear until the children die` covers this.

**Why a signal instead of calling the spawner.** The style guide says systems talk through
`GameEvents`. The zombie does not know where the spawner is, and the spawner already owns
path-following and the wave count.

## Fix found along the way: double kills

Shape.take_damage calls `_on_death` every time health is at or below 0. `queue_free` only
removes the node at the end of the frame, so if two towers hit the same zombie in one frame,
the zombie died twice: two rewards, two `zombie_killed` (the wave count dropped by 2), and
for a Hexagon Host, four children. Splash damage (tower specials) would make this common.

Fix: `Zombie` now has a `_gone` flag set in `_cleanup`. `take_damage` returns early once it is
set, and the zombie leaves the `zombies` group so towers stop targeting it that frame.

## Tests

`tests/test_zombie_specials.tscn` runs 20 checks headless and exits with code 1 on failure:

```
godot --headless res://tests/test_zombie_specials.tscn
```

It covers puddle drop rate, puddles outliving the circle, expiry, slow range (48 px slowed,
80 px not), no stacking, strongest puddle wins, a slimed tower reloading 1/0.6 times slower,
children type, count, position and spread, the wave-clear order, and the double-kill guard.

## Debugging notes

- **Proving the tests catch the bugs.** I removed the `_gone` check and re-ran: "one kill
  reward" failed (got 2) and "splits once" failed (got 4 zombies). I swapped the order so
  `zombie_killed` came before `zombie_split`: both wave-clear checks failed. Both pass with
  the real code.
- **Smoke test in the real level.** Loaded `level.tscn`, placed 131 Triangles, ran waves 3 and
  4 at 4x speed: 3 splits, 23 kills (8 circles, 3 hosts, 6 split children, 6 triangles),
  both waves cleared, `alive_in_wave` ended at 0, no errors in the output, and every puddle
  had expired by the end.
- **gdformat touched other files.** Running `gdformat scripts` also reformatted three files
  that are not part of this change (trailing spaces). I reverted those so the PR only holds
  this feature, per the style guide's "do not mix reformatting with behavior changes".

## Open questions (guesses to confirm with the team)

- Slime slows **towers' fire rate** (as docs/ISSUES.md says), not zombies or tower health.
- Puddles are not removed by towers; only time clears them.
- Children spawn at full health and are not briefly invulnerable.
