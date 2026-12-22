# Rope laying prototype (SPK-11)

A hook thrown in a flat side view of walls, buildings, a tower and rocks, and its rope laid once over what is under its arc, in the browser. It shows whether the way of `research/16-laying-a-rope-over-obstacles.md` gives a rope that looks right, and how many rays it takes, before any of it is written in SQF. It is no part of the mod: nothing in `addons/` uses it and no gate runs it.

## Start it

In this folder, with Node 22.12 or newer: `npm start`. It opens http://127.0.0.1:5200, which only this machine can reach. Ctrl+C stops it. `npm test` runs the trace's tests without a browser.

## Use it

- Drag from any open spot: the drag is the throw, its length the speed. Space throws the same again, Esc cancels a drag.
- Scroll zooms, a right-drag moves the view, and the buttons go to each part of the scene.
- Red rays go down from the arc, blue ones from hit to hit, purple ones pin down edges, and green ones look for a lip above a wall the hook hit. "Slow rays" plays them back one by one.
- The rope is yellow, and green where it is climbed. A red dot is where it runs through something, which the trace missed.
- Every setting lays the last throw's rope again at once. "Compare 300 throws" runs the same 300 random throws through five ways of tracing.
- The throw is in the page's address, so a reload or a copied link shows it again.

## How it works

`src/trace/` is plain numbers, arrays and loops for SQF to take over; `src/app/` draws and stays here.

| File | What it does | In the mod |
|---|---|---|
| `trace.js`, `layRope` | Sample, link, refine, simplify, pull taut, lay to length | The server's trace, a fixed number of rays a frame |
| `trace.js`, `findClips` | Finds where the rope runs through something | A check's measure, not in the mod |
| `flight.js` | Flies the hook until it lies still | The game's engine |
| `world.js` | A ray against polygons | `lineIntersectsSurfaces` |
| `scene.js`, `bench.js` | The scene, and the 300 throws | Not in the mod |

A hook catches on an edge near where it first touches down, with ROPE-03's values: a lip up to 1 m above a face it hits, or up to 3 m back across a top it lands on, twice that behind a railing, with 1.5 m of drop below. Where there is none it falls or slides until it lies still, and hooks there if an edge is that near. The rope is laid either way. The edge behind a landing comes out of the rays the rope needs anyway; only a hit face takes up to 9 of its own.

A rope of 30 m reaches at most 30 m back from its hook, so nothing further back is traced. A rope that runs out on its way up something falls back to the foot of it.

## What the numbers mean

The rays are counted. The time in Arma is that count times a guess, 0.04 ms a ray, which no test has measured (`research/16-laying-a-rope-over-obstacles.md`). The time in the browser says nothing about SQF.

## What it leaves out

- The third dimension: a throw at an angle to a wall, and a rope that slides off the side of a balcony.
- Climbing, and which way a climber faces.
- A hook that bounces back over its own path: the rope follows the first pass, and can run through what the hook went round.
- A thin thing overhead between two rays down.
- Collision shapes that differ from what is drawn, which only the game can show.
