# Geometry Rot: Press Kit

![Geometry Rot title image](images/title.png)

**Stop the Rot. Merge to survive.**

Geometry Rot is a shape-based tower defense game. Infected shapes, the Rot, march along a winding track toward the Core. You defend it by placing shapes beside the track, merging them into stronger forms, and deciding which shapes are worth risking on the front line. Any shape the Rot reaches gets eaten and turns into a zombie itself.

## Factsheet

| | |
|---|---|
| **Developer** | Team Geometry Rot (ECS 179, UC Davis) |
| **Release date** | December 2026 |
| **Platform** | Web (itch.io), Windows/Mac/Linux from source |
| **Engine** | Godot 4 (GDScript) |
| **Genre** | Tower defense, strategy |
| **Play time** | About 15–25 minutes per run (12 waves) |
| **Price** | Free |
| **Play it** | [https://ctran99.itch.io/geometry-rot-balance](url)|
| **Trailer** | [Watch the trailer](ADD_TRAILER_LINK) |
| **Source** | [GitHub repository](https://github.com/minabeikzadeh/GeometryRot) |

## About the game

You start with a handful of Edges, the game's currency, and four basic shapes to build with. Every kill earns more Edges, and every cleared wave pays a bonus. Two matching shapes side by side can be merged into a stronger form, and merging also frees build slots, so planning pairs matters as much as spending.

The Rot fights back. Zombies that reach a shape beside the track stop and eat it, and the shape rises again as a zombie. Building close to the track gets you more shots, but you risk feeding the enemy. Survive all 12 waves with the Core still standing to win.

## Features

- **Merge to evolve.** Triangle + Triangle becomes a Diamond that pierces a whole line of zombies. Circle + Circle becomes an Oval that splashes and slows. Pentagon + Pentagon becomes a Hexagon that buffs and heals its neighbors.
- **Infection.** Zombies eat shapes beside the track and turn them into new zombies, so where you build matters.
- **Zombies with tricks.** Melting Circles leave slime that slows your towers' fire rate. Hexagon Hosts split into two Jagged Triangles when they die. Jagged Triangles ignore slows entirely.
- **Support and walls.** Squares and Rectangles hold the front line, while Pentagons and Hexagons boost the damage dealers behind them.
- **12 escalating waves** with a fast-forward button (up to 5x) for when you know your defense will hold.
- **Built-in tutorial** that walks new players through placing, merging, and infection.

## Screenshots

<table>
  <tr>
    <td align="center" width="33%">
      <img src="images/screenshot_infection.png" alt="Zombies eating a shape beside the track"><br>
      <sub><b>The Rot bites back.</b> Shapes too close to the track get eaten and rise as zombies.</sub>
    </td>
    <td align="center" width="33%">
      <img src="images/screenshot_merge.png" alt="Two shapes merging into a stronger form"><br>
      <sub><b>Merge to evolve.</b> Two matching shapes fuse into a stronger form.</sub>
    </td>
    <td align="center" width="33%">
      <img src="images/screenshot_slime.png" alt="Melting Circles leaving slime on the track"><br>
      <sub><b>Mind the slime.</b> Melting Circles leave puddles that slow your towers.</sub>
    </td>
  </tr>
</table>

## Team

| Name | Role |
|---|---|
| Mina Beikzadeh | Base game architecture, grid and placement, merging, waves, infection system, tutorial and main menu, repository setup |
| Quintin Tucker | Gameplay systems: tower specials (splash, slow, pierce, support buffs and repair), visual feedback |
| Arya Chaudhari | Game logic: zombie specials (slime trail, split on death), fast forward, tests, playtesting and balance |
| Will Tran | Gameplay design and balance: economy, build limits, merge costs, infection tuning, HUD |

## Contact

Course project for ECS 179 (Gameplay Programming), UC Davis. For questions, open an issue on the [GitHub repository](https://github.com/minabeikzadeh/GeometryRot/issues).
