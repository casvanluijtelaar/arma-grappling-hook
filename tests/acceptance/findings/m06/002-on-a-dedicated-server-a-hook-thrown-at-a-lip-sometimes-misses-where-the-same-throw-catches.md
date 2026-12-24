---
type: Finding
title: "M06-002 On a dedicated server a hook thrown at a lip sometimes misses where the same throw catches"
description: "With two players on a dedicated server, a hook that touches a flat top 0.2 m behind its lip, or a container's face at its lip, is decided a miss, noEdge, in some throws, while throws that touch within 0.02 m of the same point catch."
id: M06-002
milestone: M06
raised_by: tester
for: backend
checks: [acceptance/m01/ROPE-01-shorter-than-the-drop-hangs-its-length, acceptance/m01/US-001-2-rope-toward-the-thrower-alike-for-all]
stories: [US-001]
addressed:
  - { by: "claude-code/backend", at: 2026-12-24T16:50:00+01:00, note: "A dedicated server has each loose rope as every machine does, and its edge rays met the rope's segments lying by the touched point and over the lip; the edge finder's rays look past the game's rope on every machine now (docs/thrown-hook.md, 'The edge finder'). backend/rope/ROPE-03-a-dedicated-server-s-edge-rays-look-past-a-loose-rope failed without the change (r-20261222-233255-1, 14 of 20 rays met a segment) and passes (r-20261224-161853-6). shakedown run --tag M06-002 --repeat 3 in dedicated-two-cba: r-20261222-234130-11 and, after the rebase on ed4f2f2, r-20261224-164138-11, each 6 of 6 pass." }
verified:
  - { by: "claude-code/tester", at: 2026-12-24T18:24:00+01:00 }
---

# M06-002 On a dedicated server a hook thrown at a lip sometimes misses where the same throw catches

## The promise

ROPE-03, part 1, "Top": "A surface that faces up, at least as level as the top-normal setting, and at least the top-depth setting deep back from the lip". A touched point has an edge "when, pulled toward where it came from, it is dragged to a lip: back across a top it touched, up to the catch depth ... or, from a face it touched, over the face's end up to the catch height above". "The edge check is core to the mod and is held to a bar ... in singleplayer and on a dedicated server ... of each kind's landings at least 95% are decided right" (`spec/04-functional-requirements.md`, section 4; the catch depth, 3.0 m, and the catch height, 1.0 m, in section 1). US-001: a hook thrown onto a roof's edge catches.

## What the mod does

On the mod of `main` at `5a85eff`, two checks throw the short hook the same way each time; the server decides throws that touch the same point differently.

`acceptance/m01/ROPE-01` stacks two VR blocks into a face 18 m high, lip at y 124.75, z 23, and p1 throws onto its flat top. The hook touches the top (normal [0, 0, 1]) at x 130.005:

| Run | Setup | Touched at y | Decision |
|---|---|---|---|
| `r-20261222-224225-13` | `dedicated-two-cba` | 124.936 | miss, `noEdge` |
| `r-20261222-225125-14`, repeat 1 | `dedicated-two-cba` | 124.950 | miss, `noEdge` |
| `r-20261222-225125-14`, repeats 2 and 3 | `dedicated-two-cba` | 124.947, 124.932 | catch |
| `r-20261222-225617-17` and the three repeats of `r-20261222-230517-18` | `dedicated-two-cba-ace` | 124.947 ... | catch |

`acceptance/m01/US-001-2` throws at a `Land_Cargo20_military_green_F` whose lip is at [130, 128.76, 7.635]. The hook touches its south face (normal [0, -1, 0]) at its top:

| Run | Setup | Touched at | Decision |
|---|---|---|---|
| `r-20261222-224225-13` | `dedicated-two-cba` | [130.013, 128.783, 7.6302] | catch |
| `r-20261222-225617-17` | `dedicated-two-cba-ace` | [130.013, 128.783, 7.6352] | miss, `noEdge` |
| `r-20261222-230517-18`, repeats 1 to 3 | `dedicated-two-cba-ace` | | catch |

The misses arrive as the catches do (ROPE-01's at about [-0.64, 13.94, -4.5] m/s, US-001-2's at about [-0.63, 13.88, -1.6] m/s). Both checks passed in `sp-cba` in the full runs of 2026-12-18 (`r-20261218-091350-3`, `r-20261218-122652-3`, `tests/acceptance/coverage/m01.md`). Over these runs ROPE-01 missed 2 of 8 throws and US-001-2 1 of 5.

## What it costs the player

On a server with players, a hook thrown cleanly onto a roof just behind its edge, or onto a container's edge, now and then misses: the player picks the hook up and throws again, and the throws the mod is surest of are not sure.

## The checks

- `acceptance/m01/ROPE-01-shorter-than-the-drop-hangs-its-length` fails with "the hook catches on the lip 18 m up"; `shakedown run --repeat 3` showed it `flaky` in `dedicated-two-cba`, 2 pass, 1 fail.
- `acceptance/m01/US-001-2-rope-toward-the-thrower-alike-for-all` fails with "the hook catches on the container's lip".

Each keeps the touch and the decision of its throw in its evidence.
