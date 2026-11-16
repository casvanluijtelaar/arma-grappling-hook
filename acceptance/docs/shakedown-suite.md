---
type: Documentation
title: The M00 checks on Shakedown
description: "How the M00 acceptance checks run as Shakedown checks: the project file and its three setups, one SQF file per check, the rope kit they share from the library folder, the late joiner, recorded events, how each old check was rewritten, how to run them, and what the port left out."
---

# The M00 checks on Shakedown

The M00 checks of `acceptance/README.md` also run as Shakedown checks, in `acceptance/shakedown/`. Shakedown starts the game, generates its own mission, resets the session in place between checks and writes one result file per run, so no mission folder, no `harness/run.ps1` and no RPT scan is needed. The suite is written for Shakedown 0.1.2, the first version with late clients (`skd_fnc_join`), the library folder and recorded events. The checks hold the mod to the same contract as the PowerShell suite: `spec/07-tech-stack.md`, section 6, `docs/` and the stories. Shakedown's own documentation is in its repository, `docs/` (start at `docs/porting-a-suite.md`); its contract is `spec/contract/`.

## Running it

From `acceptance/shakedown/`, with Steam running and logged in, the mod built (`hemtt build --no-bin`, `docs/building.md`) and the folder of `shakedown.exe` on `PATH`:

```
shakedown run --setup sp-cba          # every check that names sp-cba, in a session it starts and stops
shakedown run --setup sp-cba-ace
shakedown run --setup dedicated-cba
shakedown list                        # every check and its header, without the game
```

Each `run --setup` starts one session, runs every check whose `@setups` names that setup, stops the session, and leaves `.shakedown\runs\<run id>\result.json` and each machine's log lines; it prints one line per check and exits 0 when every check passed, 1 when one failed, 2 when none failed and one was `invalid` (the environment, not the mod). To work on one check, keep a session up and rerun it; the runner reads the check from disk each time:

```
shakedown session start --setup sp-cba
shakedown run US-009-1
shakedown session stop
```

| Setup | Mode | Mods | Checks |
|---|---|---|---|
| `sp-cba` | singleplayer | CBA, the mod | `CTL-01-keys`, `CTL-01-defaults`, `CTL-01-hold`, `US-009-1`, `US-009-1-freed`, `US-009-2`, `US-064-1`, `US-064-2`, `CLB-02-velocity` |
| `sp-cba-ace` | singleplayer | CBA, ACE, the mod | `US-009-2`, `US-064-1`, `US-064-2` |
| `dedicated-cba` | dedicated server, clients `p1` and `p2`, and `p3` late (`late = 1`), which a check joins | CBA, the mod | `US-009-1-freed`, `MP-01-drawn` |

The setups follow the rule of `acceptance/README.md`, "Which setup each check needs". `shakedown.toml` gives the mod's path relative to its own folder, `..\..\.hemttout\build`, the checkout's build. Each setup starts the players at `[1260, 480]` on VR, 40 m west of the castle tower the rope checks build at `[1300, 500]`.

## The checks

One file per old check, under `tests/`, named as the old check, so the check id is the old name: `tests/US-009-1.sqf` is `US-009-1`. Each header's `@check` names the story or requirement it holds, and `@tags` the old check's name, the story and `m00`. Each check passes or fails on what the old check judged, with the same tolerances; `acceptance/README.md`, "Checks", says what each holds, and `acceptance/coverage/m00.md`, "Decisions of the test developer", how each promise is read.

| Check | What changed from the mission |
|---|---|
| `CTL-01-keys`, `CTL-01-defaults` | Nothing but the frame: the keybinds are read on `p1` and asserted with `skd_fnc_expect`. |
| `CTL-01-hold` | On the rope, climb down, climb up and let go are pressed with `skd_fnc_pressKey`, which calls the keybind's own code with its first bound key; off the rope, each key's down handler is called as CBA calls it, because `skd_fnc_pressKey` does not return the handler's result and "passes through" is that result being `false`. That a key returns `true` on the rope is not read. |
| `US-009-1` | Every let go of the three missions in one check: the key while holding 14 m up, `agh_fnc_letGo` at the top, while climbing down and up 12 m up, and while holding 2, 3, 5, 8, 10 and 15 m up. Every case is tried and kept as evidence; the check fails at its end naming each case that did not hold. |
| `US-009-1-freed` | The let gos at the top, while climbing down and while climbing up, the cases the dedicated run of the old suite ran. On a dedicated session `p3` joins once the rope is up, before the first let go, as the old suite's late client did. After each let go, `skd_fnc_expectEach` reads the holder and `agh_onRope` on every game client, and each client's recorded `agh_holderChanged` events give its holds and frees, waited for with `skd_fnc_waitEvent`. The old suite counted them once, after the last let go; the port counts them after each. |
| `US-009-2`, `US-064-1` | Each its own let gos, 2 (for `US-009-2`), 3, 5, 8 and 10 m up, each against the game's own fall from the same point. |
| `US-064-2` | The 15 m let go against the game's own fall. |
| `CLB-02-velocity` | The let gos while climbing down and up. |
| `MP-01-drawn` | `p3` joins once the rope is up, then the same nine samples over `p1`, `p2` and `p3`: free after the late joiner joined, held at the top and freed, held 12 m up, moving down and freed, held 12 m up, moving up and freed; each still sample is `skd_fnc_expectEach` over the clients with a 3 s ceiling, each moving one is read once with `skd_fnc_onEach`. |

