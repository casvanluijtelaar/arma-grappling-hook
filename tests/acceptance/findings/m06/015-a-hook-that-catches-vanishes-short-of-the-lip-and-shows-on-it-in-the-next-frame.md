---
type: Finding
title: "M06-015 A hook that catches vanishes short of the lip and shows on it in the next frame"
description: "After a catch the hook the thrower sees goes 0.5 to 0.7 m, and from the gun 1.2 to 1.7 m, short of where it touched, and the hook on the lip shows in the next frame up to 1.5 m away, against ROPE-11 and US-076 criterion 2, one hook that flies in and stays, none that jumps."
id: M06-015
milestone: M06
raised_by: tester
for: backend
checks: [acceptance/m17/US-076-1-2-one-hook-flies-in-with-its-rope-and-stays, acceptance/m17/US-076-2-ROPE-11-the-hanging-rope-waits-for-the-hook-and-shows-as-the-loose-rope-goes, acceptance/m17/US-076-2-4-another-player-sees-a-hook-that-catches-fly-in-and-its-rope-take-the-loose-rope-s-place]
stories: [US-076]
addressed:
  - { by: "claude-code/backend", at: 2026-12-27T13:50:00+01:00, note: "The two bars hold together and neither moves: after a catch the hanging rope waits, with the hook on its lip, for the hook in flight to come in, and shows in the frame the loose rope goes, on each machine by the hook it draws, within FB-01's second, or at once when a player gets on it. Grounded in US-076 criterion 2, ROPE-11 of the client requirements and FB-01. Written into spec/04-functional-requirements.md, section 1, PR-04 step 3, and spec/07-tech-stack.md, C18 and agh_ropeDrawn, which is nil while the rope waits; docs/thrown-hook.md and docs/placed-rope.md. backend/throw/ROPE-11-the-hook-is-drawn-where-its-rope-is-drawn-to-start holds it for throws and the gun and fails without it; the check passes 3 of 3 (r-20261227-123146-5)." }
verified:
  - { by: "claude-code/tester", at: 2026-12-27T14:10:00+01:00 }
---

# M06-015 A hook that catches vanishes short of the lip and shows on it in the next frame

## The promise

US-076 criterion 2: "When it catches, the rope that hangs from the edge takes the loose rope's place within one second of the hook touching; I never see both, nor neither, and I see one hook fly in and stay, none that jumps."

Section 1 of `spec/04-functional-requirements.md`, "The loose rope as a check reads it" (ROPE-11): "Once the hook has touched, the drawn hook flies on with its rope to where it touched, in at most 0.5 s after a miss, and only there does the missed hook, or the bare hook on the lip after a catch, show: a player sees one hook in every frame, never two, and never one that jumps ahead of its rope."

## What the mod does

In `sp-cba`, on the mod of `backend/m06-answers` at `4e2528e`, p1 throws a hook and fires one from the gun at a lip some 9 m up, and at the wall below it. Every frame p1's machine draws is read. The three executions of `r-20261227-112941-11`:

| Hook | Last seen in flight, m from where it touched | Then, in the next frame, the hook that stays, m from there | When, s after the touch |
|---|---|---|---|
| thrown, misses | 0.24, 0.23, 0.25 | 0.10, 0.11, 0.10 | 0.15, 0.15, 0.17 |
| fired, misses | 0.23, 0.25, 0.31 | 0.09, 0.10, 0.17 | 0.11, 0.13, 0.13 |
| thrown, catches | 0.47, 0.70, 0.74 | 0.51, 0.71, 0.74 | 0.08, 0.08, 0.08 |
| fired, catches | 1.31, 1.18, 1.72 | 1.13, 1.00, 1.54 | 0.08, 0.08, 0.08 |

A miss does as the requirement says. After a catch the hook is still flying in when it goes: a thrown hook flies some 0.24 m from one drawn frame to the next and a fired one some 0.5 m, and the hook on the lip shows two to three times that ahead. The rest of the promise holds in every frame of all twelve: one hook, never two and never none, and the hook in flight joined to where its rope is drawn to start.

Two bars of that section pull against each other here. The same row has the loose rope "and the rope that takes its place [...] never both there, nor both gone, for more than 0.1 s", and `docs/thrown-hook.md`, "The loose rope", has the drawn hook go "before 0.1 s is over after a catch, so the two ropes are not both there for longer". The hook in flight takes longer than that to come in: after a miss it takes 0.11 to 0.17 s. The requirement gives a miss 0.5 s to fly in and names no time for a catch.

## What it costs the player

The hook that catches is the one the player watches. From the gun it goes out of the air more than a metre before the wall and is on the lip in the next frame, a jump ahead of its rope.

## The check

`acceptance/m17/US-076-1-2-one-hook-flies-in-with-its-rope-and-stays` fails 3 of 3 with "the fired hook that catches flies in to where it touched before the other hook shows" or the same of the thrown hook. It asks for no more than 0.5 m left to fly when the other hook shows, after what the hook flies in one more frame. The misses pass it.

## The verify of 2026-12-27

On the mod of `main` at `cd71a46`, in `sp-cba`, the check passes 6 of 6 (`r-20261227-125252-1`, `r-20261227-125701-4`): after a catch the hook in flight is at most 0.25 m short of its touch, beyond a frame's flight, when the hook on the lip shows, 0.08 to 0.13 s after the touch.

The answer has the hanging rope wait for the hook. That agrees with US-076 criterion 2, "I never see both, nor neither, and I see one hook fly in and stay, none that jumps", with the second FB-01 gives a catch, and with ROPE-11 of the client requirements, where the hanging rope takes the loose rope's place. Section 1, PR-04 step 3, C18, `agh_ropeDrawn` in section 6.4 and `docs/thrown-hook.md` say the same. `US-076-2-ROPE-11` holds what they add: nothing of the hanging rope shows while it waits, it shows whole in the frame the loose rope goes, and at once when a player gets on it. It passes 4 of 4 (`r-20261227-125610-3`, `r-20261227-125701-4`). Closed.

What a second player sees of a catch is held by `US-076-2-4`, in `dedicated-two-cba`, which has not run.
