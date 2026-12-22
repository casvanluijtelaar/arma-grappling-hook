---
type: Research
title: Laying a rope over obstacles
description: "Which known techniques lay a rope over a roof, a balcony or a wall from rays cast once per throw, find thin walls and exact edges, and bend a rope round a corner while a player swings, what they cost, and how they apply to Arma 3, whose parallel raycasts were removed in 2.22."
status: draft
generated: { by: "claude-code/research", at: 2026-12-22T17:00:00+01:00 }
sources:
  - { id: user, resource: "human:casvanluijtelaar, the discussion of the rope's shape and their drawings", read: 2026-12-22 }
  - { id: fov, resource: "https://github.com/SebLague/Field-of-View/blob/master/Episode%2003/FieldOfView.cs", read: 2026-12-22 }
  - { id: rdp, resource: "https://en.wikipedia.org/wiki/Ramer%E2%80%93Douglas%E2%80%93Peucker_algorithm", read: 2026-12-22 }
  - { id: chain, resource: "https://en.wikibooks.org/wiki/Algorithm_Implementation/Geometry/Convex_hull/Monotone_chain", read: 2026-12-22 }
  - { id: wrap, resource: "https://www.kodeco.com/348-make-a-2d-grappling-hook-game-in-unity-part-1?page=2", read: 2026-12-22 }
  - { id: unwrap, resource: "https://www.kodeco.com/312-make-a-2d-grappling-hook-game-in-unity-part-2/page/2", read: 2026-12-22 }
  - { id: taut, resource: "https://arxiv.org/html/2407.01575v1", read: 2026-12-22 }
  - { id: nd, resource: "https://gdcvault.com/play/1027351/Rope-Simulation-in-Uncharted-4", read: 2026-12-22 }
  - { id: s118, resource: "https://dev.arma3.com/post/spotrep-00118", read: 2026-12-22 }
  - { id: s120, resource: "https://dev.arma3.com/post/spotrep-00120", read: 2026-12-22 }
  - { id: pr-static, resource: "https://forum.realitymod.org/viewtopic.php?t=69482", read: 2026-12-22 }
  - { id: pr-wall, resource: "https://forum.realitymod.org/viewtopic.php?t=19758", read: 2026-12-22 }
  - { id: pr-lag, resource: "https://forum.realitymod.org/viewtopic.php?p=1485571", read: 2026-12-22 }
  - { id: m17, resource: "docs/milestones/m17.md", read: 2026-12-22 }
  - { id: m01, resource: "docs/milestones/m01.md", read: 2026-12-22 }
---

# Laying a rope over obstacles

The user wants a rope that follows the solid things under the hook's arc: down from a roof, across a balcony and down again, or over a wall and down both sides, climbed on its vertical parts only[^user]. The rope's shape is worked out once, when the hook comes to rest. This file is which known techniques do that and what Arma 3 allows.

No source read solves the whole problem. Each step of it is a known problem with a known answer.

## The steps and their techniques

```
 1 sample            2 link              3 refine            4 simplify
 .  .  .  .          .  .  .  .          .  . || .           C══D
 |  |  |  |          |  |  |  |          |  | || |           ║  ║
 |  |  |  |          |  | ┌┐  |          |  | ┌┐ |           ║  ║
 x  x  x  x          x──x─┤│  x          x  x─┘└─x        A══B  E══F
 rays down           rays between        halve the gap       keep the
 from the arc        hits: a wall        until the edge      corners
                     blocks one          is exact
```

1. **Sample.** Rays down from points along the arc give a list of heights. A wall narrower than the spacing falls between two rays.
2. **Link.** A ray from each hit to the next, just above the surface, is blocked by any solid wall that stands between them, however thin `(inference)`. SPK-10, which had no such ray, missed walls thinner than its 0.1 m column[^m17].
3. **Refine.** Where two neighbours differ in height by more than a threshold, cast a ray halfway between them and keep the half that holds the jump, a fixed number of times. This is how a well-known field of view script finds the corners of walls: it casts coarse rays and bisects only between two that disagree[^fov]. Five halvings take 0.25 m to 0.8 cm.
4. **Simplify.** Ramer-Douglas-Peucker keeps the point furthest from the line between two ends when it is further than a tolerance, and repeats on both halves[^rdp]. Its worst case is O(n²)[^rdp], which for the few hundred points of one throw is small beside the rays `(inference)`.
5. **Pull taut over small bumps.** Within one climb, the upper hull of the points lays the rope over a sill too shallow to stand on. The monotone chain builds a hull in O(n) once the points are sorted[^chain], and points along an arc already are `(inference)`. It is not run over the whole path: that would pull the rope straight from the roof to the ground, past the balcony.

## A rope that bends while a player swings

A different problem: the player moves, and the rope above them meets a building's corner.

