---
type: Deferred
title: What 0.1.0 was published without
description: "The gates and looks that never ran on the published build of 0.1.0 and need no second game client on the project's machine: G4, G5 and G8 on a dedicated server with one player, the acceptance suite with ACE, G7 with the server run by hand with BattlEye on, and the look at the Workshop item and the copy Steam delivers."
id: DEF-16
state: open
milestone: null
generated: { by: "claude-code/backend", at: 2026-12-28T10:03:51+01:00 }
---

# What 0.1.0 was published without

## Summary

Release 0.1.0 was published on 2026-12-28 from `28a7c76` on gates run in singleplayer (`docs/milestones/m06.md`, "The close"). This item holds the rest of M06's gates but for the setups with two players, which are DEF-07's (`plan/deferred/07-multi-player-setups-on-another-machine.md`), and the two findings the release ships with, which are DEF-17's. M06 closed with it open (`plan/milestones/m06.md`, "Close"), and no milestone has it yet. A part of it ran against 0.1.0: ten checks in `dedicated-hc-cba`, G5 among them, of which one fails and the user accepts it, and the user's word on the Workshop version, the key and BattlEye (`docs/milestones/m06-multiplayer.md`).

## Current behaviour

But for the part above, none of this has run on `28a7c76`. What is not run is not known to fail; earlier builds of M06 passed parts of it (`docs/milestones/m06.md`).

- **G4** in `dedicated-hc-cba` and `dedicated-hc-cba-ace`, and **G5** in both.
- **G8** but for the release contents: the acceptance suite in `dedicated-hc-cba` and `dedicated-hc-cba-ace`, and the checks of the performance run that name `dedicated-hc-cba` (`docs/testing.md`, "The performance run").
- **G6 in `sp-cba-ace`**: the acceptance checks that need ACE or read differently with it.
- **G7**, every look of `plan/milestones/m06.md`, "Exit criteria". By hand on a Windows dedicated server: BattlEye on with the README's exception, a mission with the README's whitelist entries, and the same mission without `agh_fnc_srvHeight`. The README's BattlEye text rests on community notes the research marks unconfirmed. The user has approved the pictures and the video.
- **The item**: Steam's public record shows the update with its description, tags, video, required item and change note. Nobody has recorded a look at the page, and the copy Steam delivers has not been held to the kept build.

Two readings of `docs/milestones/m06.md`, "Left for the machine that runs two clients", items 2 and 4, wait too: whether a grapple gun's shot still reads no speed after several throws in one session at some 150 frames a second, and what the look for a top and a climb's frame cost there.

The performance run of the next release has no test for four of its readings, whose tests are deleted by the user's decision of 2026-12-28 and are in git at `26bfd9d`: what a hook in flight and a look for a top cost among 20 ropes, what ropes and hooks at rest cost (PERF-01, PERF-02), and that each rope is one join entry (PERF-04). M14 changed what a rope and its drawing are, and read what making the falling hook, laying a rope, putting it up and drawing it cost (`docs/milestones/m14.md`). `acceptance/m06/US-065-ropes-at-rest-cost-nothing` plays ropes and hooks at rest and a climb among twenty. A hook in flight and a look for a top among 20 ropes, and the join entries, have no reading on M14's rope.

## The gap

M06 promises a release that works on a unit's own dedicated server, behind a whitelist and BattlEye. The published build has not been shown to: the first multiplayer session anyone plays on it is its first.

## Options

1. Run it all on `28a7c76` now. The mod's source on `main` is the same until the next change to `addons/`, so the runs hold for the published build.
2. Run it on the release commit of the next update, whose gates ask for the same.
3. Leave it to players' reports.

## Recommendation

The two steps on the item now, since they cost minutes and need no gate. For the rest option 2, as the next update changes the mod and its own gates have to run anyway; option 1 if a player reports a fault on a server before then.

## Acceptance criteria

On `28a7c76`, or on the release commit of a later release:

- `python tools/release/gated.py compare <the mod's folder as Steam installed it>` says the files are the same as the kept build's, and the user has looked at the item's page: title, description, pictures, video, tags, required item and change note.
- Every backend check that names `dedicated-hc-cba` or `dedicated-hc-cba-ace` passes there (G4), and G5 passes in both.
- The acceptance suite passes in `sp-cba-ace`, `dedicated-hc-cba` and `dedicated-hc-cba-ace`, and the performance run's checks for those setups pass (G6, G8).
- By hand on a Windows dedicated server with BattlEye on and the documented exception, the user and a second player do the round of G7 and nobody is kicked; every action works in a mission with the README's whitelist entries; and with `agh_fnc_srvHeight` left out no climber is dropped. A climber lets go into a doorway there and the second player sees it (M02's look, DEF-07).
- The test developer has recorded US-054, US-063, US-065, US-081 and US-082 as run whole and passed, the video looked at and the release contents and the dry run read among it (`tests/acceptance/coverage/m06.md`).
- The user has done G7's singleplayer looks, `backend/g7/ROPE-01-a-held-rope-among-others` and `backend/g7/US-069-ropes-over-a-street`, the hooks thrown and fired with their loose rope among them.
- At some 150 frames a second in `sp-cba`, the runs of items 2 and 4 above pass.
- The results are in `docs/milestones/m06.md` or the later release's report, and a failure is a finding or a fix.
