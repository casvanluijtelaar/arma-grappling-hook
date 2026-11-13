---
type: Documentation
title: The M00 checks on Shakedown
description: "How the M00 acceptance checks run as Shakedown checks: the project file and its three setups, one SQF file per check, the rope kit each rope check repeats, how each old check was rewritten, how to run them, and what the port left out."
---

# The M00 checks on Shakedown

The M00 checks of `acceptance/README.md` also run as Shakedown checks, in `acceptance/shakedown/`. Shakedown starts the game, generates its own mission, resets the session in place between checks and writes one result file per run, so no mission folder, no `harness/run.ps1` and no RPT scan is needed. The checks hold the mod to the same contract as the PowerShell suite: `spec/07-tech-stack.md`, section 6, `docs/` and the stories. Shakedown's own documentation is in its repository, `docs/` (start at `docs/porting-a-suite.md`); its contract is `spec/contract/`.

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
| `dedicated-cba` | dedicated server, clients `p1` and `p2` | CBA, the mod | `US-009-1-freed`, `MP-01-drawn` |

The setups follow the rule of `acceptance/README.md`, "Which setup each check needs". `shakedown.toml` gives the mod's path as an absolute path to the checkout's `.hemttout\build`, because the game refuses a `-mod` path that holds `..`; change it to the checkout you build in. Each setup starts the players at `[1260, 480]` on VR, 40 m west of the castle tower the rope checks build at `[1300, 500]`.

## The checks

One file per old check, under `checks/`, named as the old check, so the check id is the old name: `checks/US-009-1.sqf` is `US-009-1`. Each header's `@check` names the story or requirement it holds, and `@tags` the old check's name, the story and `m00`. Each check passes or fails on what the old check judged, with the same tolerances; `acceptance/README.md`, "Checks", says what each holds, and `acceptance/coverage/m00.md`, "Decisions of the test developer", how each promise is read.

| Check | What changed from the mission |
|---|---|
| `CTL-01-keys`, `CTL-01-defaults` | Nothing but the frame: the keybinds are read on `p1` and asserted with `skd_fnc_expect`. |
| `CTL-01-hold` | On the rope, climb down, climb up and let go are pressed with `skd_fnc_pressKey`, which calls the keybind's own code with its first bound key; off the rope, each key's down handler is called as CBA calls it, because `skd_fnc_pressKey` does not return the handler's result and "passes through" is that result being `false`. That a key returns `true` on the rope is not read. |
| `US-009-1` | Every let go of the three missions in one check: the key while holding 14 m up, `agh_fnc_letGo` at the top, while climbing down and up 12 m up, and while holding 2, 3, 5, 8, 10 and 15 m up. Every case is tried and kept as evidence; the check fails at its end naming each case that did not hold. |
| `US-009-1-freed` | The let gos at the top, while climbing down and while climbing up, the cases the dedicated run of the old suite ran; after each, `skd_fnc_expectEach` over the game clients. |
| `US-009-2`, `US-064-1` | Each its own let gos, 2 (for `US-009-2`), 3, 5, 8 and 10 m up, each against the game's own fall from the same point. |
| `US-064-2` | The 15 m let go against the game's own fall. |
| `CLB-02-velocity` | The let gos while climbing down and up. |
| `MP-01-drawn` | The same nine samples: free, held at the top and freed, held 12 m up, moving down and freed, held 12 m up, moving up and freed; each still sample is `skd_fnc_expectEach` over the clients with a 3 s ceiling, each moving one is read once with `skd_fnc_onEach`. |

What the port changes in how the checks measure:

