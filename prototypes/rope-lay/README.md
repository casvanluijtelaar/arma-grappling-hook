# Rope laying prototype (SPK-11)

A hook thrown in a flat side view of walls, buildings, a tower and rocks, and its rope laid once over what is under its arc, in the browser. It shows whether the way of `research/16-laying-a-rope-over-obstacles.md` gives a rope that looks right, and how many rays it takes, and a player climbs that rope part by part as CLB-13 says, before any of it is written in SQF. It is no part of the mod: nothing in `addons/` uses it and no gate runs it.

## Start it

In this folder, with Node 22.12 or newer: `npm start`. It opens http://127.0.0.1:5200, which only this machine can reach. Ctrl+C stops it. `npm test` runs the tests of the trace and the climb without a browser.

## Use it

- Drag from the player: the drag is the throw, its length the speed. A drag from any other open spot puts the player under it and throws from there. Space throws the same again, Esc cancels a drag.
- Scroll zooms, a right-drag moves the view, and the buttons go to each part of the scene.
- Red rays go down from the arc, blue ones from hit to hit, purple ones pin down edges, and green ones look for a lip above a wall the hook hit. "Slow rays" plays them back one by one.
- The rope is yellow, and green where it is climbed. A red dot is where it runs through something, which the trace missed.
- Every setting lays the last throw's rope again at once. "Compare 300 throws" runs the same 300 random throws through five ways of tracing.
- The throw is in the page's address, so a reload or a copied link shows it again.

## Climb it

What can be done is shown beside the player.

| Key | Does |
|---|---|
| A, D | Walk left, right |
| E | Get on the rope: at the foot of a green part, or at its edge from the top, to go down. At an edge on the rope, climb over it |
| W, S | Climb up, down |
| Shift+S | Slide |
| X | Let go |

- Where two parts are in reach, as on a balcony or on top of a wall, the player gets on the one they face. After a climb over that is the way on; turn round for the way back.
- Climbing up stops at every edge the rope hangs over, and climbing over it puts the player on top of it, off the rope, and gives the keys back at once, however thin the top is: a wall, a railing and a parapet alike. Where they go from there is theirs to choose. Finding the middle of a thin top is the prototype's own and not for the mod, where what happens on top is the game's (CLB-13). Without room above the edge, as on the tower, they stay on.
- Climbing down or sliding ends on whatever comes under the feet, the ground or a balcony, off the rope. At the end of a rope that hangs in the air they stop, and drop when they let go.
- A change to a setting of the throw or the trace lays the rope again and drops whoever is on it; the climb's own four do not.

## How it works

`src/trace/` and `src/climb/` are plain numbers, arrays and loops for SQF to take over; `src/app/` draws and stays here.

| File | What it does | In the mod |
|---|---|---|
| `trace.js`, `layRope` | Sample, link, refine, simplify, pull taut, lay to length | The server's trace, a fixed number of rays a frame |
| `trace.js`, `findClips` | Finds where the rope runs through something | A check's measure, not in the mod |
| `climb/climb.js` | The player: which part is in reach, on, up, down, over an edge and off, each step by one or two rays | The climb of `addons/climb` on the part the climber is on |
| `flight.js` | Flies the hook until it lies still | The game's engine |
| `world.js` | A ray against polygons | `lineIntersectsSurfaces` |
| `scene.js`, `bench.js` | The scene, and the 300 throws | Not in the mod |

A hook catches on an edge near where it first touches down, with ROPE-03's values: a lip up to 1 m above a face it hits, or up to 3 m back across a top it lands on, twice that behind a railing, with 1.5 m of drop below. Where there is none it falls or slides until it lies still, and hooks there if an edge is that near. The rope is laid either way. The edge behind a landing comes out of the rays the rope needs anyway; only a hit face takes up to 9 of its own.

A rope of 30 m reaches at most 30 m back from its hook, so nothing further back is traced. A rope that runs out on its way up something falls back to the foot of it.

## What the numbers mean

The rays are counted. The time in Arma is that count times a guess, 0.04 ms a ray, which no test has measured (`research/16-laying-a-rope-over-obstacles.md`). The time in the browser says nothing about SQF.

## What it leaves out

- The third dimension: a throw at an angle to a wall, and a rope that slides off the side of a balcony.
- The rest of the climb: the swing, walking the wall and pushing off (CLB-11, CLB-12, CLB-14), stepping off onto a top beside the rope (CLB-15), load, stamina and fall damage. The climber hangs still, 0.7 m off the rope. `prototypes/rope/` has the swing.
- A hook that bounces back over its own path: the rope follows the first pass, and can run through what the hook went round.
- A thin thing overhead between two rays down.
- Collision shapes that differ from what is drawn, which only the game can show.
