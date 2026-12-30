---
type: Documentation
title: Testing with Shakedown
description: "How the one Shakedown project is set up, its mods, pins, setups and reload, how a turn starts, keeps and stops a session, how the tests and the gates run, and the agent tools."
---

# Testing with Shakedown

Every check and every gate from G3 to G7 runs on Shakedown 0.2.6 (`spec/07-tech-stack.md`, sections 5 and 6.7). G1 is HEMTT's build (`docs/building.md`).

## Installing Shakedown

Install the release `v0.2.6` with its installer, in PowerShell:

```
$env:SHAKEDOWN_VERSION = '0.2.6'
irm https://github.com/casvanluijtelaar/shakedown/releases/download/v0.2.6/install.ps1 | iex
```

It installs into `%LOCALAPPDATA%\Programs\Shakedown` and adds that folder to the user's `PATH`; a terminal opened afterwards runs `shakedown version`, which prints `shakedown 0.2.6`.

The installer changes nothing while a `shakedown.exe` of that folder runs, and names each one: stop a session with `shakedown session stop`, whose runner exits within 60 s, and end the Claude Code sessions opened in this repository, since each runs `shakedown mcp` for its agent tools (`.mcp.json`).

## The project

`shakedown.toml` at the repository root is the one project of both roles. Every command finds it from the folder it runs in, or takes `--project <folder>`, which a worktree's round gives as its own worktree.

| Key | Value |
|---|---|
| `tests`, `lib` | `tests`, `tests/_lib` |
| `slow_step` | 10 |
| `mods.cba` | Workshop item 450814997: `patch = "cba_main"`, `version = "3.20.0.261124"` |
| `mods.ace` | Workshop item 463939057: `patch = "ace_main"`, `version = "3.21.4.117"` |
| `mods.agh` | `.hemttout\build`, `patch = "agh_main"`, `source = 'addons'`, `prefix = 'z\agh\addons'`, `rebuild` below |
| `setups.sp-cba`, `setups.sp-cba-ace` | singleplayer on `VR`, `p1`; mods `cba`, `agh` and `cba`, `ace`, `agh` |
| `setups.sp-altis-cba` | singleplayer on `Altis`, on the airfield of Molos, 36 km from the map's corner, `p1`; mods `cba`, `agh`. For what depends on where on a map it is |
| `setups.media` | singleplayer on `Stratis`, in Agia Marina, `p1`; mods `cba`, `agh`. For `tools/media` alone (`docs/releasing.md`); no check names it |
| `setups.dedicated-hc-cba`, `setups.dedicated-hc-cba-ace` | dedicated on `VR`, `server`, `p1`, `hc1`; the same mods |
| `setups.dedicated-two-cba`, `setups.dedicated-two-cba-ace` | dedicated on `VR`, `server`, `p1`, `p2`; the same mods |
| `setups.dedicated-late-cba`, `setups.dedicated-late-cba-ace` | dedicated on `VR`, `server`, `p1`, and `p2`, which a check joins late; the same mods |

### One machine's folders

The game and the Workshop mods lie in another Steam library on each machine, so `shakedown.toml` names none of them. Each machine names its own in `shakedown.local.toml` beside it, which git ignores:

```toml
game = 'C:\SteamLibrary\steamapps\common\Arma 3'

[mods.cba]
path = 'C:\SteamLibrary\steamapps\workshop\content\107410\450814997'

[mods.ace]
path = 'C:\SteamLibrary\steamapps\workshop\content\107410\463939057'
```

Write each folder in single quotes, which the rebuild below reads. The file also takes `base_port`, for a machine on which another program holds the server's ports, and no other key. A new worktree has no copy of it; copy the main checkout's when making one, from the main checkout:

```
cp shakedown.local.toml .worktrees/<worktree>/
```

Without the file every command that reads the project ends with exit code 3, naming `game` and the file to write it in.

### The setups

No setup runs more than three games at once, the late client counted while it is in the game: the user's decision of 2026-12-08, since four games fill the machine's memory and it pages (`spec/07-tech-stack.md`, section 6.7, "Three games at most"). Each dedicated shape shows one kind of promise: `dedicated-hc-*` the server's authority and the headless client, `dedicated-two-*` two players at once, `dedicated-late-*` a player who joins in progress.

The machine that holds the checkout runs every setup, the setups with two players, `dedicated-two-*` and `dedicated-late-*`, among them: the user's decision of 2026-12-22 (`spec/07-tech-stack.md`, section 6.7, "The setups with two players run here"; `plan/deferred/07-multi-player-setups-on-another-machine.md`, DEF-07). A gate runs a dedicated setup when the user asks for it and at a release, one `shakedown run --setup <setup>` per setup, at the commit a milestone closes on; a check `invalid` on the health watch is run again with `--repeat 3` and counts once it passes with no `fail`; the milestone's report, or for the acceptance suite its coverage file, records the run ids, the summary lines and the lowest free memory in each setup. Their first runs here are DEF-07's in M06 (`docs/milestones/m06.md`).

The pins are the `versionStr` every machine loaded in run `r-20261208-183234-2`. A Workshop update makes every start fail before any check runs, naming the version found; the pins, `include/` and `spec/07-tech-stack.md`, section 2, then move together.

The library folder `tests/_lib/` holds the helpers of both roles, `backend_<name>.sqf` and `acceptance_<name>.sqf`.

## The rebuild and the loose copy

The game loads the build `.hemttout\build` and, through file patching, reads the loose files below `z\agh\addons` in the game folder first. `tests\backend\rebuild.cmd` serves both. It takes no argument: it reads the game folder from `shakedown.local.toml` of its own checkout, and exits 2 with nothing written when the file names none or the folder holds no `arma3_x64.exe`.

