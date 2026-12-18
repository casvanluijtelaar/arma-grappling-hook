# Rope prototype (SPK-09)

A climber of 85 kg on a rope down a wall, and a hook thrown with its rope, in the browser, to find rope physics that feel right before they are written in SQF. It is no part of the mod: nothing in `addons/` uses it and no gate runs it. What it has to show is in `plan/implementation-plan.md`, section 4, SPK-09.

## Start it

In this folder, with Node 22.12 or newer:

```
npm start
```

It installs three.js and Vite the first time and opens http://127.0.0.1:5199, which only this machine can reach. Ctrl+C stops it. `npm test` runs the physics' tests without a browser, in about 15 s.

## Keys

| Key | Does |
|---|---|
| W, S | Climb up, down |
| Shift+S | Slide |
| A, D | Walk the wall left, right; on the ground, walk |
| Shift+A, Shift+D | Run along the wall; back and forth builds up a swing |
| Space | Push off, with A or D held to that side; on the ground, jump; in the throw scenes, throw again |
| X, G | Let go; take the rope again when beside it |
| M | Change between the new physics and the mod's climber as it is now |
| F | Arrows: the rope's pull (orange) and the legs' push (blue) |
| 1, 2, 3 | Side, behind, free view; the mouse turns and zooms |
| P, `.`, T, R | Pause, one step, slow motion, reset |

The sliders on the right are every value the physics has, with where its default comes from. "Save settings" downloads them as JSON, "Load settings" reads them back; a value out of range is brought into it.

## The settings SPK-09 passed at

The defaults are the settings the user saved when they passed SPK-09 on 2026-12-18, and `rope-settings.json` in this folder is that file, for "Load settings" and for SPK-07 to start from. A test holds the defaults to it. Three of them are the user's own choice: 1.5 points a metre, 30 steps a second and a grip of the feet of 2.8; the others come from the sources the sliders name.

## How the physics works, and how it goes to SQF

`src/physics/` is plain numbers, arrays and loops, imports nothing from outside, and has no randomness. Axes are the game's: z is up, metres, kilograms, newtons. `src/app/` draws and reads keys, and stays here.

| Here | What it does | In the mod |
|---|---|---|
| `vec.js` | Vector sums, named as the SQF commands they stand for | The commands themselves |
| `rope.js`, `ropeStep` | One step of the rope: points with a length between each two. The pulls in all lengths are solved at once, one walk down the chain and one back, so a body of 85 kg on points of 37 g does not stretch it. Tight rope above the hip is one straight length | A function called from the per-frame handler at a fixed step, the time left over carried to the next frame |
| `rope.js`, `ropeFeed` | Climbing: the hip moves along the rope, and points change from below it to above it | The same; the number of points, so of drawn segments, never changes |
| `rope.js`, `ropeAtRest` | A rope nobody holds that has not moved 3 cm in 0.5 s stops being stepped | The handler is removed (ROPE-09, PERF-01) |
| `climber.js` | The legs, hands and feet as forces: legs push and never pull, feet hold by friction, hands take rope in at a person's pace | Replaces the swing step and the push off of `addons/climb` |
| `world.js` | Blocks and their lips, which the rope and body collide with; no rays in a step | The planes and lips SPK-07 finds once per rope |
| `climbscene.js`, `throwscene.js` | Build each scene and run one step of it | The hold, and the thrown hook in flight |
| `modclimb.js` | The mod's climber of now, to compare with | Already there |
| `settings.js` | Every value, its range and its source | The values of `spec/04-functional-requirements.md`, section 1, or settings |

SQF has 32-bit numbers; a test runs the physics in them and ends within 5 cm of the 64-bit run.

## What a step costs

The readout shows the measured time of a step in the browser, and a guess of what it costs in SQF: the commands of a step, counted by hand, at the 0.5 µs a command that SPK-01's chain measured in the game. The guess is good to about a factor of two and leaves out drawing. SPK-07 allows a held rope 1.30 ms a frame, the user's budget when SPK-09 passed, and the readout marks a guess over it. For a 15 m rope held half way down a 12 m wall, with two passes, at 60 frames a second:

| Points a metre | Steps a second | Climber, ms a frame | Hook in flight, ms a frame |
|---|---|---|---|
| 2 | 50 | 3.0 to 3.3 | 4.5 |
| 1.5 | 30, the defaults | 1.3 to 1.5 | 2.0 |
| 1 | 50 | 1.7 to 1.8 | 2.3 |
| 1 | 20 | 0.7 | 0.9 |
| 0.5 | 20 | 0.4 | 0.5 |

The climber's cost moves as they climb, by how much of the rope lies on the ground. At the defaults a held rope sits at the budget by this guess and a hook in flight over it; SPK-07 measures both in the game.

## What it leaves out

- The rope does not touch the body or itself.
- A rope with a climber on it bends over no lip below its first one, so ROPE-10 and CLB-13 are not shown. A loose rope does lie over a lip.
- A caught hook holds nobody, and the hook has no shape: it is a heavy point that stays where it lands on a roof.
- One machine only. Whether every machine sees the same rope is SPK-07's question.
