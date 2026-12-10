---
type: Documentation
title: The acceptance suite of M03
description: "How the test developer's checks of M03 share one rope between players on this machine's one client, forge requests as a modified client, read a watcher's view, a share rate and a broken rope, which setups they run in, what goes to G7 and to DEF-07, and what is still to settle in the first runs."
---

# The acceptance suite of M03

The checks in `tests/acceptance/m03/` hold M03's stories US-011, US-019, US-026, US-031, US-034, US-036, US-046, US-050, US-052, US-053 and US-057 and its requirements (`plan/milestones/m03.md`). They are written from the contract alone: `spec/07-tech-stack.md`, section 6, `docs/multiplayer.md`, `docs/placed-rope.md`, `docs/climbing.md`, `docs/milestones/m03.md`, the stories and `spec/04-functional-requirements.md` and `spec/06-non-functional-requirements.md`. The helpers are the test developer's library file `tests/_lib/acceptance_m03.sqf`, `call skd_lib_acceptance_m03`; the checks call M00's helpers (the face, putting the rope up, getting on from the top, the fall, the cleanup) and M02's (the frame log, rest, `agh_refused` listening, the push, the drawn rope against the server's) directly. The M00 to M02 suites are unchanged.

Every check is tagged `acceptance`, `acceptance-m03` and the IDs it holds the mod to, so `shakedown run --tag acceptance-m03` runs the milestone.

## Setups

- Singleplayer and the dedicated server with a headless client, `sp-*` and `dedicated-hc-*`, for every promise one player shows: the refusals, the claim, the forged and malformed requests, the actions after a mission's scripts, the keys, a broken rope. The same check with the same bars in both is GEN-01's and PLAT-01's "as in singleplayer" (US-046-1-2).
- `dedicated-hc-*` alone for what needs a network: the headless client's requests (AUTH-02), the share rate (PERF-03), a player who leaves (US-031, PLAT-09), a respawn (US-053; singleplayer has none) and a watcher's view (US-057-1-2), where the server and `hc1` watch.
- `dedicated-two-*`, waiting on DEF-07, where a second player is the promise: two players at once (US-036-2), and in US-011-1-3, US-019, US-026, US-031, PLAT-09, US-034-1-2, US-053 and US-057-1-2 `p2` takes the other's part.
- `dedicated-late-*`, waiting on DEF-07: the late joiner's actions and keys (US-046-3) and view (US-057-3).

## The other on the rope

Most stories of M03 have a second player on the rope. With one client on this machine, "the other" is a soldier made on `p1`'s machine (`other`), with its movement AI off: a unit local to `p1`'s machine, as a second player's unit is local to theirs, so its requests pass the request checks of AUTH-02 and the server treats it as any holder. Its machine gets it on and off with the client functions `agh_fnc_getOn` and `agh_fnc_letGo`, which the actions and keys call (`otherOn`, `otherOff`); the soldier hangs on the rope and the server holds it as the holder. Where `p2` is in the game, `p2` is the other.

US-036-1 sends two get-on requests from `p1`'s machine in one frame, one for `p1` and one for the soldier, in both orders: they reach the server together, which is the case AUTH-04's one unscheduled step decides. Two machines asking at once is US-036-2, on DEF-07.

## Reading what the mod does

- **Refusals.** `p1`'s machine listens to `agh_refused` as another mod may (M02's `listen`), and each refusal is held by its reason, `taken` or `outOfReach`, raised once for the unit that asked. The hint's text cannot be read from SQF (M02 suite) and is the user's in G7.
- **Never moved.** `track` logs each frame, on the machine named, the units given: position, attached to anything, `agh_onRope` set, `agh_climbState`. A refused unit is held to be attached to nothing, to have `agh_onRope` null and climb state `OFF` in every frame, and to stay within 0.3 m of where it stood, which a unit hung on a rope 0.55 m out from its hands would pass.
- **The server's state.** `state` reads the six public variables of the anchor and `agh_ropeCount`; a request that must change nothing is held to leave it equal 3 s after it was sent.
- **Every player sees what the server holds.** `seenAlike` reads each player's holder against the server's and its `agh_ropeDrawn` against the server's rope, within 1 m (MP-01, M02's `apart`).
- **A watcher's view.** `watch` logs where a machine draws `p1` (`getPosASLVisual`) each frame; `watchStop` reads, for a climb one way, the largest change of a frame's step while `p1` moved faster than 0.3 m/s, and the farthest `p1` was drawn back against the climb from the farthest it had come. The bars are those of `spec/04-functional-requirements.md`, section 1, "A smooth climb as another machine draws it".
- **The share.** `shares` notes each frame's change of `agh_rope_above` on the anchor on the server and `hc1`; `sharesStop` gives the count, the least time between two changes and the most in any second from a change on.
- **A broken rope.** `broken` breaks the rope three ways and holds US-050 and ROPE-07 the same way each time: the fall timed on `p1`'s clock from the frame its machine loses the rope (the anchor null or dead, or `agh_ropeDown` heard) to the frame it is `OFF` and 0.1 m lower, the let go's 0.5 s; the count, the event, the segments drawn near the face (`allSimpleObjects` with a rope model) and the actions gone; and the missed hook's place and item, taken with the game's Take.

## Forging requests

A modified client is `p1`'s own machine sending the server functions of section 6.5 itself, `remoteExecCall [..., 2]`, past the actions and their conditions; the headless client sends them from `hc1`. Each forged request is one the rules would grant were it not forged where that can be set up: the headless client's soldier stands in reach of a free rope and carries a hook on the top; the server's soldier stands in reach of the free rope. A malformed request is a wrong count, a wrong type, a null or a non-rope object; none may raise a script error (Shakedown fails the check on any) or an `agh_refused` (FB-03: a request the request checks drop gets no hint).

## Logs

That each dropped request is logged once on the server, `AGH|refused|<function>|<sender>`, is read after the run, as in M01: `shakedown logs --machine server --run <run> --check <check> --grep "AGH\|refused"`. The coverage records the counts against the requests each check lists in its evidence.

## What goes to G7

The hints' text, "Someone is on this rope." and "Too far from the rope." (FB-03); how a climber looks to another player, from a second client and a late joiner (G7 of `plan/milestones/m03.md`, on DEF-07's machine); a crash while holding and a crash of a placer (US-029, US-031 criterion 1, PLAT-09), DEF-05's fallback; and every action in the menu after a respawn as the user sees it.

## Not yet run

The checks and `tests/_lib/acceptance_m03.sqf` were written while another round held the machine, and none has run yet: the library has not compiled in the game, so the branch that holds them is not merged into `main` until a run has compiled it (SPD-10). What the first runs must settle:

- whether a soldier made on `p1`'s machine hangs on the rope as a holder when its machine calls `agh_fnc_getOn` for it (`other`); where it does not, US-019, US-026, US-034-1-2 and US-036-1 need another stand-in or wait on DEF-07;
- the unit of `agh_fnc_srvHeight`'s `heightOnRope`, which section 6.5 does not name, read in a kept session; PERF-03 then gains its step in which a modified client reports 50 times a second and the share stays at 10 a second or fewer;
- the action that takes a placed hook out of a missed hook (`broken` picks `TakeItem`, `TakeWeapon` or `TakeMagazine` by the cargo it is found in);
- whether the engine destroys an anchor at `setDamage 1` (ROPE-07's second round holds either outcome).