- When no `arma3_x64.exe` or `arma3server_x64.exe` runs, as at a game restart, it runs `hemtt build`, which binarizes the models and animations (`docs/building.md`).
- Then it mirrors `addons\` into `<game>\z\agh\addons` with `robocopy /MIR`, which copies only the files whose size or time changed and removes what `addons\` no longer holds. It writes nothing the game holds, since a reload runs it once the game has let go of the changed files.
- It leaves the models (`*.p3d`), the animations (`*.rtm`), their `model.cfg` and the Blender sources (`source\`, `*.blend`) out of the copy, and deletes any that lies in it, so the game plays the binarized files of the build, as a release ships them, and not the unbinarized ones of `addons\`. A changed model or animation reaches the game at its next restart, when the rebuild builds it.

`shakedown reload` runs it and writes its output to `rebuild-agh.log` in the session folder. A turn runs it by hand before its first `session start`, so the loose copy is its own worktree's:

```
cmd /C tests\backend\rebuild.cmd
```

| Change | Reload level | Seen on 2026-12-08, `sp-cba` |
|---|---|---|
| A check or a library file | `none` | — |
| A changed `.sqf` of `addons\` | `mission-restart` | `rl-20261208-183847-3`, 12.6 s; `p1` ran the new function; the rebuild copied the one file |
| `config.cpp`, any `.hpp`, a string table, a new or deleted file | `game-restart` | `rl-20261208-183923-4`, 37.3 s; `p1` read the new config; HEMTT built and the rebuild copied the two changed files |

## A turn

1. `shakedown status` shows no session. A session whose id has no folder in the worktree's `.shakedown\sessions\` is another round's (CLAUDE.md, "One Shakedown session at a time").
2. Steam runs and is logged in, the drives hold 10 GB free, and the display stays awake.
3. Mirror `addons\` with the rebuild above.
4. `shakedown session start --setup sp-cba`, or the setup the work needs (SPD-02).
5. `shakedown run <id>...` or `shakedown run --tag <tag>` against it; change, `shakedown reload`, run again (SPD-01, SPD-03).
6. `shakedown session stop`, then `shakedown status` shows no session.

`shakedown list` shows the checks a selection takes without the game.

A round that runs from its own worktree gives `--project <worktree>` to every command; the agent tools find the project from the folder Claude Code started in, the main checkout, so a worktree's round drives Shakedown through the command line.

## The backend's checks

The backend's checks are written from the source, one `.sqf` file per check in a folder per area, each tagged `backend`, `backend-mNN` for its milestone and `backend-<area>` with the IDs it holds the mod to (`spec/07-tech-stack.md`, section 6.7). A check that throws or fires at an object it made first waits until the machine that throws or fires has the object where the server has it, as `stack` below does for its top container, and turns the object's simulation off only once that machine has it: at the first check of a fresh dedicated session a game client kept an object made and turned off at once for about 50 s where it was made, by the map's origin, and a hook then flew through where the object stands on the server (`docs/milestones/m05.md`). The helpers they share are seven library files:

- `tests/_lib/backend_rope.sqf`, `call skd_lib_backend_rope`, which defines `bk_rope` on the machine that calls it and returns it, a HashMap of code. On any machine: the rope's state as the machine reads it (`snap`), how far two drawn ropes lie apart (`apart`, `distLine`, `coil`), what is wrong with the rope a machine draws against the server's (`drawnProblems`), handing a unit its hooks (`give`), climbing a distance (`climb`), landing, healing, keeping a unit alive while the engine's damage is read (`keepAlive`, `stopKeepAlive`; with ACE it also sets the unit's `ace_medical_allowDamage` false, because ACE's own damage handler wounds the unit whatever a later handler returns, and a 15 m fall then at times kills it with a fatal injury no heal undoes), and whether a scroll-menu action is offered (`offered`). In a check's body only: the scene (seven containers stacked 18.5 m high at `[1000, 1040]` on VR, simulation off), the cleanup, placing a rope through the mod's own functions, retrieving it, and the assertions that every machine reads (`expectAgree`) and draws (`expectDrawn`) the rope as the server.
- `tests/_lib/backend_swing.sqf`, `call skd_lib_backend_swing`, which defines `bk_swing`, for the climber's swing, where the climber is local: getting on and waiting for the hold (`getOn`), climbing to a length of rope above the hip at a speed set for the climb and waiting until at rest (`toLen`), waiting in game time (`waitGame`); in a check's body, the cleanup that ends a hold and gives back stamina and simulation (`cleanup`).
- `tests/_lib/backend_letgo.sqf`, `call skd_lib_backend_letgo`: one let go at a height after a hold, as `backend/climb/US-009-1-let-go-falls-h2` runs it.
- `tests/_lib/backend_throw.sqf`, `call skd_lib_backend_throw`, which defines `bk_throw`. On any machine: the first surface straight down (`topAt`), and a throw with the game's own throw where the thrower is local (`throw`): `forceWeaponFire` with the hook's muzzle, up to four tries, the hook put a frame later on the arc from where it left the hand to a target at a set angle, as far along it as it has flown, since a script cannot aim and a hook put back to the hand would lie behind its loose rope's end, optionally a forged landing report sent while it flies, and the mod's own report read from the hook's first `HitPart`. In a check's body only: two stacked containers at `[1000, 1040]` (`stack`), standing `p1` still where the server has it (`stand`), a throw of `p1`'s and the server's decision of it (`decideP1`), and what the server made of a step 4 s on (`outcome`).
- `tests/_lib/backend_gun.sqf`, `call skd_lib_backend_gun`, which defines `bk_gun`. Where the unit is local: a hook loaded into the grapple gun from the inventory with the game's own load action, the one the inventory's drag runs (`load`); the gun in hand with a backpack and a hook loaded, scheduled (`arm`); a rifle's 40mm launcher in hand with the round loaded from the inventory (`armLauncher`); a round loaded and the trigger pulled in every frame from there on, so that it leaves as soon as the game allows, with the gestures played, whether the game counts it a throwable, and the way it leaves against the way the player looks (`snap`); a shot of the gun or a launcher with the engine's own fire, up to four tries, once the gun points level, the hook turned a frame later where it is onto the low arc to a target at the speed it left with, or its travel since the shot over the time where the engine reads no velocity of it, since a script cannot aim and the hook falls on its way, with what it leaves: its speed, a loose rope at it, its first `HitPart`, the rounds left (`fire`). In a check's body only: a shot and the server's decision of it (`shoot`), standing below lip A of the rope scene (`stand`), the face just below lip A (`faceTarget`), `p1` firing at that face, the catch with the rope tied to nobody (`catch`), and the cleanup: every hook and gun gone.
- `tests/_lib/backend_lay.sqf`, `call skd_lib_backend_lay`, which defines `bk_lay`, for the laid rope: the targets of ROPE-03 (`targets`) and their lips (`lips`), computed throws (`throws`, `fly`), a landing taken through the mod's own trace to its rope (`lay`) or to whether it catches (`catch`), and what a rope runs through (`through`). In a check's body only: the row of targets with the game's ambient life off (`row`), and a landing the server takes as a real one (`land`).
- `tests/_lib/backend_weapons.sqf`, `call skd_lib_backend_weapons`, which defines `bk_weapons`, for weapons on the rope: the rifle and the sidearm with a spare magazine each (`kit`), an animation state waited for (`waitAnim`), a climb held on (`climbing`), and how far the feet are off the wall (`feetOff`).

Every check that puts a rope up registers the cleanup first: on the server every rope comes down and `agh_ropeCount` is 0, and on each machine with a player the hold ends, the climb speeds are the settings' again and the damage handler goes. A check that passes has already retrieved its ropes.

A let go of `US-009-1-let-go-falls-h2` and the long frame of `PR-07-ground-in-a-long-frame` are made again, up to three tries, only when the climber's longest frame on the way, which the check measures, shows a stall of the machine carried the climber off the height the check needs; the evidence holds every try.

| Check | Setups | What it holds |
|---|---|---|
| `backend/rope/CTL-02-actions-and-keys` | singleplayer, `dedicated-hc-*` | The five actions on every player's unit, none offered off a rope with no hook or rope near, the eight keys with their defaults, a refusal's hint gone 4 s after the last one whatever hint came before it, by the mod's own time, as no script can read the screen (FB-03), let go on Ctrl+X and push off on the player's own jump key, let go and push off off a rope passing through; no player code on the headless client. |
| `backend/rope/ROPE-05-feature-capacity` | `sp-cba` | The 2,000 objects of 20 long ropes all taken as features. |
| `backend/rope/AUTH-02-headless-client` | `dedicated-hc-*` | The headless client's calls of the client functions for `p1`'s unit change nothing, and it runs no player code. |
| `backend/rope/AUTH-03-forged-requests` | `dedicated-two-*` | Forged and malformed requests from `p1` for `p2`'s unit change nothing. The server takes one hook from `p2` for each rope `p2` places, and one `p2` takes back with a full inventory is with `p2` or at its feet (AUTH-01, PLC-01, RET-01). |
| `backend/climb/PR-07-get-on-climb-let-go` | singleplayer, `dedicated-two-*` | Getting on refused out of reach, then from below; the holder and `agh_holderChanged` on every machine; on a dedicated server the climber is `p2`, and `p1` is refused `taken` and draws the rope through `p2`'s hip; climbing up and down at the set speeds while every machine draws the rope through the hip; let go 2 m up at once, unhurt; climbing down to the ground. |
| `backend/climb/US-009-1-let-go-falls-h2` | singleplayer | Five let gos 2 m up, after holds of no time, one frame, 0.1 s, 0.5 s and 2 s: off at once, 5 cm lower within 0.3 s, at rest on the ground (finding M00-002). |
| `backend/climb/PR-07-ground-in-a-long-frame` | singleplayer, `dedicated-hc-*` | One frame of 0.5 s or 1.5 s, 3 m above the ground at 5 m/s: the climber stands on the ground in the frame the hold ends, unhurt; on a dedicated server the server then frees the rope. |
| `backend/throw/ROPE-03-balcony-floor-behind-parapet` | `sp-cba`, `dedicated-hc-cba` | Landings on `Land_i_House_Big_02_V1_F`'s balcony floors 0.1 m behind the parapet, low over it straight on and 45 degrees either side, and straight on at distances behind the south parapet: each hook holds on the parapet's top; open ground in front holds none (finding M01-005). |
| `backend/throw/ROPE-03-the-front-of-a-balcony-s-floor-below-its-parapet` | `sp-cba` | The server's edge check on touches of the front of both balcony floors of `Land_i_House_Big_02_V1_F`, at every 2 mm of its height, falling, level and rising, straight on and 45° either side: each with the parapet's top up to 1.045 m above finds the lip on it, and none from 1.07 m below or lower finds an edge (ROPE-03, M06-017). |
| `backend/throw/ROPE-03-touch-reported-off-the-geometry` | `sp-cba`, `dedicated-hc-cba` | Landings at the touches the verify of finding M01-004 reported off the geometry LOD, on the fire geometry, across a seam and at a slant over a rock's lip, and hooks `p1` really throws at those lips, steered from 7 m out, straight on and 45 degrees either way: each holds on its edge, or, aimed at a top and landed on a slope steeper than one, leaves its rope from where it lies (DEF-06). The evidence holds each throw's aim, report and outcome (finding M01-004). |
| `backend/throw/ROPE-03-the-patrol-tower-s-roof-eave-and-window` | `sp-cba`, `dedicated-hc-cba` | On `Land_Cargo_Patrol_V1_F` a hook on the roof 0.36 m behind its west lip holds at the eave below it, and one thrown about level through the window the geometry LOD leaves open, 0.02 m above its sill, does not hold there (ROPE-03, M17-005). |
| `backend/throw/ROPE-03-dragged-down-a-step-to-the-lip` | `sp-cba` | A hook on the platform of `Land_Cargo_Patrol_V1_F` by its south lip, pulled at 45 degrees, where 0.4 m below the lip a top runs 1 m out, holds on an edge there, by a landing report and by hooks `p1` really throws (finding M01-007). |
| `backend/throw/AUTH-03-throw-the-server-sees-without-its-hook` | `dedicated-hc-cba` | The server's fired handler called for `p1`'s throw with no projectile, as a dedicated server's engine calls it for a hook that touches within a frame of leaving the hand, notes the throw; `p1`'s landing report on open ground is decided `rest` and leaves one rope; the same report again is dropped with no decision (finding M01-006). |
| `backend/rope/PLC-01-a-placed-hook-finds-the-lip-of-every-target` | `sp-cba`, `dedicated-hc-cba` | The placement scan at every ROPE-03 target in a row on VR, the lips found by an oracle of level rays that reads ROPE-03 parts 1 and 2 as they stand: 0.6 m in from each lip, and on the vehicles, the slope and open ground, where it must find none; at least 85% of each kind decided right, the rock cliff at its real lips, a placement within a mean of 5 ms (PERF-06), and the same scan in the parts the player's machine runs, one a frame, with the same answer at each and fewer than one part in a hundred over 1 ms (PERF-08). The landings are `SPK-07-ropes`'s. |
| `backend/throw/US-061-forged-landing-reports` | `sp-cba`, `dedicated-hc-cba` | Reports from `p1`'s machine with no throw, a real throw's report sent again, and one naming the long hook for a short throw: only a throw the server saw is decided, once. Forged flights for a real throw are `THR-03-every-hook-leaves-a-rope`'s. |
| `backend/climb/CLB-04-with-ace-fatigue-the-mod-adds-nothing` | `sp-cba-ace` | With ACE fatigue on and the game's stamina off, 5 s of climbing up leave `getStamina` and ACE's reserves where they were, and with `getStamina` 0 climbing up is not refused. |
| `backend/climb/AUTH-06-swing-beyond-the-range` | `dedicated-hc-*` | The server shares the length above the hip; a client that puts its climber 6 m beyond it is drawn through a hip within the range on the server and on its own machine. |
| `backend/rope/MP-02-every-other-way-off-a-rope-frees-it` | `sp-cba`, `sp-cba-ace` | `p1` leaves a rope and the server never hears of it: `p1` gets on it again, on the rope beside it, or is refused one out of reach, and the rope they left is free. On a rope `p1`'s machine asks for no other; a request that reaches the server before the holder's first report changes nothing, one 6 s after the grant moves `p1`. `p1` is put into a vehicle and moved 40 m away: they stay there and the rope is free. A soldier dies on it, and one's player leaves the game: free (MP-02, CLB-10, M06-007; `docs/multiplayer.md`, "Every way off a rope", names the test of each other way). |
| `backend/rope/MP-02-dead-or-gone-holder-is-free` | singleplayer | A holder written onto the anchor without the server's watch, dead or deleted: `p1` is offered get on and gets on at once. |
| `backend/rope/US-034-forged-requests-for-other-units` | `dedicated-hc-*` | `p1`'s machine forges a retrieve of the rope `p1` holds, requests for soldiers of the server and the headless client, and malformed requests: for 5 s nothing changes, every machine reads the rope as the server, no script error. |
| `backend/climb/US-057-watchers-see-a-climber-turn-on-the-wall` | `dedicated-hc-*` | `p1` turns 60° on the wall and back at rest, then climbs 1 m turned 60°, in the walk with rows: the server and the headless client never draw it more than 0.12 m back down, the dip of a put of its pose (`docs/animations.md`, "What other machines see of a put"), and each time it rests draw it within 0.1 m of where it is, a second on too. |
| `backend/climb/CLB-03-feet-on-the-wall-at-every-turn` | `sp-cba` | With the rifle, the sidearm and nothing in hand, turned to both sides until the turn gives no more: it never passes 120° and a turn back is taken whole. At rest at each turn, and climbing up and down and walking left and right at 60° and the limit on both sides: the balls of the feet are on the wall, no joint of the drawn body is in it, measured as above, the rope is drawn within 5 cm of the hip, the legs never hang, and the steps keep the pace of the climb. Pushed off and turned to 170°, `p1` is turned back to 120° without a snap and its feet go on (CLB-01, CLB-03, DEF-11). |
| `backend/climb/CLB-03-feet-on-the-wall-in-a-fast-turn` | `sp-cba` | With the MX in hand `p1` turns 100° to both sides and back at 90, 180 and 360° a second, a little in each frame, and every frame drawn is measured (`Draw3D`). Holding still, both feet stay within 0.16 m of the face and nothing goes more than 3 cm into it; climbing down, where the walk has a pose every 10°, one foot stays within 0.2 m and nothing goes more than 6 cm in. The evidence gives the turn beside the turn the pose is for (finding M06-016). |
| `backend/climb/AUTH-03-height-outside-the-rope` | `sp-cba`, `dedicated-hc-*` | Heights of 1000 m, -50 m and 30 m on the rope from the holder's own machine leave the server's height and shared length above the hip as they were; a height inside the rope is taken (AUTH-03). |
| `backend/climb/US-074-watchers-see-no-jump-in-a-long-frame` | `dedicated-hc-*` | One frame held 0.54 s on the climber's machine mid push off: in it the climber moves no more than 0.05 s of the swing, and the server and the headless client draw no change of a frame's step over 0.1 m (finding M02-007). |
| `backend/gun/GL-01-the-round-fires-from-every-launcher-at-its-own-speed` | `sp-cba`, `dedicated-two-cba` | Every muzzle that takes the game's 40mm grenade takes `agh_40mm`, and of the magazine wells only `CBA_40mm_M203` and `UGL_40x36` hold it; loaded in the EGLM and the MX 3GL it is none of the throwables, plays no throw, and fired as soon after the load as the game allows leaves within 1° of where the player looks; from both it leaves the muzzle at `agh_40mmSpeed`, lands about 50 m off at 45° and rises about 25 m straight up; at 30 m/s by the setting it leaves at 30; its rope is of 100 m with source `40mm`, and the round a retrieval gives back loads and fires again. In `dedicated-two-cba` the shooter is `p2`. |
| `backend/gun/GUN-07-the-motor-takes-the-climber-up-at-its-speed` | `sp-cba` | On the gun's rope with the gun in hand, tired, `p1` goes up and down at `agh_speedMotor` within 15 % in the pose `agh_rope_motor` and no hand climb's state, with no stamina spent, and stopped it rises no more than 0.05 m in 2 s (M17-011); drawing the rifle goes back to the hand climb, at no more than the hand speed, in `agh_rope_up_rfl_<pace>`. |
| `backend/gun/GUN-07-the-player-s-weapon-keys-switch-weapons-on-the-rope` | `sp-cba` | On the gun's rope with an MX on the back, `agh_fnc_weaponKey`, the path a press of the player's own weapon key takes: holding still, the primary key brings the MX through `agh_rope_pst_rfl` to `agh_rope_rfl`, still `HOLDING`, and a second press does nothing; climbing up by hand, the sidearm key brings the gun and `agh_rope_motor`; climbing up by motor, the primary key brings the MX and `agh_rope_up_rfl_<pace>`. The key press itself is the user's look in `backend/g7/US-069-ropes-over-a-street`. |
| `backend/throw/THR-01-the-launch-speed-sets-how-fast-and-far-a-throw-goes` | `sp-cba` | `agh_throwSpeed` is 14 on the server and on `p1`, and both thrown hooks' `initSpeed` is 14; a throw as the game throws it leaves at 14 m/s within 0.3, a speed that carries a throw at 45° 20 m within 0.9, and lies within 1.5 m of where that speed carries it; with the setting at 10 on `p1` a throw leaves at 10 m/s and lies where 10 m/s carries it. The cleanup sets the setting back. |
| `backend/rope/AUTH-07-every-remote-call-is-a-whitelisted-function` | `sp-cba` | Read from the game's config and from the mod's script files as the game loaded them: every server function of section 6.5 is whitelisted for the server alone with no join entry, every server-to-client function for clients alone, no other function of the mod is listed, and every `remoteExec` and `remoteExecCall` in the mod's functions and init scripts names a listed function or none, so the mod remote-executes no command of the game (AUTH-07, MP-05). |
| `backend/throw/THR-03-a-taken-hook-is-hidden-on-every-machine-through-the-server` | `dedicated-hc-cba` | `p1` takes a missed hook with the game's Take, which asks the server through `agh_fnc_srvTaken`; the server and the headless client log it each frame and never show it upright (THR-03, MP-05). |
| `backend/perf/PERF-05-a-climb-among-twenty-ropes-costs-no-more-than-the-held-rope` | `sp-cba` | 20 long ropes 0.25 m apart, `p1` on one: its hanging part is drawn with no simple object and its objects at rest are hidden, a drawing of it with all of it moved takes under 1.30 ms (PERF-02), `p1` climbs, and off the rope the objects at rest show again and the others are gone (C4). |
| `backend/perf/PERF-05-twenty-ropes-and-two-climbers-keep-the-frame-rate` | `dedicated-two-cba`, `dedicated-two-cba-ace` | Three stacks side by side; the server's, `p1`'s and `p2`'s frame rates over 30 s with no rope, with 20 long ropes up, `p1`'s and `p2`'s placed ropes and 18 the server puts up along the lips, the grapple gun's among them, while `p1` and `p2` climb up and down theirs between 3 m and 8 m, and with no rope again; each machine's rate with the ropes within 15 % of the mean of its two without (PERF-05), and with the 20 ropes up and nobody on them no held-rope handler on the clients and no more CBA per-frame handlers on the server (PERF-01). |
| `backend/spk/SPK-08-watcher` | `dedicated-hc-cba` | How the server and a headless client see a climber swing and push off, SPK-08 (`docs/milestones/m02.md`). |
| `backend/throw/THR-03-every-hook-leaves-a-rope` | `sp-cba`, `sp-cba-ace`, `dedicated-hc-cba`, `dedicated-two-cba` | The landing from a real throw or shot to its rope: one rope and one hook in every frame from the hand on, the rope's state, drawing and count, the length and item of each hook, the 40mm round and the hidden gun hook of release 0.1.0 among them, a retrieve from the hook and the coil and a break, the catch at a lip, the hook that falls and lies, past a vehicle, a person, a fence, a tree and a bush, the one cling, forged flights, a 40mm round's at the gun's speed among them, and a report without an arrival, that no hook really thrown or fired is refused, from a thrower on the move too, and what making the falling hook costs. With two players `p2` shows one rope and one hook in every frame of each landing, draws the rope as the server has it, and takes back from its middle one that `p1` threw. |
| `backend/rope/PLC-02-a-placed-rope-hangs-to-the-first-thing-a-player-can-stand-on` | `sp-cba`, `dedicated-hc-cba` | A placed rope from every lip of every target through nothing solid, across nothing a player can stand on, and ending where one can, or at the foot; and one that ends on a ledge by its state, count, drawing, retrieve from any point, and the part a player is offered to get on. "Place hook" is offered at an edge and not on open ground within a second of `p1` standing there, a player who stands still causes no look, and one who turns does (PLC-01, PERF-08). A hook chosen for the throw is placed from the scroll menu by its length, and the hidden hooks to place of release 0.1.0 leave the rope of, and give back, the hook they became. |
| `backend/climb/CLB-13-a-climber-goes-up-and-down-each-part-of-a-rope` | `sp-cba`, `dedicated-hc-cba`, `dedicated-two-cba` | A climber on a rope over a ledge, over a wall, down a steep slope and past a slight bend: up and down each part, frame by frame with nothing solid before the hip and no stop on the way, climb over at each edge, the part faced or the nearest, none through a wall, and back to rest after a walk and a push off; and got on from a hotel's balcony over its railing, which is higher than the hip (CLB-13). With two players `p2` sees at each stop the climb state, the part, and the rope through the hip or as it lay. |
| `backend/rope/MP-01-a-late-joiner-has-every-rope-as-it-lies` | `dedicated-late-cba` | `p2` joins a game with a rope over a ledge whose lower part `p1` is on, a placed rope, one 14 km from the map's corner, one that lies with no edge, one that was taken back and a hook still falling: it has each rope once, with the server's corners, parts, coil and hook to a tenth of a millimetre and none at the map's origin, the falling hook with its loose rope and then its rope, `p1` on their part, and the count; and it takes the lying rope back from its middle (MP-01, C5). |
| `backend/rope/ROPE-10-a-rope-far-from-the-corner-of-a-large-map` | `sp-altis-cba`, `sp-cba` | Ropes laid and drawn 36 km from the corner of Altis, and on `VR` beside it: through nothing solid, caught, clear of a plain face, and one from a real throw. |
| `backend/spk/SPK-07-port`, `-arc`, `-ropes`, `-many` | `sp-cba`, `dedicated-hc-cba` | The laid rope's trace, SPK-07 (`docs/milestones/m14.md`). They carry the area tag `backend-lay`, which no gate's command names, as `-ropes` and `-many` take minutes: a round that changes the trace runs `--tag backend-lay`. |
| `backend/start/G5-start` | `dedicated-hc-*` | G5, below. |
| `backend/start/G5-log-rule` | `dedicated-hc-cba` | G5's log rule, below. |
| `backend/start/G3-failure-caught` | `dedicated-hc-cba` | Fails on purpose, below. |
| `backend/perf/PERF-02-what-a-climb-runs-in-a-frame-among-twenty-ropes-stays-under-its-bar` | `sp-cba` | 20 long ropes 0.25 m apart, `p1` on one: the frames of a climb 5 m up and down at 60 a second, run on a copy of the hold, take under 0.3 ms each for the swing with its keep-out (`agh_fnc_swingStep`) and the look for what the body is in (`agh_fnc_bodyPass`) together (PERF-02, SPK-08, M06-010). |
| `backend/perf/PERF-02-a-climb-and-a-shot-among-twenty-ropes-of-100-m` | `sp-cba` | 20 ropes of 100 m down a drop of 99 m, `p1` on one: at most 20 objects a rope and no script for them at rest (PERF-01), no frame of 50 ms or more as each is taken down (PERF-01), a drawing of the held rope under 1.30 ms at its bottom, middle and top and a hook in flight under 2.0 ms a frame on average (PERF-02). What the ropes at rest and the climb add to a frame, the speeds and stamina by hand, by motor and in a slide, and the walk along the wall are recorded. |
| `backend/perf/PERF-06-ropes-of-100-m-are-laid-beside-a-tower-over-roofs-and-over-rocks` | `sp-cba`, `dedicated-hc-cba` | Ropes of 100 m laid beside a tower, over a town's roofs and over large rocks: one hook's rope is up within 1 s of its lying still (FB-01), and what the server's frame rate and longest frame are meanwhile and how long the last of ten waits (PERF-06). |
| `backend/g7/US-029-crash-while-holding` | `dedicated-hc-cba` | The hand over of M03's G7 (`docs/milestones/m03.md`). |
| `backend/g7/US-002-four-hooks-to-carry` | `sp-cba` | The hand over of M07's G7 for the two points of the user's look (`docs/milestones/m07.md`, "The user's look"): the 40mm round from the MX 3GL and the EGLM over a range marked each 10 m, chosen with the weapon key and fired right after a load, and "Place hook" at the edges of two stacked containers and not on the ground. |
| `backend/g7/US-069-ropes-over-a-street` | `sp-cba` | The hand over of M14's G7 (`docs/milestones/m14.md`, "The user's look at the whole"): a street of buildings and a hotel to walk through, with ropes up and hooks to throw, fire and place, the grapple gun's motor and weapons on the rope. |
| `backend/climb/US-008-2-switch-turn-aim-fire-reload` | `sp-*` | US-008 criterion 2: the switch through the mod's switch state, the climber hanging from nothing, the turn and the game's own turn of the unit about the rope, all the way round against the face, the sights, a round fired and a reload. |
| `backend/climb/CLB-08-the-room-fits-the-crouch` | `sp-*`, `dedicated-hc-cba` | The crouch a climb over ends in, with each weapon and none, measured by its hit and fire geometry against the room's settings: its top within the height, its reach behind its feet within the 0.35 of the depth the end point lies from the lip, its reach ahead within the rest, and its width within the room's; and the game's standing soldier, measured the same way, is no taller than the 1.9 m looked for to stand in, nor more than 0.15 m under it (CLB-16). At the handrail of a headquarters' staircase the room goes up with the rail, while a wall to either side and a low ceiling refuse; a climber goes over it, ends on the steps unhurt and gets on again from them (CLB-08). |
| `backend/anims/PLAT-04-own-states` | `sp-*`, `dedicated-hc-cba` | Every rope state the mod's own, each pace of the climbs among them, its file there, nothing of the game's leading in; each plays and every machine sees it; an AI soldier walks past a rope in the game's states. |
| `backend/g7/US-008-weapons-on-the-rope` | `sp-cba` | The hand over of M05's G7 (`docs/milestones/m05.md`). |
| `backend/g7/ROPE-01-a-held-rope-among-others` | `sp-cba` | The hand over of M06's G7 in singleplayer: how a held rope is drawn while its climber climbs, swings and turns among six others, and the loose rope with a segment a metre. |
| `backend/g7/FB-02-hooks-heard-by-a-second-player`, `backend/g7/MP-06-watch-a-swing-a-walk-and-a-push-off`, `backend/g7/US-031-a-placer-s-crash-leaves-the-rope-for-another-player`, `backend/g7/SIG-01-the-gun-s-shot-heard-by-a-second-player`, `backend/g7/PLAT-04-watch-every-rope-state-from-a-second-seat`, `backend/g7/CLB-03-watch-a-turned-climber-walk-and-turn`, `backend/g7/US-076-watch-hooks-fly-from-a-second-seat`, `backend/g7/GUN-07-watch-a-motor-climb` | `dedicated-two-cba` | The hand overs of the looks with a second player DEF-07 carries to M06's G7, from `p2`'s seat (`plan/deferred/07-multi-player-setups-on-another-machine.md`, "Current behaviour"). The server's loop in several takes each rope down 8 s after it went up (`g7RopesDown` of `tests/_lib/backend_rope.sqf`); how each scene holds its situation is under "The in-game checks of G7", below. The user skipped the two looks by ear, `FB-02` and `SIG-01`, as Shakedown 0.2.1 starts every game client with `-noSound`; they can be heard with `--sound p2`, below. |

### The check that fails on purpose

`backend/start/G3-failure-caught` raises a script error on `p1`, a game client, while the body runs on the server, and must end `fail` / `script-error` naming `p1`: it shows that a failure on a machine other than the lead reaches the result, which G3 and G4 rely on. It carries no area tag and no gate's tag, so no gate selects it; it runs alone and the round reads its outcome:

```
shakedown run --setup dedicated-hc-cba backend/start/G3-failure-caught
```

### The in-game checks of G7

Each `G7` check builds its situation, waits until what the user is to judge is there, and hands `p1`'s window to the user with the list of what to look for (`spec/07-tech-stack.md`, section 6.7, "In-game checks (G7)"). They carry the tags `G7` and `G7-mNN` alone, no `backend`, area, milestone or ID tag, which G2 holds (`docs/building.md`, "The name check"), so no selection but `--tag G7`, `--tag G7-mNN` or their ids starts a hand over, and each runs alone with the user at the machine; Ctrl+Shift+H in `p1`'s window hides the list and shows it again; the session then stays up until the round stops it:

```
shakedown run --setup sp-cba backend/g7/US-008-weapons-on-the-rope
shakedown run --setup sp-cba backend/g7/US-002-four-hooks-to-carry
shakedown run --setup sp-cba backend/g7/US-069-ropes-over-a-street
shakedown run --setup sp-cba backend/g7/ROPE-01-a-held-rope-among-others
shakedown session stop
```

Every game client is silent unless the start names it. A look by ear is run with the sound of the client whose window the user takes, and of no other, since all play on the same speakers; a session that runs cannot turn it on (Shakedown 0.2.6, `docs/handing-over.md`, "Hearing a client"):

```
shakedown run --setup dedicated-two-cba --sound p2 backend/g7/FB-02-hooks-heard-by-a-second-player
shakedown run --setup dedicated-two-cba --sound p2 backend/g7/SIG-01-the-gun-s-shot-heard-by-a-second-player
```

In singleplayer the user leaves the game's window with Esc, which pauses the game: its mission time stops, Shakedown flags the machine, and every later run in that session ends `invalid`, a `shakedown reset` included. So each look in `sp-*` gets a fresh session, and the user stays out of the window until the check has handed over. A dedicated setup does not pause.

A hand over with a second player, in `dedicated-two-*` or `dedicated-late-*`, hands `p2`'s window over while a loop on `p1`'s machine plays the climber or thrower for up to 10 minutes. Each such scene holds its situation for its whole run: every player carries nothing to throw (`g7NoThrowables` of `tests/_lib/backend_rope.sqf`), a thrower carries a carryall and only the hooks the loop gives it (`g7Kit`), hooks are thrown and fired at points in front of `p1` that the scene's header names, a loop that throws ends if `p1` dies or leaves where it stands (`g7Holds`), a looping scene ends any loop an earlier scene left on `p1` (`bk_g7Loop`) and any rope remover it left on the server (`bk_g7Down`), and a climbing loop climbs between fixed lengths of rope, so it never reaches the ground. The scenes were each run on 2026-12-26 with readings of the server and `p1` at the start, after a minute and after five (`docs/milestones/m06.md`, "The G7 scenes with a second player").

**Input with nobody at the machine.** On this machine, on 2026-12-26, with nobody at the mouse or the keyboard and no check running, both game clients of one session read the same input at the same moments, the game's actions Gear, TurnLeft, MoveBack and TurnRight between 421 s and 425 s of mission time (`inputAction`, logged each frame on each client), and `p1` threw one of its hand grenades at 152 s; in a scene a grenade so thrown killed `p1` on the rope and left the scene's loop to go on from the respawn. One input reaching every client at once is what a game controller or a virtual one gives, which the game reads whichever window has the focus; a key goes to the focused window alone. So the scenes carry nothing to throw, and a player's unit that turns, walks or opens its inventory by itself during a run is this input, not the mod. Disconnecting game controllers, or turning off Steam Input for Arma 3, before a run is the user's to do.

## The gates

| Gate | Command |
|---|---|
| G2 | `hemtt script check_names` (`docs/building.md`, "The name check") |
| G3 and G4 | `shakedown run --setup <setup> --tag backend-rope --tag backend-climb --tag backend-throw --tag backend-gun --tag backend-anims --tag backend-items --tag backend-perf`, once in `sp-cba`, and the checks that need ACE once in `sp-cba-ace`, by id, which are G3; in the dedicated setups, which are G4, when the user asks for it and at a release, one `shakedown run --setup` per setup (`spec/07-tech-stack.md`, section 5, "Once, in singleplayer"); a check that does not name the run's setup ends `not run` |
| G5 | when the user asks for it, `shakedown run --each-setup --tag G5`, which runs `backend/start/G5-start` in `dedicated-hc-cba` and `dedicated-hc-cba-ace`, the shape that starts every kind of machine; then, in a session of each, the two greps of the log rule below over `server`, `p1` and `hc1`, with no `--run`, which reads each machine's log from its game start |
| G6 | the test developer's `shakedown run --setup <setup> --tag acceptance-<milestone>`, once in `sp-cba`, and the checks that need ACE once in `sp-cba-ace`; the dedicated setups when the user asks for it |
| G7 | `shakedown run --setup <setup> <id>` for each `G7` check, with the user at the machine |
| G8 | at a release: the acceptance suite in each dedicated setup, one `shakedown run --setup` per setup; the performance run, below; and after `hemtt release`, `hemtt script check_release` (`docs/building.md`, "The release") |

**The performance run** (PERF-01, PERF-02, PERF-04 to PERF-06, US-065) is these checks, each in its own `shakedown run --setup`: `backend/perf/PERF-05-twenty-ropes-and-two-climbers-keep-the-frame-rate` in `dedicated-two-cba`, the frame rate of the server and both clients with 20 ropes up and two climbing against the same mission without ropes, read before and after, and no per-frame handler for ropes nobody is on (PERF-05, PERF-01); `backend/perf/PERF-05-a-climb-among-twenty-ropes-costs-no-more-than-the-held-rope` in `sp-cba`, the drawing of a held rope among 20 (PERF-02); `backend/perf/PERF-02-what-a-climb-runs-in-a-frame-among-twenty-ropes-stays-under-its-bar` in `sp-cba`, what a climb runs in each frame among 20 (PERF-02); `backend/perf/PERF-02-a-climb-and-a-shot-among-twenty-ropes-of-100-m` in `sp-cba`, 20 ropes of 100 m at rest, held, taken down and with a hook in flight beside them (PERF-01, PERF-02); `backend/perf/PERF-06-ropes-of-100-m-are-laid-beside-a-tower-over-roofs-and-over-rocks` in `dedicated-hc-cba`, the wait for a rope of 100 m and what laying it costs the server (PERF-06, FB-01); `backend/rope/PLC-01-a-placed-hook-finds-the-lip-of-every-target` and `backend/spk/SPK-07-many` in `dedicated-hc-cba`, the cost of a placement and of laying ropes on a dedicated server (PERF-06); and `backend/rope/AUTH-02-headless-client` in `dedicated-hc-cba`, a headless client that runs no player code (PLAT-05). No test reads what a look for a top costs among 20 ropes, what hooks at rest cost (PERF-01, PERF-02), or that each rope is one join entry (PERF-04): the next release's G8 needs them (DEF-16). The server and the clients share the machine's threads, so the run holds the frame rate with ropes against the mission without them on the same machine, and its absolute frame rates say nothing of a server of its own.

`backend/start/G5-start` holds that every machine loads `agh_main`, that every machine reads one `versionStr` of it, and that the mod's functions are compiled on every machine. A run's logs hold only the lines from its start marker on, after the game started, so the start line and a warning box are read from the session's whole log, while the session runs.

### The log rule of G5

Every dedicated server of game 2.22 writes one warning box during engine start-up, with no mod and no mission, and G5 accepts that one line on `server` alone (`spec/07-tech-stack.md`, section 5, "The engine's start-up line"; https://github.com/casvanluijtelaar/shakedown/issues/1):

```
Warning Message: You cannot play/edit this mission; it is dependent on downloadable content that has been deleted.\na3_characters_f
```

`shakedown logs --grep` takes Rust's regular expressions, which have no look-around, so the rule is two greps. In a running session of the setup, with no `--run`:

```
shakedown logs --machine <m> --grep "(?i)warning message|(warning|error).*agh"
shakedown logs --machine server --grep "^\s*\d{1,2}:\d{2}:\d{2} Warning Message: You cannot play/edit this mission; it is dependent on downloadable content that has been deleted\.\x5Cna3_characters_f$"
```

- On `p1` and `hc1` the first grep prints no line.
- On `server` the first grep prints only lines the second prints too. A line only the first prints fails G5.

The backslash before `n` is `\x5C` in the second grep: Git Bash hands a `\\` to `shakedown.exe` as one backslash, and the grep then matches nothing, so the accepted line would fail G5. Shakedown's agent tool `logs` takes `\\n` as written.

**The test of the rule** is `backend/start/G5-log-rule`, in `dedicated-hc-cba`, tagged `backend`, `backend-m00` and `G5-log-rule`. It writes, with `diag_log text`, on `server` the engine's line, the same text naming `a3_modules_f`, and another warning box; and on `p1` and `hc1` the engine's line. Since it writes warning boxes into the RPT, it carries no `G5` tag and runs alone in its own session, never in a session whose whole log G5 reads:

```
shakedown run --setup dedicated-hc-cba backend/start/G5-log-rule
```

The round then runs the two greps with `--run <run id> --check backend/start/G5-log-rule` and holds them to this outcome:

| Machine | The first grep prints | The second grep prints | G5's verdict on those lines |
|---|---|---|---|
| `server` | the three lines | the engine's line only | the near miss and the other warning box fail; the engine's line does not |
| `p1`, `hc1` | the engine's line | not run | it fails |

Without the rule, the first grep alone, the engine's line on `server` fails G5 as it does in every dedicated start. Shakedown 0.2.6 gives a check no way to read a machine's log, so the verdict is the round's reading of the two greps, not the check's outcome; the check itself passes once it has written its lines.

## Agent tools

`.mcp.json` at the root declares `shakedown mcp` as the server `shakedown`. A Claude Code session started at the root has every tool as `mcp__shakedown__<tool>`; the server finds the project from the folder it starts in. All 17 tools answered on 2026-12-08: `status`, `session_start`, `session_stop`, `list_checks`, `run_start`, `run_status`, `run_result`, `run_stop`, `reset`, `reload`, `exec`, `wait_until`, `expect`, `inspect`, `logs`, `errors` and `guide`.
