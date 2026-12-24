---
type: Finding
title: "M06-001 Another player sees a hook fly metres ahead of its rope"
description: "On a dedicated server, a second player's machine draws a thrown or fired hook in flight 0.6 m to 6.2 m from the end of its loose rope in every frame of the flight, against ROPE-11's bar of 0.3 m on every machine."
id: M06-001
milestone: M06
raised_by: tester
for: backend
checks: [acceptance/m17/US-076-4-another-player-sees-each-hook-fly-with-one-rope-and-lie-where-it-lies]
stories: [US-076]
addressed:
  - { by: "claude-code/backend", at: 2026-12-24T16:50:00+01:00, note: "Every machine but the maker draws the bare hook in flight at the end of its rope, the maker's agh_loose_end as the engine brings it, found by the thrower the maker marks on it (agh_loose_by), and shows it once that end is there; the 2.5 m bar to the hook itself is held on the maker's machine (spec/04-functional-requirements.md, section 1, 'The loose rope as a check reads it'; docs/thrown-hook.md, 'The loose rope'). shakedown run --tag M06-001 in dedicated-two-cba: r-20261224-164032-10, US-076-4 pass, with backend/throw/ROPE-11-another-player-draws-the-hook-at-its-rope-s-end, which failed without the change (r-20261222-233817-7, 3 frames up to 17 m)." }
verified:
  - { by: "claude-code/tester", at: 2026-12-24T18:24:00+01:00 }
---

# M06-001 Another player sees a hook fly metres ahead of its rope

## The promise

US-076 criterion 4: "Every other player sees the hook fly with a rope behind it and lie in the same place as I do, its rope tied to it". `spec/04-functional-requirements.md`, section 1, "The loose rope as a check reads it": "made once, by the machine where the thrower is local, and on every machine through the engine ... in flight its end at the hook is within 0.3 m of the bare hook the same machine draws in every frame"; "The loose rope's physics": "The bare hook is drawn at the rope's end, so the two are joined in every frame." What may differ between players is "the course of the loose rope in the air", not whether it is tied to the hook (section 6, "Free to differ").

## What the mod does

In `dedicated-two-cba`, on the mod of `main` at `5a85eff`, p1 throws the short hook at open ground and fires the gun's short hook at a face with no edge; both miss. p2, 20 m off, reads in every frame it draws the bare hook it draws (`hook_bare_fly`) and the end at the end object of the game's rope of every `agh_loose_end` it has. In every frame of the flight, the rope's end lies 0.6 m to 6.2 m from the bare hook p2 draws, the gap growing through the flight and closing a little about ten times a second:

| Run | Hook | Frames in flight on p2 | Frames beyond 0.3 m | Least, most apart |
|---|---|---|---|---|
| `r-20261222-223226-5` | thrown, short | 65 | 65 | 0.56 m, 4.96 m |
| `r-20261222-223306-6` | thrown, short | 73 | 73 | 0.79 m, 4.63 m |
| `r-20261222-223306-6` | gun, short | 19 | 19 | 1.21 m, 6.21 m |
| `r-20261222-223648-9` | thrown, short | | every frame | most 3.99 m |

Everything else of criterion 4 holds in the same runs: p2 has one rope on the hook and no copy, as long as the short rope, and once the hooks lie, the server, p1 and p2 each have each missed hook within 0.3 m of the server's place, laid, with its one game rope tied to it at its eye. p1's own machine holds the 0.3 m bar in `sp-cba` (`acceptance/m17/US-017-1-3`, `US-076-1-6`).

## What it costs the player

A player who watches a squad mate throw or fire sees the hook fly ahead of its rope with a gap of metres between them, the rope's end catching up in jerks: the hook does not look as if it pulls a rope behind it, which is what US-076 is for, on every machine but the thrower's.

## The check

`acceptance/m17/US-076-4-another-player-sees-each-hook-fly-with-one-rope-and-lie-where-it-lies` fails with "the rope's end at the thrown hook lies within 0.3 m of the bare hook p2 draws, in every frame of its flight". It holds the flights after both lies, and its evidence "p2's frames of ... in flight, read" lists every frame.
