# Geometry Rot

Shape-based tower defense for ECS 179. The zombies are infected shapes ("the Rot"). Place shapes beside the track, merge them into stronger forms, and stop the Rot from reaching the Core. If a zombie reaches a shape beside the track, it stops and eats it, and the shape turns into a zombie.

**Engine:** Godot 4.3+ (GDScript), GL Compatibility renderer.

## Play it

- **Web version (itch.io):** https://ctran99.itch.io/geometry-rot
- **Trailer:** [https://github.com/user-attachments/assets/587a9bd3-e4e6-4bed-a1f8-332ab3a05005] (source video is in the course Trailers folder)
- **Press kit:** [docs/presskit.md](docs/presskit.md)
- **Run from source:** install Godot 4.3 or newer (standard build, not .NET), click Import, select `project.godot`, and press F5. The main scene is `scenes/main_menu.tscn`.

## Game summary

Geometry Rot is a tower defense game where every tower is a shape and every enemy is a shape that's gone bad. Infected shapes, the Rot, march along a winding track toward the Core in the middle of the screen, and you have 12 waves to stop them. You earn Edges, the game's currency, for every kill and a bonus for every cleared wave, and spend them on four base shapes: Triangles that snipe from long range, Squares that hold the line, Circles that splash groups of zombies, and Pentagons that buff their neighbors.

The heart of the game is merging. Two matching shapes placed side by side can be merged into a stronger form: a Diamond that pierces a whole line of zombies, an Oval that splashes and slows, a Rectangle that walls off the track, or a Hexagon that buffs and heals the shapes around it. Each basic shape is capped at four, and merging frees those slots, so planning pairs matters as much as spending.

The Rot fights back. Zombies that reach a shape beside the track stop and eat it, and the shape turns into a zombie itself. Building close to the track gets you more shots but risks feeding the enemy. Some zombies have tricks of their own: Melting Circles leave slime that slows your towers, Hexagon Hosts split into two Jagged Triangles when they die, and Jagged Triangles ignore slows entirely. Survive all 12 waves with the Core still standing to win.

## How to play (walkthrough)

1. Press **Play**. A short tutorial slideshow explains the game. Skip it with the button or Esc.
2. Pick a shape in the bottom bar and left click an empty grid cell to place it. You can't build on the track or the Core. Right click cancels.
3. Press **Start Wave**. Later waves start automatically, and clearing a wave pays a bonus.
4. To merge, click one shape, then click a shape right next to it. The toast shows which merges are possible and what they cost.
5. Keep long range shapes back from the track. Zombies only shift a short distance sideways, so shapes two or more cells from the track edge can't be eaten. Put a Pentagon or Hexagon next to important shapes, because buffed shapes are infected more slowly.
6. The **Speed** button (or the F key) cycles through faster game speeds.

**Shapes:** Triangle (sniper), Square (wall), Circle (splash), Pentagon (support, buffs neighbors).

**Merges:** Triangle + Triangle = Diamond (pierces a line of zombies), Square + Square = Rectangle (big wall), Circle + Circle = Oval (big splash that slows), Pentagon + Pentagon = Hexagon (bigger buff, heals neighbors), Triangle + Circle = Spike Ball (unfinished).

**Zombies:** Cracked Square (slow, tough), Melting Circle (quick, leaves slime that slows shapes), Jagged Triangle (fast, ignores slow), Hexagon Host (splits into Jagged Triangles when killed).

## Controls

- Left click an empty cell: place the selected shape.
- Left click a shape, then an adjacent shape: merge them.
- Right click: cancel.
- Speed button or F: change game speed.
- Tutorial: Next/Back buttons or arrow keys, Esc to skip.

## Team and roles

| Member | GitHub | Main work|
|---|---|---|
| Mina Beikzadeh | minabeikzadeh | Base game architecture, grid and placement, merge flow, wave flow, infection system, tutorial and main menu, repo setup (PR template, style guide, branch rules, task docs) |
| Quintin Tucker | qttucker | Gameplay Systems Programmer (tower specials): splash, Oval slow and zombie slow/immunity handling, Diamond pierce beam, Pentagon/Hexagon neighbor buffs and repair, visual feedback for tower effects |
| Arya Chaudhari | aryac2004 | Zombie specials (slime trail, split on death), tests, PR reviews, Circle splash balance |
| Will Tran | willTran64 | Balance: economy, build caps, merge fees, infection tuning, HUD updates |

For each member's source files, commits, and PRs, see the claim sections below and the pull request list at https://github.com/minabeikzadeh/GeometryRot/pulls.
## Team Member Contributions

For each member's source files, commits, and PRs, see the sections below and the pull request list at https://github.com/minabeikzadeh/GeometryRot/pulls.

### Mina Beikzadeh (minabeikzadeh)


#### Main Role: Gameplay Programmer (Core Systems)
I built the base game that the rest of the team's work sits on: the grid and tower placement, the click-to-merge flow with adjacency and recipe checks, the wave spawner and wave flow, the Edges economy and Core health, and the `GameEvents` signal bus and JSON data loader that let systems work independently. I also wrote the first version of the infection system, where zombies stop beside a tower, eat it, and turn it into a zombie. Recipes, stats, zombies and waves live in `data/*.json`, so teammates could tune balance without touching code. [Grid and placement](https://github.com/minabeikzadeh/GeometryRot/blob/main/scripts/grid/grid_manager.gd) · [Merge system](https://github.com/minabeikzadeh/GeometryRot/blob/main/scripts/systems/merge_manager.gd) · [Wave spawner](https://github.com/minabeikzadeh/GeometryRot/blob/main/scripts/systems/wave_spawner.gd) · [Signal bus](https://github.com/minabeikzadeh/GeometryRot/blob/main/scripts/core/game_events.gd) · [Infection system](https://github.com/minabeikzadeh/GeometryRot/blob/main/scripts/systems/infection_system.gd) · [Infection PR #8](https://github.com/minabeikzadeh/GeometryRot/pull/8)

#### Sub-Role: UI/UX
I built the player-facing flow around the base game: the main menu with floating shapes and an animated title, the 7-slide tutorial that explains shapes, merging, zombies and infection, the HUD toasts and shape bar, and the Core drawn at the center of the screen. I also generated the winding track and its finer 32 px grid with a script, so new levels only need new waypoints. [Tutorial](https://github.com/minabeikzadeh/GeometryRot/blob/main/scripts/ui/tutorial.gd) · [Main menu](https://github.com/minabeikzadeh/GeometryRot/blob/main/scripts/ui/main_menu.gd) · [Tutorial PR #7](https://github.com/minabeikzadeh/GeometryRot/pull/7) · [Track generator](https://github.com/minabeikzadeh/GeometryRot/blob/main/tools/make_path.py)

#### Contributions outside of roles:
* Set up the repo workflow: PR template with a reviewer section, style guide, contributing guide, branch protection on main, and the task list that split ownership by file. [PR template](https://github.com/minabeikzadeh/GeometryRot/blob/main/.github/pull_request_template.md) · [Style guide](https://github.com/minabeikzadeh/GeometryRot/blob/main/docs/STYLE_GUIDE.md) · [Contributing](https://github.com/minabeikzadeh/GeometryRot/blob/main/docs/CONTRIBUTING.md) · [Tasks](https://github.com/minabeikzadeh/GeometryRot/blob/main/docs/TASKS.md)
* Wrote the issue list for the features I left for teammates (infection, zombie specials, tower specials, sound, levels). [Issues](https://github.com/minabeikzadeh/GeometryRot/blob/main/docs/ISSUES.md)
* Wrote and filled in the Initial Plan, and the team's readme structure.
* Reviewed teammates' work: commented on [PR #9](https://github.com/minabeikzadeh/GeometryRot/pull/9) (scope, project version bump, lost splash ring, hardcoded numbers) and merged [PR #10](https://github.com/minabeikzadeh/GeometryRot/pull/10), Arya's fix for duplicate functions that broke main.

#### Joint contributions:
* My infection system and wave bonus were integrated and tuned by Will in PR #8 and PR #9 (crowd bonus, tower resistance, bonus cap, and spawning infected towers at the nearby path point). The base structure is mine, and the tuning is his.
* Arya's review of PR #8 caught that my `spawn_zombie` change conflicted with her split-zombie work. Will resolved that conflict and the `hud.gd` conflict from PR #7 ([PR #13](https://github.com/minabeikzadeh/GeometryRot/pull/13)) when merging.
* Quintin's tower specials (splash, pierce, buffs) and Arya's zombie specials were built on my tower, zombie, grid and signal code.
* I used Claude (an AI assistant) to help write much of the base code and the docs. I directed the design, tested the game, and made the decisions described in my claims below.

### Quintin Tucker (qttucker)

#### Main Role:

#### Sub-Role:

#### Contributions outside of roles:

#### Joint contributions:

### Arya Chaudhari (aryac2004)

#### Main Role: Game Logic (zombie specials)

I designed and integrated the zombie special abilities: Melting Circles drop slime puddles that slow nearby towers' fire rate, and Hexagon Hosts split into two Jagged Triangles where they die. This covered the zombie, spawner, and event-bus changes ([PR #5](https://github.com/minabeikzadeh/GeometryRot/pull/5)), the numbers in `data/zombies.json`, the design spec ([docs/specs/zombie_specials.md](docs/specs/zombie_specials.md)), and a fix for zombies dying twice when two towers hit them in the same frame.

#### Sub-Role: Gameplay Testing

I wrote 20 headless tests for the zombie specials ([tests/test_zombie_specials.gd](tests/test_zombie_specials.gd)), including tests that fail without the double-kill fix. I also playtested tower balance, found that Circle splash almost never hit more than one zombie, measured it with a test scene ([tools/measure_splash.tscn](tools/measure_splash.tscn)), and fixed it in [PR #11](https://github.com/minabeikzadeh/GeometryRot/pull/11).

#### Contributions outside of roles:

- Fast-forward button in the HUD (1x/2x/3x, F key), later extended to 5x by Will.
- Fixed main after a merge left duplicate functions in `tower.gd` ([PR #10](https://github.com/minabeikzadeh/GeometryRot/pull/10)).
- Reviewed teammates' PRs: [#8](https://github.com/minabeikzadeh/GeometryRot/pull/8#discussion_r4820399616) and [#9](https://github.com/minabeikzadeh/GeometryRot/pull/9#issuecomment-7470459749).
- Press kit ([docs/presskit.md](docs/presskit.md)).

#### Joint contributions:

- The slime slow multiplies with Quintin's Pentagon buffs in `tower.gd`, coordinated with him as the tower owner.
- The Circle splash radius change was agreed with Quintin.
- Will's tower rework and economy changes were integrated with the zombie specials in PR #9.

### Chai Tran (willTran64)

#### Main Role: Gameplay Designer (Balance)

I used playtests to tune tower roles, the economy, and the incentives to merge towers. Early runs favored stacking Triangles, since one tower could cover several parts of the track. I shortened the Triangle's range from 260 to 128 pixels and raised its damage per shot from 8 to 24. That made its placement matter more and gave the merged Diamond a reason to exist beyond its piercing attack. I also adjusted infection resistance so fragile damage towers and front-line walls served different jobs. [Tower stats](data/shapes.json) · [Balance PR #9](https://github.com/minabeikzadeh/GeometryRot/pull/9)

I raised starting Edges from 150 to 200 to give players more opening options, then tapered kill rewards and capped wave-clear bonuses to keep late-game spending meaningful. I capped each basic shape at four towers and left merged shapes uncapped. When testing showed that four scattered towers could block further building, I added a sell option that refunds half the purchase price and frees a slot. [Balance settings](data/balance.json) · [Build and sell logic](scripts/core/game_manager.gd)

#### Sub-Role: Gameplay Programmer (Systems Integration)

I added build counts, merge prices, and sell feedback to the HUD, and updated the grid preview so players could inspect a placed tower's range. I also helped resolve overlaps between the tutorial, infection, and balance branches. [HUD](scripts/ui/hud.gd) · [Range preview](scripts/grid/grid_manager.gd) · [Tutorial PR #13](https://github.com/minabeikzadeh/GeometryRot/pull/13) · [Infection PR #8](https://github.com/minabeikzadeh/GeometryRot/pull/8)

#### Contributions outside of roles:

- Helped package and publish the merged web build and verified that it launches on itch.io. [Play Geometry Rot](https://ctran99.itch.io/geometry-rot)

#### Joint contributions:

- Worked with Mina and Arya through PR review to integrate the balance changes with the team's infection, zombie, and tower systems. The merged build passed the zombie-specials tests and cleared all 12 waves in a Godot 4.3 automated playthrough. [PR #9 review and changes](https://github.com/minabeikzadeh/GeometryRot/pull/9)

## Individual competency claims

### Mina Beikzadeh (minabeikzadeh)

**AI disclosure.** I used Claude while building this project. It helped write the initial skeleton, fis zome bugs and edit this README, evrything else was done by me including the code, the design and decisions, ran and tested the game, resolved merge conflicts, and reviewed teammates' PRs. 

#### Claim 1: Versioning and Team Development (Developed)

- **Problem:** Four people needed to work in parallel on one Godot project without breaking main, and scene files cause merge conflicts.
- **My contribution and decisions:** I set up the workflow: one branch per feature, small PRs, a PR template with a checklist, branch protection on main, and a rule that scenes are edited by one person at a time. I wrote `docs/CONTRIBUTING.md` and `docs/TASKS.md` to split ownership by file. I resolved real merge conflicts: a README conflict and a rejected push, and the `spawn_zombie` signature conflict on PR #8. I opened separate PRs for separate changes (#7 menu and tutorial, #8 infection and balance).
- **Evidence:** [.github/pull_request_template.md](.github/pull_request_template.md), [docs/CONTRIBUTING.md](docs/CONTRIBUTING.md), [docs/TASKS.md](docs/TASKS.md), [PR #7](https://github.com/minabeikzadeh/GeometryRot/pull/7), [PR #8](https://github.com/minabeikzadeh/GeometryRot/pull/8), [commit history](https://github.com/minabeikzadeh/GeometryRot/commits/main). [add link to the commit where you resolved a conflict]
- **How it supports the level:** It shows the versioning workflow applied to a specific problem: parallel work, conflicts found and resolved, and a PR process that caught a real bug before it merged (Arya's review of #8 found the `spawn_zombie` conflict that would have given split zombies a huge health multiplier).

#### Claim 2: Code Standards and Review (Developed)

- **Problem:** Code from four people needed one style and a review process so bugs get caught before merging.
- **My contribution and decisions:** I wrote `docs/STYLE_GUIDE.md` (gdformat and gdlint, balance in JSON, one signal bus) and the PR template's reviewer section, which requires a specific comment instead of "LGTM". I got the code to pass gdlint with 0 errors. I reviewed teammates' PRs: I approved #10 (duplicate function fix), requested changes on #9 (scope, `project.godot` version bump, lost splash ring, hardcoded numbers), and reviewed #11.
- **Evidence:** [docs/STYLE_GUIDE.md](docs/STYLE_GUIDE.md), [PR #10 review](https://github.com/minabeikzadeh/GeometryRot/pull/10), [PR #9 review](https://github.com/minabeikzadeh/GeometryRot/pull/9), [PR #11 review](https://github.com/minabeikzadeh/GeometryRot/pull/11).
- **How it supports the level:** The style guide was applied to real code (lint fixes), and the reviews found concrete problems: a duplicate function that stops Godot from parsing the script, a project version bump that affects everyone, and hardcoded balance numbers.

#### Claim 3: System Interrelations (Mastered)

- **Problem:** Towers, zombies, waves, economy, merging and infection all affect each other, and adding one system must not break the others.
- **My contribution and decisions:** I chose a signal bus (`GameEvents`) over direct references so systems can change independently, and data-driven JSON for shapes, merges, zombies and waves so balance changes need no code changes. I wrote the first version of the infection system, which connects zombies, towers, the grid, the spawner and the economy: a zombie stops beside a tower and eats it, the tower's `infect_progress` fills, and the finished tower becomes a zombie through the spawner while the grid cell is freed and `tower_removed` and `tower_infected` fire. I also built the wave bonus and speed controls on the same signals. Will later tuned parts of this in #9 (crowd bonus, tower resistance, bonus cap); the first version and the structure are mine.
- **Why I chose this approach, and what I evaluated:** I used signals instead of direct calls so a change in one system (for example tower infection) would not require editing the others. The cost is that connections are harder to trace, so I documented the signals in `docs/ARCHITECTURE.md`. I tested infection by placing a shape next to the track versus two cells away and at first it was eeating everything so I changred it to only figures 1.5 pixels away. When branches were combined, review found two integration bugs: the `spawn_zombie` signature conflict between my infection branch and Arya's split-zombie work (found in Arya's review of #8,), and a splash ring lost in a merge (found in my review of #9) which was fixed.
- **Evidence:** [scripts/core/game_events.gd](scripts/core/game_events.gd), [scripts/systems/infection_system.gd](scripts/systems/infection_system.gd), [scripts/zombies/zombie.gd](scripts/zombies/zombie.gd), [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md), [PR #8](https://github.com/minabeikzadeh/GeometryRot/pull/8).
- **How it supports the level:** I focused on making the systems work together, not just making each feature work alone. The modular design (signals plus JSON data) is why teammates could add tower specials, zombie specials and balance changes in separate PRs without rewriting my code. The integration bugs above came from combining branches, and review caught them before they shipped.

#### Claim 4 (backup): Game Systems (Mastered)

- **Problem:** Building towers, merging them, and waves needed to work as a coherent game loop.
- **My contribution and decisions:** I built the grid and tower placement system, the click-to-merge flow with adjacency and recipe checks, and the wave rewards. I decided to keep merge recipes in JSON so we could add or change combinations without editing the code, and I made the wave system pay a bonus for clearing each wave. Teammates later added build limits and merge fees (#9), which build on my placement and merge code.
- **Evidence:** [scripts/grid/grid_manager.gd](scripts/grid/grid_manager.gd), [scripts/systems/merge_manager.gd](scripts/systems/merge_manager.gd), [scripts/systems/wave_spawner.gd](scripts/systems/wave_spawner.gd), [data/merges.json](data/merges.json). 
- **How it supports the level:** I built several core parts of the game loop and made decisions that kept them easy to maintain and expand: recipes in data, one place for placement rules, and waves defined in JSON. I tested the merge flow by placing two Triangles side by side and merging them, then trying cases that should fail: two Triangles that were not adjacent, and a Triangle with a Square (no recipe). Each failure should show a toast instead of silently doing nothing. Early on, the merged shape appeared in the wrong place for one frame because its position was set before it was added to the grid. I fixed this by adding it to the grid first and then setting its position. I also made merge_failed send a specific message ("Shapes must be side by side to merge", "has no recipe") so a player can tell why the merge didn't work.
- 
### Quintin Tucker (qttucker)

**Role:** Gameplay Systems Programmer (Main Role) / Systems & Data (Sub-Role) — tower specials and data-driven shape behaviors.

**AI disclosure.** I used AI tools to help debug issues, match the repository's coding style, and help draft and format these README claims. I personally designed, implemented, verified, and tested the tower special behaviors, visual feedback, and data-driven changes across my branches and PRs.

#### Claim 1: Engine Usage (Developed)

- **Problem:** Implementing four distinct tower specials (splash, slow, full-range pierce, and adjacent support buffs/repair) in Godot 4 without introducing physics-body overhead, stale node references, or brittle scene paths.
- **My contribution and decisions:**
  - Used Godot's `Geometry2D.get_closest_point_to_segment()` in `Tower._pierce()` ([scripts/towers/tower.gd](scripts/towers/tower.gd#L135-L143)) to compute capsule/segment hit detection along Diamond's full range rather than spawning temporary `Area2D` or `RayCast2D` nodes per shot.
  - Handled Godot's deferred `queue_free()` node lifecycle with `_live_zombies()` ([scripts/towers/tower.gd](scripts/towers/tower.gd#L104-L106)), filtering `get_tree().get_nodes_in_group("zombies")` on `health > 0.0` so splash and pierce attacks do not re-hit zombies that already died earlier in the same frame.
  - Bound each tower to the grid via safe scene-tree parenting (`_grid = get_parent() as GridManager` in `_ready()`, [scripts/towers/tower.gd](scripts/towers/tower.gd#L22-L24)) with null checks instead of hardcoded relative paths (`get_node("../../Grid")`), matching how both `GameManager` and `MergeManager` instantiate towers under `Grid`.
  - Used Godot's 2D CanvasItem drawing pipeline (`_draw()`, `to_local()`, `draw_arc()`, `draw_line()`) and guarded buff redraws with `is_equal_approx(best, buff_multiplier)` ([scripts/towers/tower.gd](scripts/towers/tower.gd#L81-L83)) so towers only call `queue_redraw()` when their buff state actually changes.
- **Evidence:** [scripts/towers/tower.gd](scripts/towers/tower.gd) (lines 22–24, 75–90, 104–106, 135–159), commit [fda37d7](https://github.com/minabeikzadeh/GeometryRot/commit/fda37d7) (`_live_zombies` and splash arc), commit [2c155d3](https://github.com/minabeikzadeh/GeometryRot/commit/2c155d3) (`Geometry2D` pierce beam), commit [6254652](https://github.com/minabeikzadeh/GeometryRot/commit/6254652) (`_grid` parenting and dirty-checked redraws), [PR #1](https://github.com/minabeikzadeh/GeometryRot/pull/1), [PR #3](https://github.com/minabeikzadeh/GeometryRot/pull/3), [PR #4](https://github.com/minabeikzadeh/GeometryRot/pull/4), [PR #6](https://github.com/minabeikzadeh/GeometryRot/pull/6).
- **How it supports the level:** Rather than following a single boilerplate pattern, I applied multiple Godot engine services (`Geometry2D`, scene groups, typed parent lookup, and CanvasItem custom drawing) to distinct gameplay problems and explicitly diagnosed engine-specific pitfalls—most notably deferred deletion via `queue_free()` causing same-frame dead nodes to remain in scene-tree groups.

#### Claim 2: Game Systems (Developed)

- **Problem:** Base and merged towers all behaved as single-target shooters in the skeleton, leaving Circle, Diamond, Oval, Pentagon, and Hexagon without mechanical differentiation or data-driven tuning hooks.
- **My contribution and decisions:**
  - Replaced single-target `_attack()` logic with a data-driven `match stats["special"]` dispatcher ([scripts/towers/tower.gd](scripts/towers/tower.gd#L111-L122)) handling `splash`, `splash_slow`, and `pierce`, and extended [data/shapes.json](data/shapes.json#L4-L10) with balance parameters (`slow_mult`, `slow_duration`, `pierce_width`, `repair_per_sec`) so tuning requires no script edits.
  - Implemented Oval's slow effect across `Tower._splash()` and `Zombie.apply_slow()` ([scripts/zombies/zombie.gd](scripts/zombies/zombie.gd#L85-L100)) with explicit combat rules: Jagged Triangles (`ignore_slow`) shrug off the debuff, multiple hits take the strongest multiplier (`minf`) and refresh the remaining duration (`maxf`) without stacking to zero speed, and `speed_multiplier` resets cleanly to `1.0` on expiration.
  - Designed Pentagon (`buff_adjacent`) and Hexagon (`buff_and_repair`) support rules ([scripts/towers/tower.gd](scripts/towers/tower.gd#L73-L90)) as pull-based per-frame neighbor queries via `_grid.get_adjacent_towers(cell)`, where the strongest neighbor wins (no multiplicative buff stacking) and Hexagon continuously calls `n.heal(repair_per_sec * delta)`. Polling neighbors every frame rather than scattering recalculation callbacks across placement, merge, sale, and infection prevented stale buffs when teammates later added tower infection (which also reads `tower.buff_multiplier` for infection resistance) and slime fire-rate debuffs.
  - Delivered each mechanic in a focused feature branch and stacked PR sequence ([PR #1](https://github.com/minabeikzadeh/GeometryRot/pull/1) → [PR #2](https://github.com/minabeikzadeh/GeometryRot/pull/2) → [PR #3](https://github.com/minabeikzadeh/GeometryRot/pull/3) → [PR #4](https://github.com/minabeikzadeh/GeometryRot/pull/4) → [PR #6](https://github.com/minabeikzadeh/GeometryRot/pull/6)), and later signed off on raising Circle's `splash_radius` in `data/shapes.json` after playtesting showed 60 px rarely caught two zombies given wave spawn spacing.
- **Evidence:** [scripts/towers/tower.gd](scripts/towers/tower.gd) (lines 54–90, 111–143), [scripts/zombies/zombie.gd](scripts/zombies/zombie.gd) (lines 85–100), [data/shapes.json](data/shapes.json) (lines 4–10), commits [fda37d7](https://github.com/minabeikzadeh/GeometryRot/commit/fda37d7), [5872fc6](https://github.com/minabeikzadeh/GeometryRot/commit/5872fc6), [2c155d3](https://github.com/minabeikzadeh/GeometryRot/commit/2c155d3), [6254652](https://github.com/minabeikzadeh/GeometryRot/commit/6254652), [PR #1](https://github.com/minabeikzadeh/GeometryRot/pull/1)–[PR #4](https://github.com/minabeikzadeh/GeometryRot/pull/4), and [PR #6](https://github.com/minabeikzadeh/GeometryRot/pull/6).
- **How it supports the level:** This demonstrates applying system-design rules (dispatch, status-effect invariants, non-stacking caps, immunity counterplay, and stale-state-free spatial buffs) across five distinct tower behaviors while keeping balance in JSON and cleanly integrating with teammates' zombie, merge, slime, and infection systems.

#### Claim 3: Interaction Design (Developed)

- **Problem:** Because Geometry Rot renders all shapes procedurally without sprite sheets or floating combat text, players cannot tell whether splash hit neighboring zombies, how far a pierce beam reaches, which zombies are slowed (or immune), or which towers are receiving a Pentagon/Hexagon buff.
- **My contribution and decisions:**
  - **Splash area legibility:** Added a fading impact ring (`draw_arc(end, splash_radius, ...)` in [scripts/towers/tower.gd](scripts/towers/tower.gd#L157-L159)) synced to `SHOT_DURATION` and tinted with `shape_color` so the drawn circle matches the exact `splash_radius` used in damage calculation.
  - **Pierce trajectory legibility:** Overwrote `_shot_pos = end` in `Tower._pierce()` ([scripts/towers/tower.gd](scripts/towers/tower.gd#L138)) so the existing shot line renders across the full range vector rather than terminating at the first target, visually matching the full-length piercing hitbox.
  - **Slow status and immunity contrast:** Added `SLOW_TINT` (`#7fb8ff`) outline lerping in `Zombie._draw()` ([scripts/zombies/zombie.gd](scripts/zombies/zombie.gd#L10), [lines 144–147](scripts/zombies/zombie.gd#L144-L147)) whenever `_slow_time > 0.0`. Slowed zombies shift visibly icy-blue while immune Jagged Triangles keep their normal outline, teaching the immunity rule directly through play.
  - **Spatial support coverage:** Added an inner magenta ring (`BUFF_COLOR = #ff7de1` at `radius * 0.45`, matching Pentagon/Hexagon's palette) in `Tower._draw()` ([scripts/towers/tower.gd](scripts/towers/tower.gd#L6), [lines 148–149](scripts/towers/tower.gd#L148-L149)) for any tower with `buff_multiplier > 1.0`, giving immediate placement, merge, and removal feedback on which neighbors are buffed.
- **Evidence:** [scripts/towers/tower.gd](scripts/towers/tower.gd) (lines 6, 138, 146–159), [scripts/zombies/zombie.gd](scripts/zombies/zombie.gd) (lines 10, 144–147), commits [fda37d7](https://github.com/minabeikzadeh/GeometryRot/commit/fda37d7), [5872fc6](https://github.com/minabeikzadeh/GeometryRot/commit/5872fc6), [2c155d3](https://github.com/minabeikzadeh/GeometryRot/commit/2c155d3), [6254652](https://github.com/minabeikzadeh/GeometryRot/commit/6254652).
- **How it supports the level:** Each hidden combat rule is paired with an immediate, geometrically accurate, color-coded visual cue built into the procedural rendering style. The cues distinguish active states from exceptions (e.g., slowed zombies vs. immune Jagged Triangles, buffed vs. unbuffed neighbors) without cluttering the HUD.


### Arya Chaudhari (aryac2004)

**Role:** Game Logic , sub role was Gameplay Testing

**AI disclosure.** I used Claude (AI) throughout this project the splash measurement tool, and helped draft these claims. It also playtested and observed the Circle splash problem, ran the measurements and resolved merge conflicts.
lin
#### Claim 1: Versioning and Team Development (Developed)

- **Problem:** Landing a feature that touched files owned by three teammates (`zombie.gd`, `wave_spawner.gd`, `tower.gd`, `hud.gd`) while main kept moving underneath it, without breaking the project for everyone else.
- **My contribution and decisions:**
  - Built zombie specials on my own branch (`Arya`) and opened [PR #5](https://github.com/minabeikzadeh/GeometryRot/pull/5), keeping it to the feature files only. Godot 4.7 re-saved `project.godot`, `main_menu.tscn`, and `shapes.json` with no real content changes; I discarded those instead of committing them.
  - When Quintin's tower specials landed on main first, I merged main into my branch and resolved the `zombie.gd` conflict so both sets of changes were kept (commit [0f73cf2](https://github.com/minabeikzadeh/GeometryRot/commit/0f73cf2)).
  - I merged PR #5 before it was reviewed, and the merge silently left two copies of `_update_buff()` and `_repair_neighbors()` in `tower.gd`. Godot could no longer parse `Tower`, so main stopped running. I traced the parse error to the merge, removed only the duplicates in a separate [PR #10](https://github.com/minabeikzadeh/GeometryRot/pull/10) (commit [971cc52](https://github.com/minabeikzadeh/GeometryRot/commit/971cc52)), and waited for Mina's approval before merging.
  - Kept the Circle balance change in its own [PR #11](https://github.com/minabeikzadeh/GeometryRot/pull/11) on a fresh branch from main, after getting the owner's approval.
- **Evidence:** [PR #5](https://github.com/minabeikzadeh/GeometryRot/pull/5), [PR #10](https://github.com/minabeikzadeh/GeometryRot/pull/10), [PR #11](https://github.com/minabeikzadeh/GeometryRot/pull/11), commits [0f73cf2](https://github.com/minabeikzadeh/GeometryRot/commit/0f73cf2) (merging main and resolving the conflict) and [971cc52](https://github.com/minabeikzadeh/GeometryRot/commit/971cc52) (the duplicate-function fix).
- **How it supports the level:** It shows the team's git process applied under real problems: a conflict with a teammate's work, and a "clean" merge that still broke main. I diagnosed it, fixed it in an isolated reviewed PR, and changed my process: I now open the project in Godot after every update from main, before pushing.

#### Claim 2: Code Standards and Review (Developed)

- **Problem:** Integration branches were combining several people's work, and conflicts could merge "cleanly" while still breaking behavior.
- **My contribution and decisions:**
  - Reviewed Mina's [PR #8](https://github.com/minabeikzadeh/GeometryRot/pull/8#discussion_r4820399616): its `spawn_zombie(zombie_id, hp_mult)` clashed with main's `spawn_zombie(zombie_id, progress)`, so resolving the conflict by keeping #8's version would pass split children's path position in pixels as their health multiplier (thousands of times normal health). I suggested a single signature with both parameters, which is what main uses now ([wave_spawner.gd line 40](https://github.com/minabeikzadeh/GeometryRot/blob/28a7d72/scripts/systems/wave_spawner.gd#L40)).
  - Reviewed Will's [PR #9](https://github.com/minabeikzadeh/GeometryRot/pull/9#issuecomment-7470459749) and requested changes: merge conflicts with main, the Circle splash ring deleted from `tower.gd` (which I traced to his merge of my older `Arya` branch at `3f86430`, from before I combined my work with Quintin's), gdlint failures, a hardcoded merge fee that the style guide says belongs in `data/*.json`, and a difficulty question backed by a headless test.
  - Checked my own code against `docs/STYLE_GUIDE.md`: gdlint caught a constant declared after `@export` in `hud.gd`, which I fixed; the split goes through a new `GameEvents.zombie_split` signal ([game_events.gd line 33](https://github.com/minabeikzadeh/GeometryRot/blob/28a7d72/scripts/core/game_events.gd#L33)) documented in `docs/ARCHITECTURE.md`; all slime and split numbers live in `data/zombies.json`; and I left other members' pre-existing gdformat failures out of my PRs.
- **Evidence:** [PR #8 review](https://github.com/minabeikzadeh/GeometryRot/pull/8#discussion_r4820399616), [PR #9 review](https://github.com/minabeikzadeh/GeometryRot/pull/9#issuecomment-7470459749), [PR #10 description](https://github.com/minabeikzadeh/GeometryRot/pull/10), Mina's Claim 1 above (notes that my #8 review caught the `spawn_zombie` bug before it merged).
- **How it supports the level:** Both reviews name the file, the exact problem, its consequence, and a fix, not just "LGTM". One caught a real bug before merge, confirmed by its author. The other traced a lost feature back through the merge history, including to my own branch.

#### Claim 3: Interaction Loops (Developed)

- **Problem:** The base loop (place towers, watch the wave, adjust) had no enemies that pushed back on where or when you build, so placement decisions never changed between waves.
- **My contribution and decisions:**
  - **Slime trail:** Melting Circles drop puddles that slow any tower within 56 px to 60% fire rate for 4 s ([slime_puddle.gd](https://github.com/minabeikzadeh/GeometryRot/blob/28a7d72/scripts/zombies/slime_puddle.gd), [zombie.gd `_update_slime`](https://github.com/minabeikzadeh/GeometryRot/blob/28a7d72/scripts/zombies/zombie.gd#L140)). The radius only reaches the row of cells next to the path, which makes that row high reward (most shots) but high risk. Within a wave the player sees towers slow down; across waves they learn to build one row back or kill circles early.
  - **Split on death:** A dying Hexagon Host releases 2 Jagged Triangles where it died ([zombie.gd `_on_death`](https://github.com/minabeikzadeh/GeometryRot/blob/28a7d72/scripts/zombies/zombie.gd#L194-L199), [wave_spawner.gd `_on_zombie_split`](https://github.com/minabeikzadeh/GeometryRot/blob/28a7d72/scripts/systems/wave_spawner.gd#L63-L69)), so a kill near the exit can still leak. The player learns to deal damage early on the path.
  - **Diagnosed a loop-breaking case:** if slows stacked (0.6 × 0.6 × …), a wave of 8 circles could freeze a tower completely, leaving nothing to respond to. Puddles don't stack; a tower takes only the strongest single slow ([slime_puddle.gd lines 22–28](https://github.com/minabeikzadeh/GeometryRot/blob/28a7d72/scripts/zombies/slime_puddle.gd#L22-L28)).
  - **Wave-clear order:** split children spawn before the host's kill is counted, so a wave can't end while its children are still alive. The bug this prevents is covered by the test "wave does not clear until the children die".
  - Added fast forward (1x/2x/3x, later extended to 5x by Will; F key, [hud.gd lines 106–141](https://github.com/minabeikzadeh/GeometryRot/blob/28a7d72/scripts/ui/hud.gd#L106-L141)) to shorten the waiting part of the loop.
- **Evidence:** [slime_puddle.gd](https://github.com/minabeikzadeh/GeometryRot/blob/28a7d72/scripts/zombies/slime_puddle.gd), [zombie.gd](https://github.com/minabeikzadeh/GeometryRot/blob/28a7d72/scripts/zombies/zombie.gd) (lines 140, 194–199), [wave_spawner.gd](https://github.com/minabeikzadeh/GeometryRot/blob/28a7d72/scripts/systems/wave_spawner.gd) (lines 63–69), [docs/specs/zombie_specials.md](docs/specs/zombie_specials.md), [tests/test_zombie_specials.gd](tests/test_zombie_specials.gd) (20 headless checks, all passing on current main), [PR #5](https://github.com/minabeikzadeh/GeometryRot/pull/5).
- **How it supports the level:** Each special adds a rule the player learns through Cook's loop (action → system response → feedback → updated mental model) at two time scales: within a wave and across waves. The design decisions (radius tied to grid rows, no stacking, spawn order) were made to keep the loop readable and answerable.

#### Claim 4: Evaluation and Iteration (Developed)

- **Problem:** While playtesting, Circle towers almost never hit more than one zombie, except on Hexagon splits. Circle played like a weaker, more expensive Triangle, and its splash special made no visible difference.
- **My contribution and decisions:**
  - Diagnosed the cause from the data: Circle's `splash_radius` was 60 px, but waves spawn zombies about 84–116 px apart, so a second zombie was rarely in range.
  - Measured it instead of relying on feel, using a test scene that places 8 Circles, plays waves 1–5, and counts zombies damaged per shot ([tools/measure_splash.tscn](tools/measure_splash.tscn)). At 60 px, **11%** of shots hit 2+ zombies (1.14 per shot, 552 shots).
  - Got Quintin's approval as tower specials owner, then raised Circle's `splash_radius` to 120 in `data/shapes.json` in its own [PR #11](https://github.com/minabeikzadeh/GeometryRot/pull/11) ([approval](https://github.com/minabeikzadeh/GeometryRot/pull/11#pullrequestreview-6272379274)).
  - Re-measured on the same waves: **59%** (1.96 per shot, 392 shots). Playing it by hand, splash went from only catching Hexagon split children to hitting groups on almost every shot, and the wider splash ring made the area of effect easy to see. Both measurements were taken on the 5-wave build before PRs #8 and #9 merged, so rerunning the tool on the current 12-wave build gives different absolute numbers.
- **Evidence:** [docs/playtests/circle_splash.md](docs/playtests/circle_splash.md) (observation, cause, change, results), [tools/measure_splash.gd](tools/measure_splash.gd), [PR #11](https://github.com/minabeikzadeh/GeometryRot/pull/11), [approval on PR #11](https://github.com/minabeikzadeh/GeometryRot/pull/11#pullrequestreview-6272379274).
- **How it supports the level:** It follows the full cycle: observe a real interaction problem in play, identify its cause, revise the game with the owner's agreement, and verify the result with the same measurement before and after.


### willTran64

**Main role — Gameplay Designer (Balance).** I tuned tower stats, build limits, merge costs, infection rates, and wave rewards.

**Sub-role — Gameplay Programmer (Systems Integration).** I added HUD feedback for the balance changes and helped integrate the tutorial, infection, and balance branches.

**AI disclosure.** I used AI throughout this project. Specifically, I used AI to help with debugging and testing numerous things, like the ranges on towers, correct timings for zombie tower infection, and correct economy management(correct number of edges subtracted/added). I also used it to help me build a plan for my code, like double checking if my functions had all the parameters they needed. Additionally, I used it as a diagnostic tool for resolving merge conflicts and for help making claims.

#### Claim 1 — Code Standards and Review (Developed)

- **Problem** — The build cap needed to stay consistent across the placement code and the HUD. During PR review, teammates also flagged an unintended Godot version change and a missing Circle splash animation.
- **My contribution and decisions** — I put each basic tower’s `build_limit` in `data/shapes.json`. Both `game_manager.gd` and `hud.gd` read that value, so changing a cap updates what the game enforces and what the player sees. I used the team’s existing `GameEvents` signals to refresh the HUD when towers are placed, merged, or removed. After review, I restored the Godot 4.3 setting in `project.godot` and brought back the `draw_arc()` call in `tower.gd` that shows the Circle’s splash area after a hit.
- **Evidence** — [Team rules for JSON data and signals](https://github.com/minabeikzadeh/GeometryRot/blob/b16b551/docs/STYLE_GUIDE.md#L25-L30), [tower data](https://github.com/minabeikzadeh/GeometryRot/blob/b16b551/data/shapes.json#L2-L5), [placement checks](https://github.com/minabeikzadeh/GeometryRot/blob/b16b551/scripts/core/game_manager.gd#L55-L71), [PR #9 review](https://github.com/minabeikzadeh/GeometryRot/pull/9#issuecomment-7470459749), [Godot version commit](https://github.com/minabeikzadeh/GeometryRot/commit/755a322), [restored splash ring](https://github.com/minabeikzadeh/GeometryRot/blob/b16b551/scripts/towers/tower.gd#L154-L159).
- **How it supports the level** — I followed specific conventions from the project’s style guide and used peer review to correct two changes that affected the shared project.

#### Claim 2 — Versioning and Team Development (Developed)

- **Problem** — The tutorial, infection, and balance branches overlapped with teammates’ changes to the HUD, zombie spawning, and tower effects.
- **My contribution and decisions**
  - **Tutorial and menu** — I prepared PR #13 as a follow up to PR #7. In `hud.gd`, I kept the tutorial setup and `main`’s three speed toggle. I kept the wave bonus notification conditional so the HUD could run before the infection branch’s bonus signal was available. [Original PR #7](https://github.com/minabeikzadeh/GeometryRot/pull/7) · [Follow-up PR #13](https://github.com/minabeikzadeh/GeometryRot/pull/13) · [HUD resolution](https://github.com/minabeikzadeh/GeometryRot/commit/804ec14)
  - **Infection and waves** — I worked through the PR #8 conflict after Arya pointed out that split zombies passed their path position in the same argument slot that the infection branch used for health scaling. The resolution gave `spawn_zombie()` separate `progress` and `hp_mult` parameters. The tested code in PR #9 keeps both the infection contact helpers and the slime trail logic in `zombie.gd`. [Arya’s review](https://github.com/minabeikzadeh/GeometryRot/pull/8#discussion_r4820399616) · [Working spawn code](https://github.com/minabeikzadeh/GeometryRot/blob/b16b551/scripts/systems/wave_spawner.gd#L28-L67) · [Integrated zombie code](https://github.com/minabeikzadeh/GeometryRot/blob/b16b551/scripts/zombies/zombie.gd#L129-L153)
  - **Balance** — I used a separate checkout for the PR #9 integration so I could preserve my unfinished local edits. The merge kept the four circle build cap from my branch and the 120-pixel splash radius from `main`. I had the result tested in Godot 4.3 and pushed the tested commit to the existing PR branch. [PR #9](https://github.com/minabeikzadeh/GeometryRot/pull/9) · [Merge resolution](https://github.com/minabeikzadeh/GeometryRot/commit/b16b551)
- **How it supports the level** — I worked through conflicts across related branches, used teammate feedback to decide which behavior to preserve, and kept the resulting changes in the team’s PR workflow.

#### Claim 3 — Game Design Reasoning (Mastered)

- **Problem** — In my early playtests, building more Triangles was the easiest answer to most waves. A Triangle near the start could shoot enemies near the end and still deal enough damage to justify the placement. Triangles and Circles could also stand in exposed spots and deal damage while they were being attacked, which made it hard to justify spending Edges on a Square. Later in a run, I earned Edges faster than I could spend them, so I could fill the board with the same towers. I wanted the game to give players reasons to choose specific positions, use different tower roles, and merge their basic towers.
- **My contribution and decisions**
  - **I tested how much of the track a Triangle should cover.** I tried several shorter ranges. My first reductions went too far and left the Triangle with too little useful coverage. I increased the range in steps and checked which parts of the track it could hit from the positions I was testing. At **128 pixels, down from 260**, a well-placed Triangle could cover two nearby bends in the same region, such as the middle of the route, while its reach stayed within that region in those placements. I raised damage per shot from **8 to 24** to reward finding a good position despite the shorter range. I gave the merged Diamond **160 pixels** of range, one grid cell more than the Triangle, and kept its piercing attack. That gives a player a reason to merge two Triangles when the extra reach or a straight stretch of track makes the Diamond useful. [Triangle and Diamond stats](https://github.com/minabeikzadeh/GeometryRot/blob/b16b551/data/shapes.json#L2-L8) · [Grid cell size](https://github.com/minabeikzadeh/GeometryRot/blob/b16b551/scripts/grid/grid_manager.gd#L4-L8)
  - **I made the front line a different job from dealing damage.** In playtests, I could place a Triangle or Circle in a risky spot and still get damage out of it while it absorbed pressure. I changed how long some towers could hold out against infection. Triangles and Diamonds take **half as long** to infect, and the Rectangle takes **50% longer**. I wanted a Square or Rectangle to be a worthwhile choice for an exposed tile, with damage towers farther back. That also gives players a reason to build around a strong position, such as using a Hexagon to buff a merged damage tower that already covers a good stretch of the track. [Tower infection modifiers](https://github.com/minabeikzadeh/GeometryRot/blob/b16b551/data/shapes.json#L2-L8) · [Infection rate calculation](https://github.com/minabeikzadeh/GeometryRot/blob/b16b551/scripts/systems/infection_system.gd#L64-L80)
  - **I treated the opening budget and late-game spending as separate problems.** I raised starting Edges from **150 to 200** so players had more freedom to put together an opening defense. To keep later purchases meaningful, I capped the wave-clear bonus at **60 Edges** and tapered kill rewards after wave 3 until they reached **half value in wave 8**. I also set a cap of **four towers per basic shape** and left merged shapes uncapped. Merging two basic towers frees their build slots, so even a player with enough Edges to keep building has a reason to plan pairs and decide which towers are worth upgrading. [Economy rules](https://github.com/minabeikzadeh/GeometryRot/blob/b16b551/scripts/systems/economy_manager.gd#L4-L67) · [Build-limit check](https://github.com/minabeikzadeh/GeometryRot/blob/b16b551/scripts/core/game_manager.gd#L55-L71)
  - **I revised the cap after testing a case it made worse.** I found that if all four towers of a shape were placed apart, I could have enough Edges for another tower and still be unable to place one or free a slot through a merge. In a local follow-up, I added a Sell option that frees the cell and returns **half the tower’s purchase price**. That gives players a way to recover from a poor placement and leaves a cost to changing their plan. [PR #9 balance changes](https://github.com/minabeikzadeh/GeometryRot/pull/9)
- **How it supports the level** — I traced the dominant Triangle strategy to several rules working together: range made many positions interchangeable, damage towers could do the defensive job, and late income made it easy to repeat the same build. I tested range changes against actual spots on the track and adjusted the cap when it blocked the merging decisions I wanted to encourage. The design I was aiming for asks players to find a strong position, decide what should hold the front line, and spend their space and Edges on towers that work together. Additionally, my team enjoyed the balance changes, with some of them learning new mechanics/strategies in order to beat the game.

#### Claim 4 — Engine Usage (Developed)

- **Problem** — The grid showed the selected tower’s range before placement. Once a tower was built, the player could no longer inspect its attack range by hovering over it, making it hard for them gauge their tower coverage later in the game.
- **My contribution and decisions** — I extended `GridManager._draw()` to distinguish a buildable cell, a blocked cell, and a cell with a tower. On a buildable cell, the circle previews the selected shape’s range. On an occupied cell, it reads the placed tower’s range from its stats. Support towers skip the attack circle because they affect adjacent cells. I used `is_instance_valid()` before reading the hovered tower, and added `queue_redraw()` to `occupy()` and `free_cell()` so the preview responds to a placement, merge, or infection even when the mouse stays still.
- **Evidence** — [Grid occupancy and redraw triggers](https://github.com/minabeikzadeh/GeometryRot/blob/b16b551/scripts/grid/grid_manager.gd#L52-L64), [hover drawing and range selection](https://github.com/minabeikzadeh/GeometryRot/blob/b16b551/scripts/grid/grid_manager.gd#L90-L107), [original balance commit](https://github.com/minabeikzadeh/GeometryRot/commit/40abed9).
- **How it supports the level** — I used Godot’s drawing and redraw APIs to update the range preview when towers change on the grid and when the player moves the mouse.

## Folder layout

| Folder | What lives there |
|---|---|
| `scripts/core` | Autoloads (GameEvents, GameData), Shape base class, GameManager |
| `scripts/towers` | Tower |
| `scripts/zombies` | Zombie, SlimePuddle |
| `scripts/grid` | GridManager |
| `scripts/systems` | MergeManager, WaveSpawner, InfectionSystem, EconomyManager |
| `scripts/ui` | HUD, main menu, tutorial, win/lose |
| `scenes` | .tscn files |
| `data` | JSON balance data: shapes, merge recipes, zombies, waves |
| `tests` and `tools` | Zombie specials tests, splash measurement tool, path generator |
| `docs` | Task list, architecture notes, style guide, playtest notes |

## Ground rules

- Balance lives in `data/*.json`. Do not hardcode stats in scripts.
- Systems talk through `GameEvents` signals, not direct references.
- One owner per script (see `docs/TASKS.md`). If you need a change in someone else's file, message them or make a small PR.
- Git: one branch per feature, small PRs, merge to main only if the project still opens and runs. Do not commit `.godot/`.
- Avoid two people editing the same `.tscn` at once; tell the group before you touch `level.tscn`.
