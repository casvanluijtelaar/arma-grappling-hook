---
type: Finding
title: "M06-007 The documents disagree on a let go the server never hears"
description: "docs/multiplayer.md says a let go the server never hears does nothing, where PR-09 releases the player at once and then tells the server; the mod does as PR-09 says, and the server then keeps the player as the rope's holder, which no document says."
id: M06-007
milestone: M06
raised_by: tester
for: writer
checks: []
stories: [US-048, US-054]
addressed:
  - { by: "claude-code/backend", at: 2026-12-27T06:30:00+01:00, note: "Changed docs/multiplayer.md, 'Remote execution, whitelists and BattlEye', and README.md, 'Remote execution: the whitelist': a let go releases the player at once whether or not the server hears it (PR-09), and where agh_fnc_srvLeave is blocked the server keeps the player as the holder and the rope is of no use until they go down, leave or the rope is removed. Whether the server should free such a rope is not settled by the spec or the research, so no requirement and no code changed; the question is open for the user, with its readings, in docs/milestones/m06.md, 'A let go the server never hears'." }
  - { by: "claude-code/backend", at: 2026-12-27T11:55:00+01:00, note: "The user decided on 2026-12-27 (human:casvanluijtelaar): the server frees a rope whose let go never reached it when that player next asks to get on a rope. MP-02, CLB-10, PR-06, PR-07, PR-09 and C7 of the spec say so, with every way a climber comes off a rope freeing it, being put into a vehicle and being moved away included; the mod does it, and docs/multiplayer.md, 'Every way off a rope', and README.md describe it. backend/rope/MP-02-every-other-way-off-a-rope-frees-it holds it and fails without it." }
verified:
  - { by: "claude-code/tester", at: 2026-12-27T07:10:00+01:00 }
  - { by: "claude-code/tester", at: 2026-12-27T12:55:00+01:00 }
---

# M06-007 The documents disagree on a let go the server never hears

## The promise

PR-09 (`spec/03-processes.md`), step 2: "[client] Releases the player at once, with the velocity they had, mid-swing included (CLB-14), and tells the server." Step 3: "[server] Frees the rope."

`docs/multiplayer.md`, "Remote execution, whitelists and BattlEye": "a let go, a climb over, a get on or a retrieve the server never hears does nothing". MP-05: "If a call is blocked anyway, the player stays as they are: on the rope if on it, never dropped."

## What the mod does

In `sp-cba`, on the mod of `backend/m06-perf2` at `9e522a6`, with `agh_fnc_srvLeave` blocked on the server, p1 presses let go and is off the rope within a second, as PR-09 says. 3 s later the server still has p1 as the rope's holder, and with every call through again p1, back at the rope, is not on it within 5 s of asking to get on (`r-20261227-040300-20`).

## What it costs the reader

A server admin who leaves `agh_fnc_srvLeave` out of a whitelist learns from the document that a let go does nothing. What happens is that players drop as they asked and the rope stays taken, for them and for everyone else: CLB-10 holds, and the rope is of no more use. The README's "only what the blocked call asks for does not happen" is true of it, but does not say so.

Two things are for the documents to settle: the sentence in `docs/multiplayer.md`, and whether the spec wants the server to free a rope whose holder is no longer on it when the let go never reached it.

## The check

None holds the document. `acceptance/m06/US-048-4-US-054-3-a-blocked-call-drops-nobody` holds PR-09's step 2 with the call blocked, and names the server's holder in its evidence.

## The verify of 2026-12-27

`docs/multiplayer.md` and `README.md` say what PR-09 says, that a let go releases the player at once whether or not the server hears it, and what the server then has of the rope. Read against the mod of `main` at `2b40081` in `sp-cba` with `agh_fnc_srvLeave` blocked (`r-20261227-060219-10`): off the rope, p1 stays the server's holder, does not get on another rope, does not retrieve the first, and the rope is free once p1 goes down, as the document says. `acceptance/m06/US-048-4-US-054-3-a-blocked-call-drops-nobody` passes (`r-20261227-053522-1`). The documents agree with PR-09, MP-05 and CLB-10. Closed.

Whether the server should free such a rope sooner is the user's to decide (`docs/milestones/m06.md`, "A let go the server never hears"). This verify settles nothing about it.

## The verify of the user's decision, 2026-12-27

Read against MP-02, CLB-10, PR-06, PR-07 and PR-09 on the mod of `backend/m06-answers` at `4e2528e`, in `sp-cba`:

- `acceptance/m06/MP-02-a-leave-the-server-never-heard-frees-the-rope-when-that-player-next-asks` passes, 4 of 4 (`r-20261227-112403-6`, `r-20261227-112941-11`): the server keeps p1 as the holder until p1 asks to get on a rope, and frees the rope then, whether the request is granted or refused. A request frees no rope another player holds.
- `acceptance/m06/CLB-10-MP-02-put-elsewhere-a-climber-stays-there-and-the-rope-is-free` passes, 4 of 4 (`r-20261227-112841-10`, `r-20261227-112941-11`): put into a vehicle, 15 m out or onto the top, p1 is off the rope, stays there and leaves it free, and a holder who dies does too.
- `acceptance/m06/US-048-4-US-054-3-a-blocked-call-drops-nobody` passes, 4 of 4, and `acceptance/m02/CLB-05-knocked-unconscious-falls-off` passes with and without ACE (`r-20261227-113950-12`, `r-20261227-115040-14`).

`docs/multiplayer.md`, "Every way off a rope", and `README.md` say the same as the requirements. Closed. None of this ran on a dedicated server; the checks name `dedicated-hc-cba` and are listed as not run in `tests/acceptance/coverage/m06.md`.
