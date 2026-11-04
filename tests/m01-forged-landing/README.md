# M01 forged landing

A backend test of M01 for US-061 and AUTH-03: a landing report counts only for a throw the server saw, so a forged or repeated report leaves neither a rope nor a missed hook, and a forged report for a real throw answers that throw once and is checked as any report is. The malicious client is the thrower's own machine, which sends the reports with `remoteExecCall` to `agh_fnc_srvLanding` as a modified client would. `docs/thrown-hook.md` says how a report is tied to its throw.

## What the mission does

The server stacks two containers `Land_Cargo20_military_green_F` 40 m north of the player, whose top is an edge a hook catches on. The player `p1` stands 10 m south of them. Each step runs on the player's machine; the server then waits 4 s, past the 2 s a report may wait for its throw, and counts the new `agh_decided` events, `agh_hook_holder`s and anchors (`US-061-4-<case>`).

1. `no-throw-miss`, `no-throw-catch`: reports with no throw, one on open ground and one on the stack's top 1 m behind the lip: no decision, no missed hook, no rope.
2. `real-throw`: a hook thrown with the game's throw onto open ground: one miss, one missed hook with the short hook. Its own report, as the mod sent it, is kept (`report-captured`).
3. `repeat`: that report sent again, twice: nothing.
4. `in-flight-beyond-reach` (`US-061-1-for-a-real-throw`), `in-flight-origin-6m` (`US-061-2-…`), `in-flight-no-edge` (`US-061-3-…`): a hook thrown, and while it flies a forged report for it sent with a touched point 25 m away, with the origin moved 6 m, or on the stack's face where it has no edge: one miss with `outOfReach`, `outOfReach` and `noEdge`, one missed hook, no rope; the hook's own report then counts for nothing.
5. `wrong-item`: a short hook thrown, and a forged report for a long hook sent while it flies: the long one was never thrown, so only the short hook's own report is decided, and the one missed hook holds the short hook.

On the build before reports were tied to throws (main at 807c57b, 2026-11-04), steps 1, 3, 4 and 5 failed: every forged report made a missed hook or a rope.

## How to run it

```powershell
.\harness\run.ps1 -Mission tests\m01-forged-landing -Setup sp -Mods cba
.\harness\run.ps1 -Mission tests\m01-forged-landing -Setup dedicated -Clients 2 -LateClients 1 -HeadlessClients 1 -Mods cba
```

A singleplayer run takes about a minute and a half.