- **Every fall lands as the player.** The old `m00-falls` handed a fall that might kill to the AI, because `-autotest` ended the mission when the player died, and so compared some falls as AI (finding M00-004). A Shakedown session hands a player who dies a new unit at once and goes on, so every let go and every game's fall lands as the player, with ACE too. When the let go killed the unit, the game's fall is that new unit's, 3 m along the face in `US-064-2` so it does not land on the body.
- **The climb speeds are at their highest, 2 m/s, in every rope check but `CTL-01-hold`**, set with `CBA_settings_fnc_set` as a forced server setting and put back by a cleanup. In the old suite only `m00-let-go` did this. A let go while holding starts from a still hold (`HOLDING`, slower than 0.05 m/s) whatever speed reached it, so the speed changes only the time the climbs take; `CTL-01-hold` keeps the defaults, as `m00-keys` did, since it measures what the keys do.
- **Every rope check builds its own rope**: the tower, the lip found by rays from the middle of the top, the placed hook, as `acc_rope.inc.sqf` did. The reset in place before each check deletes the tower and the anchor.
- **Waits are Shakedown's** where the body waits on a machine (`skd_fnc_waitUntil`, `skd_fnc_expectOn`, `skd_fnc_expectEach`); the measuring loops that run on `p1`, such as the frame sampler of a let go and the 15 frames at rest of a landing, poll with a ceiling inside the code sent there, as the missions did.
- **Standing on the top** uses `skd_fnc_place`, which returns once the server sees the unit there, in place of the mission's own question to the server.

## The rope kit

A Shakedown check takes no `#include`, so the helpers the missions shared in `missions/common/` are one block, "the rope kit", at the top of every rope check, the same text in each. Edit it in one check and copy it to the others. It holds:

| Part | Runs on | Does |
|---|---|---|
| `_kit` | sent to `p1` | Defines the `acc_fnc_` helpers there: the poll, the height above the surface below, ACE's full heal, coming to rest, the damage, get on from the top, climb down to a height, and the let go with its frame sampler. It installs one `agh_holderChanged` and one `agh_refused` handler per mission and empties their lists. |
| `_rope` | the body | Creates the tower, has `p1` find the lip and pack `agh_placed_long` in a carryall, stands `p1` on the top, places the hook, and returns the anchor once `p1` draws it. |
| `_standTop`, `_getOnTop`, `_descendTo` | the body | Stand at the lip, get on from the top, climb down to a height and hold; each asserts it got there. |
| `_fast` | the body | The climb speeds at 2 m/s, with the cleanup that puts them back. |

`US-009-2` and `US-064-1` also share "the fall", one let go against the game's own falls. `MP-01-drawn` installs MP-01's bar on every client.

## State a check leaves

The reset restores the players and deletes what a check created. It does not touch a client's own state, and a cleanup runs on the lead machine only: `p1` in singleplayer, the server on a dedicated session. So:

- `player allowDamage false` on `p1` is put back by a cleanup in singleplayer; in a dedicated check the body puts it back at its end, and a dedicated check that fails before its end leaves `p1` unhurtable for the next check.
- The `agh_holderChanged` and `agh_refused` handlers stay for the mission, one each; each check empties their lists.
- MP-01's bar stays defined on the clients.

## Time

Measured on the test machine on 2026-11-13, each `shakedown run --setup` with its session start and stop:

| Setup | Seconds per run | Checks run |
|---|---|---|
| `sp-cba` | 189 to 190 | 9 |
| `sp-cba-ace` | 124 to 135 | 3 |
| `dedicated-cba` | 90 to 102 | 2 |

The PowerShell suite on the same build took 122, 191 and 93 s for the same three runs (406 s in all); its `sp-cba-ace` run stalled at `US-064-2` that day and passed when run again alone.

## Left out

- **The late joiner** of `US-009-1-freed` and `MP-01-drawn`: Shakedown starts every client with the session and has no late client yet (its `MCH-01`, deferred). The PowerShell suite still runs it.
- **The headless client** of the old dedicated run, which ran nothing.
- **The cases one at a time** (`-Checks US-009-1#5`): a Shakedown check runs all its cases.
- **Case `8x10`** of finding M00-004, which the old suite ran only when named.
- **`dedicated-cba-ace` and `-Full`**: no M00 check needs ACE on a dedicated server by the setup rule.
- **The M01 checks**, which stay on the PowerShell suite.