- **Wrap.** Each frame, cast one ray from the player to the last bend. If it is blocked, add a bend at the corner[^wrap].
- **Unwrap.** Remember on which side of the last bend the player was when it was added, and remove the bend once they are back on the other side[^unwrap]. The tutorial compares angles measured from the world's origin; the sign of a cross product at the bend is the sound form of the same test `(inference)`.
- A paper on taut ropes in 2D does the same with one test per obstacle and step, and is unclear where obstacles lie in one line[^taut].

It costs about one ray a frame `(inference)`. It works in a plane, so a swing in 3D needs it proven first.

**What a large studio did.** Naughty Dog's talk on the ropes of Uncharted 4 says the grapple rope and the jeep's winch had to "bend and wrap around collision", and that it covers a technique for a taut rope apart from its soft body simulation[^nd]. Only the abstract is public; the technique was not read.

## What Arma 3 allows

- **No parallel rays.** Game 2.20 added a syntax of `lineIntersects` that ran many lines at once on several threads[^s118]. Game 2.22, the version the mod requires, removed the multithreading of `lineIntersects` and `lineIntersectsSurfaces` for "unresolved crashes, though the script syntax is still present"[^s120]. The release notes up to 30 September 2026 do not bring it back. Rays are costed as one after another.
- **The rays are the cost, with the script around them.** M01 found that calling a function costs about what a ray does, and wrote its edge finder's rays out in place for that reason[^m01]. The trace does the same.
- **The work is spread over frames.** A queue on the server casts a fixed number of rays a frame, so several throws at once make ropes settle later and do not slow a frame.
- **The result is a few points.** The server sends the corners as part of the rope's state and every machine draws the same rope, a late joiner included, with no ray of its own.

### What a 30 m throw costs

At 0.04 ms a ray, a figure from a player's report seen only in a search result `(unconfirmed)`:

| Way | Rays | Cost, once | Misses |
|---|---|---|---|
| 0.5 m, down only | 60 | 2.4 ms | Walls under 0.5 m, edges off by up to 0.5 m |
| 0.25 m, with links and refining | about 300 | about 12 ms | Overhead things under 0.25 m, such as pipes |
| 0.1 m, with links | about 600 | about 24 ms | Overhead things under 0.1 m; edges off by up to 0.1 m |

Spread over 20 frames, the second is about 0.6 ms a frame. SPK-10's simulated rope cost 4.4 ms or more in every frame it was held[^m17].

## Project Reality

Posts by its players and one of its developers, from 2007 to 2010:

- The hook works only "when it hits a static"[^pr-static], and a player says it needs a level top at a right angle and not a slope[^pr-static]. So its hook can fail.
- Left click throws it over a wall and right click drops it down one[^pr-wall].
- Many ropes caused lag, by players' accounts, and a cap and a time limit were suggested[^pr-lag].

None of the posts says how the rope is shaped, or whether it can be climbed on both sides of a wall.

## What this means for the spec

- **ROPE-10**: a rope can lie over what is under its arc by a traced path, with no simulation. Recommended: 0.25 m spacing, links, refining, then simplifying.
- **MP-01**: holds by sharing the corners, not by every machine computing alike.
- **PERF-02, PERF-06**: the trace is a cost once per rope, spread over frames, apart from the 1 ms of a landing decision.
- **CLB-13**: each vertical part is a straight rope of its own, so today's climb serves it `(inference)`.
- **CLB-14**: wrap and unwrap is an optional addition for a swing round a corner.

## Open questions

- What a ray costs on the dedicated server, near buildings and in the open, and whether the many-lines syntax saves anything without its threads.
- Which fences, railings, pipes and window openings the rays hit, since they meet a model's collision shape and not what is drawn.
- How closely an arc rebuilt from the throw's origin, the landing point and the velocity there follows the real flight.
- Whether refining finds both edges where two lie between one pair of rays.

[^user]: The user's description and drawings, 2026-12-22.
[^fov]: `DrawFieldOfView` and `FindEdge`, with `edgeResolveIterations` and `edgeDstThreshold`.
[^rdp]: "If the point farthest from the line segment is greater than ε from the approximation then that point must be kept."
[^chain]: "then constructing upper and lower hulls of the points in O(n) time."
[^wrap]: Part 1, page 2: a ray from the player to the last rope point, and a wrap point at the collider's nearest corner.
[^unwrap]: Part 2, page 2: `HandleRopeUnwrap`.
[^taut]: Dalkılıç, "A Short Note on Modeling 2D Taut Ropes with Visibility Decompositions".
[^nd]: Sinecky, GDC 2021, the abstract alone.
[^s118]: Game Update 2.20, 17 June 2025.
[^s120]: Game Update 2.22, 11 August 2026.
[^pr-static]: "You can only use the hook when it hits a static.", a developer; the level top is a player's post.
[^pr-wall]: "Right click is to drop it down a wall, Left click to throw it ove a wall."
[^pr-lag]: Thread "how long does the grappling hook stay deployed?".
[^m17]: SPK-10's result.
[^m01]: The entry on the edge finder's ray, for PERF-06.