What the port changes in how the checks measure:

- **Every fall lands as the player.** The old `m00-falls` handed a fall that might kill to the AI, because `-autotest` ended the mission when the player died, and so compared some falls as AI (finding M00-004). A Shakedown session hands a player who dies a new unit at once and goes on, so every let go and every game's fall lands as the player, with ACE too. When the let go killed the unit, the game's fall is that new unit's, 3 m along the face in `US-064-2` so it does not land on the body.
- **The climb speeds are at their highest, 2 m/s, in every rope check but `CTL-01-hold`**, set with `CBA_settings_fnc_set` as a forced server setting and put back by a cleanup. In the old suite only `m00-let-go` did this. A let go while holding starts from a still hold (`HOLDING`, slower than 0.05 m/s) whatever speed reached it, so the speed changes only the time the climbs take; `CTL-01-hold` keeps the defaults, as `m00-keys` did, since it measures what the keys do.
- **Every rope check builds its own rope**: the tower, the lip found by rays from the middle of the top, the placed hook, as `acc_rope.inc.sqf` did. The reset in place before each check deletes the tower and the anchor.
- **Waits are Shakedown's** where the body waits on a machine (`skd_fnc_waitUntil`, `skd_fnc_expectOn`, `skd_fnc_expectEach`); the measuring loops that run on `p1`, such as the frame sampler of a let go and the 15 frames at rest of a landing, poll with a ceiling inside the code sent there, as the missions did.
- **Standing on the top** uses `skd_fnc_place`, which returns once the server sees the unit there, in place of the mission's own question to the server.

## The rope kit

The helpers the missions shared in `missions/common/` live once, in Shakedown's library folder `tests/_lib/`, which `list` and `run` never take as a check. Shakedown compiles each file there on every machine when the session starts, after every mission or game restart and join, and after every `shakedown reload`, as `skd_lib_<file name>`. A file that does not compile fails every check, naming the file and the line. A check takes no `#include`: it reaches the library through those names.

| File | Runs on | Does |
|---|---|---|
| `kit.sqf` (`skd_lib_kit`) | `p1`, through `["p1", { call skd_lib_kit }] call skd_fnc_on`, which `_rope` does | Defines the `acc_fnc_` helpers there: the poll, the height above the surface below, ACE's full heal, coming to rest, the damage, get on from the top, climb down to a height, and the let go with its frame sampler. It listens to no event. |
| `rope.sqf` (`skd_lib_rope`) | the body | Returns a HashMap of the body's helpers, which each rope check takes into locals of the same names, since they call one another by name and `_getOnTop` reads the check's `_topPos`: `_rope` records `agh_refused` on `p1`, creates the tower, runs `kit.sqf` on `p1`, has `p1` find the lip and pack `agh_placed_long` in a carryall, stands `p1` on the top, places the hook, and returns the anchor once `p1` draws it; `_standTop`, `_getOnTop`, `_descendTo` stand at the lip, get on from the top, climb down to a height and hold, each asserting it got there; `_fast` sets the climb speeds to 2 m/s, with the cleanup that puts them back; `_refusals` gives the reasons of the `agh_refused` events `p1` raised since a given count. |

What the mod raises is recorded, not listened to: `skd_fnc_record` at the point a check starts to care, `skd_fnc_events` or `skd_fnc_waitEvent` in the body to read it. `skd_fnc_events` can be called only from the body, so the "why" text of a get on, a climb down or a placement is put together in the body: `p1` returns what it saw, and the body adds the refusals. `US-009-1-freed` records `agh_holderChanged` on every game client; no other check reads it.

`US-009-2` and `US-064-1` also share "the fall", one let go against the game's own falls, as a block in each. `MP-01-drawn` installs MP-01's bar on every client.

## State a check leaves

The reset restores the players, brings the clients back as the session started (a late client that joined leaves again), and deletes what a check created. It does not touch a client's own state, and a cleanup runs on the lead machine only, unless it names another: `p1` in singleplayer, the server on a dedicated session. So:

- `player allowDamage false` on `p1` is put back by a cleanup in singleplayer; in a dedicated check the body puts it back at its end, and a dedicated check that fails before its end leaves `p1` unhurtable for the next check.
- The `acc_fnc_` helpers and `acc_a` stay defined on `p1`; the next rope check defines them again.
- MP-01's bar stays defined on `p1` and `p2`.
- No event handler stays: Shakedown removes every recorded event's handler on every machine at the end of the check, whatever its outcome.

## Time

Measured on the test machine on 2026-11-13, each `shakedown run --setup` with its session start and stop:

| Setup | Seconds per run | Checks run |
|---|---|---|
| `sp-cba` | 189 to 190 | 9 |
| `sp-cba-ace` | 124 to 135 | 3 |
| `dedicated-cba` | 90 to 102 | 2 |

The PowerShell suite on the same build took 122, 191 and 93 s for the same three runs (406 s in all); its `sp-cba-ace` run stalled at `US-064-2` that day and passed when run again alone.

## Left out

- **The headless client** of the old dedicated run, which ran nothing.
- **The cases one at a time** (`-Checks US-009-1#5`): a Shakedown check runs all its cases.
- **Case `8x10`** of finding M00-004, which the old suite ran only when named.
- **`dedicated-cba-ace` and `-Full`**: no M00 check needs ACE on a dedicated server by the setup rule.
- **The M01 checks**, which stay on the PowerShell suite.
