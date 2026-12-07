# Geometry Rot

Shape-based tower defense for ECS 179. The zombies are infected shapes ("the Rot"). Place shapes beside the track, merge them into stronger forms, and stop the Rot from reaching the Core. If a zombie reaches a shape beside the track, it stops and eats it, and the shape turns into a zombie.

**Engine:** Godot 4.3+ (GDScript), GL Compatibility renderer.

## Play it

- **Web version (itch.io):** [add link]
- **Trailer:** [add link] (source video is in the course Trailers folder)
- **Press kit:** [add link]
- **Run from source:** install Godot 4.3 or newer (standard build, not .NET), click Import, select `project.godot`, and press F5. The main scene is `scenes/main_menu.tscn`.

## Game summary

You defend the Core in the middle of the screen against 12 waves of infected shapes that follow a winding track. You start with Edges (the currency), earn more for each kill and a bonus for each cleared wave, and spend them on four base shapes. Two matching shapes placed side by side can be merged into a stronger shape. Zombies that reach a shape beside the track stop and eat it, so where you build matters. Survive all 12 waves with the Core still standing to win.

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

| Member | GitHub | Main work (confirm and edit) |
|---|---|---|
| Mina Beikzadeh | minabeikzadeh | Base game architecture, grid and placement, merge flow, wave flow, infection system, tutorial and main menu, repo setup (PR template, style guide, branch rules, task docs) |
| [name] | qttucker | Tower specials: splash, pierce, Oval slow, merge tower behavior |
| [name] | aryac2004 | Zombie specials (slime trail, split on death), tests, PR reviews, Circle splash balance |
| [name] | willTran64 | Balance: economy, build caps, merge fees, infection tuning, HUD updates |

For each member's source files, commits, and PRs, see the claim sections below and the pull request list at https://github.com/minabeikzadeh/GeometryRot/pulls.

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
### [Teammate name] (qttucker)

[Add your competency claims here: for each, the competency and level, the problem and your contribution, direct links to your files, commits and PRs, and how the evidence supports the level.]

### [Teammate name] (aryac2004)

[Add your competency claims here.]

### [Teammate name] (willTran64)

[Add your competency claims here.]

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
