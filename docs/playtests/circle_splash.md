# Playtest note: Circle splash almost never hits more than one zombie

**Date:** 2026-12-06
**Tester:** Arya
**Owner sign-off:** Quintin (tower specials) approved raising Circle's splash_radius to 120.

## What I observed
While playing waves 1 to 5, Circle towers almost never hit more than one zombie per
shot. The only exception was Hexagon Host splits: the two Jagged Triangles spawn close
together, so splash caught both. Otherwise Circle behaved like a single-target tower,
a weaker and more expensive Triangle.

## Why it happens
Splash damages every zombie within `splash_radius` of the target. Circle's was 60 px
(`data/shapes.json`), but waves spawn zombies about 84 to 116 px apart
(`data/waves.json`), so a second zombie is rarely in range:

| Wave group | Speed (px/s) | Interval (s) | Spacing (px) |
|---|---|---|---|
| Cracked Square (wave 1) | 70 | 1.6 | 112 |
| Cracked Square (wave 5) | 70 | 1.2 | 84 |
| Melting Circle (wave 3) | 115 | 1.0 | 115 |
| Melting Circle (wave 5) | 115 | 0.8 | 92 |
| Jagged Triangle (wave 4) | 165 | 0.7 | 116 |
| Hexagon Host children | n/a | n/a | 18 |

## Problem
Players can't see any difference between Circle and the other towers, so choosing
Circle (or merging into Oval) loses its meaning.

## Change
Raised Circle's `splash_radius` from 60 to 120 px in `data/shapes.json`, so splash
reaches the next zombie in line.

## Result
**Measured** with `tools/measure_splash.tscn` (8 Circles, waves 1 to 5, only the radius
changed between runs):

| splash_radius | Shots hitting 2+ zombies | Avg. zombies hit per shot | Shots counted |
|---|---|---|---|
| 60 px (before) | 11% | 1.14 | 552 |
| 120 px (after) | 59% | 1.96 | 392 |

**In play:**
- **Before (60 px):** splash only mattered on Hexagon splits.
- **After (120 px):** splash hit multiple zombies on almost every shot, and the larger
  splash ring made the area of effect easy to see. Circle now plays like a splash tower.

## Follow-up
Zombies have no health bar or hit flash, so players can't easily see splash damage land.
Suggested to the zombie visuals owner.
