---
type: Documentation
title: Testing with Shakedown
description: "How the one Shakedown project is set up, its mods, pins, setups and reload, how a turn starts, keeps and stops a session, how the tests and the gates run, and the agent tools."
---

# Testing with Shakedown

Every check and every gate from G3 to G7 runs on Shakedown 0.2.5 (`spec/07-tech-stack.md`, sections 5 and 6.7). G1 is HEMTT's build (`docs/building.md`).

## Installing Shakedown

Install the release `v0.2.5` with its installer, in PowerShell:

```
$env:SHAKEDOWN_VERSION = '0.2.5'
irm https://github.com/casvanluijtelaar/shakedown/releases/download/v0.2.5/install.ps1 | iex
```

It installs into `%LOCALAPPDATA%\Programs\Shakedown` and adds that folder to the user's `PATH`; a terminal opened afterwards runs `shakedown version`, which prints `shakedown 0.2.5`.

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

The backend's checks are written from the source, one `.sqf` file per check in a folder per area, each tagged `backend`, `backend-mNN` for its milestone and `backend-<area>` with the IDs it holds the mod to (`spec/07-tech-stack.md`, section 6.7). A check that throws or fires at an object it made first waits until the machine that throws or fires has the object where the server has it, as `stack` below does for its top container, and turns the object's simulation off only once that machine has it: at the first check of a fresh dedicated session a game client kept an object made and turned off at once for about 50 s where it was made, by the map's origin, and a hook then flew through where the object stands on the server (`backend/throw/US-001-thrown-hook-catches`, its wall). The helpers they share are five library files:

- `tests/_lib/backend_rope.sqf`, `call skd_lib_backend_rope`, which defines `bk_rope` on the machine that calls it and returns it, a HashMap of code. On any machine: the rope's state as the machine reads it (`snap`), how far two drawn ropes lie apart (`apart`, `distLine`, `coil`), what is wrong with the rope a machine draws against the server's (`drawnProblems`), what it draws its ropes with (`drawnAs`), handing a unit its placed hooks (`give`), climbing a distance (`climb`), landing, healing, keeping a unit alive while the engine's damage is read (`keepAlive`, `stopKeepAlive`; with ACE it also sets the unit's `ace_medical_allowDamage` false, because ACE's own damage handler wounds the unit whatever a later handler returns, and a 15 m fall then at times kills it with a fatal injury no heal undoes), what keeps a unit down for a check's evidence (`medState`: life state, damage, ACE's medical state and every `ace_medical` variable), and whether a scroll-menu action is offered (`offered`). In a check's body only: the scene (seven containers stacked 18.5 m high at `[1000, 1040]` on VR, simulation off), the cleanup, placing a rope through the mod's own functions, retrieving it, and the assertions that every machine reads (`expectAgree`) and draws (`expectDrawn`) the rope as the server.
- `tests/_lib/backend_swing.sqf`, `call skd_lib_backend_swing`, which defines `bk_swing`, for the climber's swing, where the climber is local: getting on and waiting for the hold (`getOn`), climbing to a length of rope above the hip at a speed set for the climb and waiting until at rest (`toLen`), the nearest surface to the body (`bodyDist`), recording each frame of the hold (`record`, `stop`) and reading a push off from it (`pushOut`), stepping a copy of the hold at a fixed frame time (`simulate`), waiting in game time (`waitGame`); in a check's body, the cleanup that ends a hold and a recording and gives back stamina and simulation (`cleanup`).
- `tests/_lib/backend_letgo.sqf`, `call skd_lib_backend_letgo`: one let go at a height after a hold, as `backend/climb/US-009-1-let-go-falls-h<height>` run it.
- `tests/_lib/backend_throw.sqf`, `call skd_lib_backend_throw`, which defines `bk_throw`. On any machine: the first surface straight down (`topAt`), and a throw with the game's own throw where the thrower is local (`throw`): `forceWeaponFire` with the hook's muzzle, up to four tries, the hook steered a frame later from where it is onto a target at a set angle, since a script cannot aim and a hook put back would lie behind its loose rope's end, optionally a forged landing report sent while it flies, and the mod's own report read from the hook's first `HitPart`. In a check's body only: two stacked containers at `[1000, 1040]` (`stack`), standing `p1` still where the server has it (`stand`), a throw of `p1`'s and the server's decision of it (`decideP1`), and what the server made of a step 4 s on (`outcome`).
- `tests/_lib/backend_gun.sqf`, `call skd_lib_backend_gun`, which defines `bk_gun`. Where the unit is local: a hook loaded into the grapple gun from the inventory with the game's own load action, the one the inventory's drag runs (`load`); the gun in hand with a backpack and a hook loaded, scheduled (`arm`); a shot with the engine's own fire, up to four tries, once the gun points level, the hook turned a frame later where it is onto the low arc to a target at the speed it left with, since a script cannot aim and the hook falls on its way, with what it leaves: its speed, a loose rope at it, its first `HitPart`, the rounds left (`fire`). In a check's body only: a shot and the server's decision of it (`shoot`), standing below lip A of the rope scene (`stand`), the face just below lip A (`faceTarget`), `p1` firing at that face, the catch with the rope tied to nobody (`catch`), and the cleanup: every hook and gun gone.

Every check that puts a rope up registers the cleanup first: on the server every rope comes down and `agh_ropeCount` is 0, and on each machine with a player the hold ends, the climb speeds are the settings' again and the damage handler goes. A check that passes has already retrieved its ropes.

A let go of `US-009-1-let-go-falls-h2`, `-h3` and `-h5` and the long frame of `PR-07-ground-in-a-long-frame` are made again, up to three tries, only when the climber's longest frame on the way, which the check measures, shows a stall of the machine carried the climber off the height the check needs; the evidence holds every try.

| Check | Setups | What it holds |
|---|---|---|
| `backend/rope/CTL-02-actions-and-keys` | singleplayer, `dedicated-hc-*` | The five actions on every player's unit, none offered off a rope with no hook or rope near, the eight keys with their defaults, let go on Ctrl+X and push off on the player's own jump key, let go and push off off a rope passing through; no player code on the headless client. |
| `backend/rope/CTL-02-actions-after-respawn` | `dedicated-hc-*` | `p1` dies off a rope and respawns, then dies on a rope and respawns: each new unit carries the five actions, a climb state `OFF` and `agh_onRope` null on the server and `p1`, and is offered place hook; the rope it died on is freed, get on is offered there, and the new unit places and retrieves a rope (finding M00-006). |
| `backend/rope/PR-05-place` | singleplayer, `dedicated-hc-*` | Placing on open ground refused with `noEdge`; the long rope at the lip: state, one join entry on every machine with a player, the same state and the drawn rope within 1 m of the server's, every object the rope model at its own size (ROPE-05); nothing on the headless client or the server. |
| `backend/rope/ROPE-05-feature-capacity` | `sp-cba` | The 2,000 objects of 20 long ropes all taken as features. |
| `backend/rope/ROPE-05-drawn-at-its-own-size` | singleplayer | The long rope drawn afresh with `p1` 5 m, 40 m, 150 m and 5 m again from its foot: each time one object on each drawn point, each a feature of the rope model at scale 1. |
| `backend/rope/PR-10-retrieve` | singleplayer, `dedicated-two-*` | Retrieving refused out of reach, then from the foot of the face, on a dedicated server by `p2`, who did not place it: the hook back, the count 0, `agh_ropeDown` with `retrieved`, nothing listed or drawn. |
| `backend/rope/AUTH-02-headless-client` | `dedicated-hc-*` | The headless client's calls of the client functions for `p1`'s unit change nothing, and it runs no player code. |
| `backend/rope/AUTH-03-forged-requests` | `dedicated-two-*` | Forged and malformed requests from `p1` for `p2`'s unit change nothing. |
| `backend/rope/PR-12-late-joiner` | `dedicated-late-*` | `p2` joins with a rope up that `p1` holds and a retrieved one gone: it lists the one rope once, reads its state and holder as the server, and draws it through `p1`'s hip as `p1` does. |
| `backend/rope/US-031-placer-leaves` | `dedicated-two-*` | The placer `p1` leaves with `skd_fnc_leave`: the rope stays, free; `p2` gets on, lets go and retrieves it. |
| `backend/climb/PR-07-get-on-climb-let-go` | singleplayer, `dedicated-two-*` | Getting on refused out of reach, then from below; the holder and `agh_holderChanged` on every machine; on a dedicated server the climber is `p2`, and `p1` is refused `taken` and draws the rope through `p2`'s hip; climbing up and down at the set speeds while every machine draws the rope through the hip; let go 2 m up at once, unhurt; climbing down to the ground. |
| `backend/climb/CTL-02-let-go-scroll-menu` | singleplayer, `dedicated-hc-*` | The short rope hanging with no coil; from the top, "Let go of the rope" offered only on the rope and chosen with `skd_fnc_useAction` drops the player 15 m, with the engine's fall damage; the player's state on landing, and when it is not awake after the heal its state then, are in the evidence (`medState`). |
| `backend/climb/US-009-1-let-go-falls-h2`, `-h3`, `-h5` | singleplayer | Five let gos at the height, after holds of no time, one frame, 0.1 s, 0.5 s and 2 s: off at once, 5 cm lower within 0.3 s, at rest on the ground (finding M00-002). |
| `backend/climb/PR-07-ground-in-a-long-frame` | singleplayer, `dedicated-hc-*` | One frame of 0.5 s or 1.5 s, 3 m above the ground at 5 m/s: the climber stands on the ground in the frame the hold ends, unhurt; on a dedicated server the server then frees the rope. |
| `backend/climb/CLB-02-let-go-as-the-game-fall` | singleplayer | A let go 15 m up deals the game's own fall damage from that point, within 0.1 or 10 %. |
| `backend/throw/ROPE-03-balcony-floor-behind-parapet` | `sp-cba`, `dedicated-hc-cba` | The server's edge check on six landings on `Land_i_House_Big_02_V1_F`'s balcony floors 0.1 m behind the parapet, arriving low over it straight on and 45° either side, and on landings straight on every 0.005 m from 0.1 m to 0.6 m behind the south parapet: each finds the lip on the parapet's top; open ground in front finds none (finding M01-005). |
| `backend/throw/ROPE-03-touch-reported-off-the-geometry` | `sp-cba`, `dedicated-hc-cba` | The server's edge check at the touches the verify of finding M01-004 reported off the geometry LOD, each with an arrival of the way it was thrown: on the fire geometry flush with the wall above `Land_Cargo_Patrol_V1_F`'s north ledge, inside the geometry LOD's ledge, and 0.004 m above the ledge; on its east post below the 0.04 m seam in its roof; on `Land_Cargo_HQ_V1_F`'s roof by the 0.05 m slot to its awning, and on the face of its east rim, a parapet 1.003 m high; on `Land_SharpRock_monolith`'s fire geometry 0.2 m to 0.4 m out from its geometry LOD; and on `Land_BluntRock_spike`'s top pulled at 45° across its 66° face: each has an edge; and a hook rising under the shutter south of the east post meets its underside: no edge. Then `p1` throws with the game's throw, steered from 7 m out, straight on and 45° either way, at those lips, the monolith sunk 10 m to be within reach from the ground, the east post's face 0.35 m below its roof straight on and from 45° north, as from 45° south the shutter stands in the hook's way: each catches. A throw the game's throw carries over the target, reported just above its top with an arrival that meets no surface of the geometry LOD within 1 m, misses as ROPE-03 says and is thrown again, up to three times. The evidence holds each throw's aim, report and decision (finding M01-004). |
| `backend/throw/ROPE-03-the-patrol-tower-s-roof-eave-and-window` | `sp-cba`, `dedicated-hc-cba` | The server's edge check on `Land_Cargo_Patrol_V1_F`: a hook on the roof 0.36 m behind its west lip, falling, is dragged down onto the eave below the lip and catches at the eave's lip; a hook thrown about level from the north, reported 0.02 m above the sill of the window the geometry LOD leaves open, meets no surface and misses (ROPE-03, M17-005). |
| `backend/throw/ROPE-03-dragged-down-a-step-to-the-lip` | `sp-cba` | The server's edge check at the touch the check of finding M01-007 reported on the platform of `Land_Cargo_Patrol_V1_F` by its south lip, pulled at 45°, where 0.4 m below the lip a top rising outward at 15° runs 1 m out: the hook is dragged down that step to the top's own lip, an edge. Then `p1` throws with the game's throw, steered from 7 m out, straight on and 45° either way, at the platform 0.3 m in from that lip: each catches. The evidence holds each throw's aim, report and decision (finding M01-007). |
| `backend/throw/AUTH-03-throw-the-server-sees-without-its-hook` | `dedicated-hc-cba` | The server's fired handler called for `p1`'s throw with no projectile, as a dedicated server's engine calls it for a hook that touches within a frame of leaving the hand, notes the throw; `p1`'s landing report on open ground is decided a miss with `noEdge` and leaves one missed hook; the same report again is dropped with no decision (finding M01-006). |
| `backend/throw/ROPE-03-edge-finder-targets` | `sp-cba`, `dedicated-hc-cba` | SPK-03's run as a test: every ROPE-03 target in a row on VR, the lips found by an oracle of level rays that reads ROPE-03 parts 1 and 2 as they stand, rounded tops and the drop down the face included, and the server's edge check on every landing at them, at their faces, at the hosts that are no edge, at the slope and on open ground, and the placement scan 0.6 m in from each lip and on the vehicles, the slope and open ground; held to ROPE-03's bar per kind of target, the rock cliff at its real lips and its rough rounded lips counted apart, at least 95% of landings and 85% of placements decided right and no landing or placement that must miss caught, a landing within a mean of 1 ms and a placement of 5 ms (PERF-06). The evidence holds each kind's rates, and each object's counts and wrong decisions. |
| `backend/throw/US-001-thrown-hook-catches` | singleplayer, `dedicated-hc-*` | Hooks thrown with the game's throw, steered onto two stacked containers' top and face, a wall's top, once `p1` has the wall where the server has it, its top in the geometry and the fire geometry, and with the long hook from 20.5 m: a catch, the anchor at the lip, source and item, facing the thrower, reaching the ground with a coil toward the thrower, drawn by `p1` within 1 s, one catch sound at the anchor, the count one higher. |
| `backend/throw/US-025-thrown-hook-misses` | singleplayer, `dedicated-hc-*` | Hooks thrown at a container's face 1 m up, a car, a soldier, a wire fence, a tree, open ground beyond reach and open ground as thrown: a miss with `noEdge` or `outOfReach`, one missed hook that comes to rest, no rope, one miss sound where it touched; the throw speed and landing of THR-01; the game's "Take" gives the hook back, and the other missed hooks stay. |
| `backend/throw/US-061-forged-landing-reports` | `sp-cba`, `dedicated-hc-cba` | Reports from `p1`'s machine with no throw, a real throw's report sent again, forged reports for real throws beyond reach, with the origin 6 m off and on a face with no edge, and one naming the long hook for a short throw: only a throw the server saw is decided, once. |
| `backend/climb/PR-08-slide-end-top-climb-over` | singleplayer | The short rope from the top: `AT_TOP` and the key hint naming every key; a slide at `agh_speedSlide` to `AT_END`; a climb to `AT_TOP` straight below the anchor; climb over refused `noRoom` under a container 0.6 m above the lip; then a climb over into a crouch on the top, holding the weapon, the rope free. |
| `backend/climb/CLB-04-the-rope-states-drain-at-half-the-sprint` | `sp-cba` | The game's stamina on the rope, a second at a time: sliding 0, holding within 0.15 of 1.05, climbing up, climbing down and walking the wall within 0.06 or 0.08 of −0.5, a push off within 0.12 of 0.5 a second it lasts; with the G7 kit, rested the game's way, a climb up from 1 m above the foot at the default speed drains within 0.05 of 0.5 a second, and reaches within 1 m of its rested stamina over 0.5 at its speed, measured until it runs out or carried on from the top at the measured rates. |
| `backend/climb/CLB-04-with-ace-fatigue-the-mod-adds-nothing` | `sp-cba-ace` | With ACE fatigue on and the game's stamina off, 5 s of climbing up leave `getStamina` and ACE's reserves where they were, and with `getStamina` 0 climbing up is not refused. |
| `backend/climb/CLB-04-stamina-load-and-hits` | `sp-cba` | Climbing up drains half a second of stamina a second; at zero it stops with `noStamina`, a new climb up, a walk and a push off are refused, climbing down works; holding recovers it; load slows the climb up by `agh_loadSlowdown`, 0.5 by default and 1 set, to the floor; a hit leaves the climber on; bullets and a grenade leave the rope up; unconscious, the climber is released and the rope freed. |
| `backend/climb/CTL-02-climb-scroll-menu` | singleplayer | The climb actions offered only on the rope and while they apply; climb down and climb up 1 m; move right walks the wall and lets the climber swing back to rest; push off; slide to the ground. |
| `backend/climb/AUTH-06-swing-beyond-the-range` | `dedicated-hc-*` | The server shares the length above the hip; a client that puts its climber 6 m beyond it is drawn through a hip within the range on the server and on its own machine. |
| `backend/rope/ROPE-07-anchor-deleted` | singleplayer, `dedicated-hc-*` | The anchor of a held rope deleted on the server: the climber falls, `agh_ropeDown` with `broken` on every machine with a player, the count 0, nothing listed or drawn, a missed hook of the placed hook at the foot of the face that `p1` takes; a free rope's anchor deleted from `p1`'s machine comes down the same way. |
| `backend/rope/ROPE-07-a-second-broken-rope-s-hook-lies-beside-the-first` | singleplayer, `dedicated-hc-*` | A broken rope's hook lies at the foot of the face; a second broken rope at the same lip, its anchor destroyed, lays its hook beside the first, and both lie on the ground out from the face, 1.4 m apart or more (finding M03-001). |
| `backend/rope/US-019-taken-and-out-of-reach` | singleplayer, `dedicated-hc-*` | Get on and retrieve offered at a rope a soldier holds and refused with `taken`, the rope staying with the soldier on every machine; refused with `outOfReach` from 30 m; the two hints' English text; once free, `p1` gets on, lets go and retrieves it. |
| `backend/rope/US-036-claim-in-one-frame` | singleplayer, `dedicated-hc-*` | A soldier local to `p1`'s machine and `p1` ask for one rope in one frame: the soldier gets on, `p1` is refused `taken` once and its climb state stays `OFF` in every frame. |
| `backend/rope/US-029-holder-leaves` | `dedicated-hc-*` | `p1` leaves with `skd_fnc_leave` while holding the rope it put up: freed at once, the rope up and unchanged on the server and the headless client; `p1` joins again, lists it once, reads and draws it as the server, and gets on, lets go and retrieves it from the scroll menu. |
| `backend/rope/MP-02-dead-or-gone-holder-is-free` | singleplayer | A holder written onto the anchor without the server's watch, dead or deleted: `p1` is offered get on and gets on at once. |
| `backend/rope/US-052-actions-after-the-mission-removes-them` | singleplayer, `dedicated-hc-*` | After `removeAllActions` and after one `removeAction`, the mod's 12 actions are back within 3 s, each once; with the commanding menu hidden, get on, let go (menu and key, after a `removeAllActions` on the rope) and retrieve work. |
| `backend/rope/US-034-forged-requests-for-other-units` | `dedicated-hc-*` | `p1`'s machine forges a retrieve of the rope `p1` holds, requests for soldiers of the server and the headless client, and malformed requests: for 5 s nothing changes, every machine reads the rope as the server, no script error. |
| `backend/rope/PERF-03-height-shared-at-most-10-a-second` | `dedicated-hc-*` | No change of a free rope's state reaches the headless client in 3 s; with `p1` reporting a height every frame for 4 s, the headless client reads `agh_rope_above` change at most 10 times a second and at least 5. |
| `backend/rope/US-011-any-side` | singleplayer, `dedicated-hc-*` | `p1`, moved to OPFOR after placing a rope, reads and draws it, gets on from the top with the scroll menu, climbs over, and the rope stays up and free for its retrieve. |
| `backend/climb/US-057-watchers-see-the-climber-stop` | `dedicated-hc-*` | The server and the headless client record where they draw `p1` while it climbs 2 m: no frame's move over 0.25 m, no move back down over 0.05 m, and each draws `p1` within 0.1 m of where `p1` stops. |
| `backend/climb/US-057-watchers-see-a-climber-turn-on-the-wall` | `dedicated-hc-*` | `p1` turns 60° on the wall and back at rest, then climbs 1 m turned 60°, in the walk with rows: the server and the headless client never draw it more than 0.12 m back down, the dip of a put of its pose (`docs/animations.md`, "What other machines see of a put"), and each time it rests draw it within 0.1 m of where it is, a second on too. |
| `backend/climb/US-072-drawn-body-off-the-face` | singleplayer, `dedicated-hc-*` | At rest the climber's feet are on the face and no joint of the drawn body from the toes to the head, less what the body reaches round it, is more than 2 cm in it, the depth of a boot's tread; nor climbing, through a push off and through a walk of the wall, as the feet come to the wall included (findings M02-002, M05-002). |
| `backend/climb/CLB-03-feet-on-the-wall-at-every-turn` | `sp-cba` | With the rifle, the sidearm and nothing in hand, turned to both sides until the turn gives no more: it never passes 120° and a turn back is taken whole. At rest at each turn, and climbing up and down and walking left and right at 60° and the limit on both sides: the balls of the feet are on the wall, no joint of the drawn body is in it, measured as above, the rope is drawn within 5 cm of the hip, the legs never hang, and the steps keep the pace of the climb. Pushed off and turned to 170°, `p1` is turned back to 120° without a snap and its feet go on (CLB-01, CLB-03, DEF-11). |
| `backend/climb/CLB-05-unconscious-drops-at-the-foot` | singleplayer, `dedicated-hc-*` | Knocked unconscious 3 m up against the face, by ACE where loaded: off the rope within 0.5 s, in its first frame off it within 0.3 m across the ground of where it hung and not nearer the face, the rope freed within 2 s, the body at rest within 1 m across the ground of below where it hung; woken, it stands (findings M02-001, M02-010). |
| `backend/climb/CLB-05-unconscious-after-a-slide` | singleplayer, `dedicated-hc-*` | Against the face of two stacked `Land_VR_Block_04_F`, the climber slides down from the top to hang at rest 3 m above the ground with their feet on the wall, and is knocked unconscious, by ACE where loaded: in its first second down no frame moves the feet faster than 3 m/s across the ground, the body comes to rest, and woken it stands, within 1 m across the ground of below where it hung (finding M02-013). |
| `backend/climb/US-072-slide-through-a-ledge` | singleplayer, `dedicated-hc-*` | A 1 m cube sticks out of the face with the rope's line 0.1 m behind its front and the climber hanging 0.21 m out in front of it: `p1` slides down through it to 3 m above the ground and climbs back up through it to 13 m, on the rope all the way, its feet within 0.1 m across the ground of where they were (US-072 criterion 5, M02-014). |
| `backend/climb/CLB-14-a-climber-never-climbs-through-a-ledge-the-rope-runs-through` | `sp-cba` | A 1 m cube stands out from the face 10 m up, the rope's line through it: sliding down from the top, `p1` stands on its top and is `OFF`, the rope free on the server (CLB-16); got on at the ground and climbing up for 25 s, `p1` stays on the rope, its head 0.8 m above the hip never above the cube's underside, and its climb has stopped under it over the last 3 s (CLB-14). With the stop taken out of `agh_fnc_swingStep` the head went to 4.5 m above the underside (r-20261220-225235-7). |
| `backend/climb/CLB-11-walk-the-wall-at-the-load-floor` | singleplayer | With `agh_loadSlowdown` at 1 and loaded past `agh_loadFloor`, walking the wall runs no faster than `agh_speedSide` times the floor and 10 % in any 0.5 s, and about it on average (finding M02-004). |
| `backend/climb/AUTH-03-height-outside-the-rope` | `sp-cba`, `dedicated-hc-*` | Heights of 1000 m, -50 m and 30 m on the rope from the holder's own machine leave the server's height and shared length above the hip as they were; a height inside the rope is taken (AUTH-03). |
| `backend/climb/CLB-11-walk-the-wall-at-the-sideways-speed` | singleplayer, `dedicated-hc-cba` | With a soldier's load and 6 m above the hip, walking the wall runs within 10 % of `agh_speedSide` slowed by load on average to 80 % of the way, no faster than it and 5 % over any 1 s, and once at rest, its speed to the side under 0.02 m/s for 1.5 s past any swing beyond, hangs within 3° of 30° (finding M02-005). |
| `backend/climb/US-070-let-go-where-the-body-is-drawn` | singleplayer, `dedicated-hc-cba` | A climber at rest hangs 0.71 m off the face and let go falls from there, landing at its foot; let go swinging out they fall from where they swung, carrying the swing (finding M02-006). |
| `backend/climb/CLB-15-the-held-rope-leaves-the-room-clear` | singleplayer | A room checked above a lip with the held rope running up through it, and nothing else, is clear (finding M02-008). |
| `backend/climb/CLB-11-released-at-the-far-side-the-swing-settles-within-a-swing` | `sp-cba` | With 8 m above the hip, walked the wall right until gravity holds the climber, at least 27° off below the top, and released: the climber swings past below the top by no more than 0.25 m, back over to the walked side no more than once, and is at rest within 10 s within 0.15 m of below the top (the feet's brake on the face, CLB-11). |
| `backend/climb/US-066-released-comes-to-rest-below-the-top` | singleplayer | Walked the wall right to where gravity holds the climber and left to where the scene stops it, held 5 s and released: at rest within 15 s, within 0.1 m of straight below the rope's top (finding M02-009). |
| `backend/climb/US-074-watchers-see-no-jump-in-a-long-frame` | `dedicated-hc-*` | One frame held 0.54 s on the climber's machine mid push off: in it the climber moves no more than 0.05 s of the swing, and the server and the headless client draw no change of a frame's step over 0.1 m (finding M02-007). |
| `backend/climb/CLB-12-push-off-on-the-jump-key` | singleplayer | Push off is bound to the player's own GetOver key; on a rope its press adds the push-off speed straight out from the face and its press and release return true, so the game does not step over. |
| `backend/rope/US-036-two-players-grab-at-once`, `backend/climb/US-057-late-joiner-sees-a-smooth-climb` | `dedicated-two-*`; `dedicated-late-*` | Two players asking at the same server time, and a player who joins late watching a climb and using the rope (DEF-07, `docs/milestones/m06.md`). |
| `backend/gun/ITM-04-the-gun-loads-as-any-magazine-and-fires-at-its-speed` | `sp-cba` | The gun's magazines the two gun hooks and no auto reload; the short gun hook loaded from the inventory leaves at `agh_gunSpeed` within 2 m/s with a loose rope and leaves the gun empty, which the mod does not fill in 3 s; the long one loaded and fired; `agh_fnc_gunReload` loads the version last fired and leaves a loaded gun alone; the game's own `reload` loads a gun hook; with thrown hooks alone the game's reload and `agh_fnc_gunReload` leave the gun empty and the hooks carried. |
| `backend/gun/GUN-01-firing-plays-no-throw-and-the-hook-leaves-at-the-trigger` | `sp-cba` | The gun hooks belong to the gun alone and to no muzzle of `Throw`. Fired with each gun hook, `p1` plays no `gesturethrow*` gesture in any frame from the trigger to 1.5 s after, and the hook leaves in the frame of the trigger or the next; with a gun hook loaded and one carried, the game's throwable is none of them and none is loaded but in the gun (DEF-13). |
| `backend/gun/GUN-02-a-catch-hangs-a-free-rope` | `sp-cba` | A shot at the face below lip A catches: the bare hook on the lip, no loose rope left, the server's holder none and `p1` `OFF`; walking away from the wall for 3 s `p1` stays `OFF` and the rope free; at the rope's foot "Get on rope" gets `p1` on, and let go frees it. |
| `backend/gun/GUN-06-the-launch-speed-sets-how-far-a-45-degree-shot-carries` | `sp-cba` | The short gun hook fired at 45° over open ground leaves at `agh_gunSpeed` within 1 m/s and comes down within 3 % of where that speed carries it with no air friction: at the default 31.3 m/s about 101 m from the muzzle's height, about 100 m over flat ground, and at 20 m/s about 42 m. |
| `backend/gun/GUN-06-a-hook-fired-at-nothing-flies-on-past-its-rope` | `sp-cba` | A short gun hook fired at a mark 60 m out over open ground flies on more than 5 m past its 15 m rope and lies within 2 m of where it was last seen in flight: `outOfReach`, the hook lies flat, nothing of it within 3 m of where `p1` fired from, its loose rope the game's rope of 15 m, its end at the missed hook's eye within 0.3 m, and no per-frame handler of the loose rope left; the missed hook holds the short gun hook, and taken it is the short gun hook in `p1`'s inventory (GUN-04). |
| `backend/gun/GUN-07-the-motor-takes-the-climber-up-at-its-speed` | `sp-cba` | On the gun's rope with the gun in hand, tired, `p1` goes up and down at `agh_speedMotor` within 15 % in the pose `agh_rope_motor` and no hand climb's state, with no stamina spent, and stopped it rises no more than 0.05 m in 2 s (M17-011); drawing the rifle goes back to the hand climb, at no more than the hand speed, in `agh_rope_up_rfl_<pace>`. |
| `backend/gun/GUN-07-the-player-s-weapon-keys-switch-weapons-on-the-rope` | `sp-cba` | On the gun's rope with an MX on the back, `agh_fnc_weaponKey`, the path a press of the player's own weapon key takes: holding still, the primary key brings the MX through `agh_rope_pst_rfl` to `agh_rope_rfl`, still `HOLDING`, and a second press does nothing; climbing up by hand, the sidearm key brings the gun and `agh_rope_motor`; climbing up by motor, the primary key brings the MX and `agh_rope_up_rfl_<pace>`. The key press itself is the user's look in `backend/g7/US-003-the-motor-and-the-balcony`. |
| `backend/throw/THR-01-the-launch-speed-sets-how-fast-and-far-a-throw-goes` | `sp-cba` | `agh_throwSpeed` is 14 on the server and on `p1`, and both thrown hooks' `initSpeed` is 14; a throw as the game throws it leaves at 14 m/s within 0.3, a speed that carries a throw at 45° 20 m within 0.9, and lies within 1.5 m of where that speed carries it; with the setting at 10 on `p1` a throw leaves at 10 m/s and lies where 10 m/s carries it. The cleanup sets the setting back. |
| `backend/throw/THR-03-many-missed-hooks-in-a-row-are-each-taken-back` | `sp-cba` | In a light kit with a carryall, `p1` throws eight short hooks onto open ground one after another, each a miss, and takes each back with Take in the order thrown; with the inventory full a ninth stays where it lies with its hook and loose rope, and is taken once room is made (THR-03, the user's look of 2026-12-21). |
| `backend/throw/THR-03-a-hook-thrown-far-over-open-ground-lies-where-it-lands-and-is-taken-back` | `sp-cba` | A short hook thrown 25 m over open ground flies on more than 5 m past its rope, `outOfReach`, and lies within 2 m of where it was last seen in flight with the short hook and its loose rope at its eye; nothing of it lies within 3 m of the throw's origin; taken with the game's Take, `p1` carries it and the holder and its rope are gone. With the run-out of the flight back in, the hook was made 14.9 m out in mid-air (r-20261220-225340-9). |
| `backend/gun/US-028-the-empty-gun-launches-nothing` | `sp-cba` | The empty gun pulled four times: no shot, still empty with a hook in the inventory, a dry sound, nothing decided. No placed hook or 40mm round among its magazines, and a load given a placed hook leaves it empty. A gun hook taken out of it is no throwable and loads again. On the gun's rope, `p1` drops the gun and the rope stays as it was, `p1` still on it. |
| `backend/gun/US-078-the-guns-rope-stays-and-gives-its-hook-back` | `sp-cba` | The gun's rope counts as one, hangs free and takes `p1` again; a second hook loads and fires while it is up, two ropes; its `agh_item` is the long gun hook, and retrieved it gives the long gun hook back as a magazine, which loads; with no room on `p1` the hook lies at `p1`'s feet as a magazine. |
| `backend/gun/PERF-01-ropes-and-hooks-at-rest-cost-no-frame` | `sp-cba` | The gun's rope, a placed rope and a missed thrown hook with its loose rope at rest: none of the mod's EachFrame handlers on `p1`, no CBA per-frame handler more on `p1` or the server than with nothing up, and `p1`'s frame rate over 10 s within 10 % or 3 frames a second of the reading with nothing up. |
| `backend/climb/CLB-16-a-walk-along-the-wall-onto-a-balcony-stands-the-climber-on-its-floor` | `sp-cba` | Hanging at rest 0.02 m above a container's top beside the rope, `p1` walks the wall onto it at the sideways speed slowed by load: within 8 s `OFF` and standing, and for 2 s the feet stay within 0.1 m of the top and move less than 0.15 m. |
| `backend/climb/CLB-16-a-walk-along-the-wall-onto-a-cube-stands-the-climber-on-it-past-its-side-edge` | `sp-cba` | A floor of the game's 1 m VR cube beside the rope, its west face 0.6 m east of it; `p1` light, load under 0.3, at the default load slowdown multiplier of 0.5, hanging at rest 0.02 m above its top, walks the wall onto it: within 8 s `OFF` and standing with the feet at least 0.2 m in from the west face, and for 2 s they stay within 0.1 m of the top and move less than 0.15 m. Without `AGH_FOOT_SIDE` the feet are put 0.015 m in and sink 0.25 m into the cube (US-080 criterion 1). `p1`'s kit is given back after. |
| `backend/climb/CLB-16-a-swing-onto-a-balcony-takes-the-climber-off-the-rope` | `sp-cba` | Swung at 3.5 m/s, past the feet's brake on the face, onto a balcony from a placed long rope, `p1` stands on it, `OFF`, the hold over; the server has the rope free and its anchor, length and bottom as before; walked 1.5 m/s along the balcony past the length it had above the hip, `p1` stays `OFF` and the rope free. |
| `backend/climb/GUN-07-with-ace-fatigue-the-motor-takes-no-reserve` | `sp-cba-ace` | With ACE's fatigue on, climbing up by motor goes at `agh_speedMotor` and takes no ACE reserve. |
| `backend/climb/CLB-16-stand-height` | `sp-cba` | The top of `B_Soldier_F` standing is within 0.15 m under 1.9 m, the room a stand up needs. |
| `backend/throw/ROPE-11-the-loose-rope-is-the-game-s-rope` | `sp-cba` | Logged in each frame: a short hook thrown onto open ground, a short gun hook fired low into the face, a long hook thrown onto `Land_Cargo_HQ_V1_F`'s roof and a long hook thrown to catch at a lip. In flight the loose rope is the game's rope of the hook's length, made by `p1`'s machine, there from the first frame, its end within 0.3 m of the drawn hook and never ahead of the hook along its travel, and the mean frame no more than 2.0 ms over the frames before (PERF-02). After a miss its end is at the missed hook's eye within 0.3 m, the free end on the ground, the handler gone (PERF-01), on the roof the hook on the roof; taken with the game's Take the hook takes the rope and its end with it (THR-03); the catch removes the loose rope once. |
| `backend/rope/AUTH-07-every-remote-call-is-a-whitelisted-function` | `sp-cba` | Read from the game's config and from the mod's script files as the game loaded them: every server function of section 6.5 is whitelisted for the server alone with no join entry, every server-to-client function for clients alone, no other function of the mod is listed, and every `remoteExec` and `remoteExecCall` in the mod's functions and init scripts names a listed function or none, so the mod remote-executes no command of the game (AUTH-07, MP-05). |
| `backend/throw/THR-03-a-taken-hook-is-hidden-on-every-machine-through-the-server` | `dedicated-hc-cba` | `p1` takes a missed hook with the game's Take, which asks the server through `agh_fnc_srvTaken`; the server and the headless client log it each frame and never show it upright (THR-03, MP-05). |
| `backend/climb/CLB-10-a-climber-stays-on-through-a-stalling-server-and-long-frames` | `dedicated-hc-cba`, `dedicated-hc-cba-ace` | `p1` climbs up 3 m and down 3 m while the server holds a frame 0.3 s in every second, while `p1`'s own game does, and while both do: `p1` is on the rope in every frame and the server holds it as the holder throughout (CLB-10, US-048 criterion 2). A stall is held to 0.3 s a second, as the health watch ends a check under 10 frames a second. |
| `backend/perf/PERF-05-twenty-ropes-and-two-climbers-keep-the-frame-rate` | `dedicated-two-cba`, `dedicated-two-cba-ace` | Three stacks side by side; the server's, `p1`'s and `p2`'s frame rates over 30 s with no rope, with 20 long ropes up, `p1`'s and `p2`'s placed ropes and 18 the server puts up along the lips, the grapple gun's among them, while `p1` and `p2` climb up and down theirs between 3 m and 8 m, and with no rope again; each machine's rate with the ropes within 15 % of the mean of its two without (PERF-05), and with the 20 ropes up and nobody on them no held-rope handler on the clients and no more CBA per-frame handlers on the server (PERF-01). |
| `backend/rope/ROPE-03-edge-rays-look-past-drawn-ropes-and-hooks` | `sp-cba` | Ten drawn rope segments and the two bare hooks on one line down to open ground: `agh_fnc_edgeRay` down it finds the terrain (M17-005). |
| `backend/rope/ROPE-03-a-dedicated-server-s-edge-rays-look-past-a-loose-rope` | `dedicated-hc-cba` | On the dedicated server, a loose rope's end with the game's rope of 10 m falls onto open ground: `agh_fnc_edgeRay` down through each of its segments finds the ground under it (M06-002). |
| `backend/throw/ROPE-11-another-player-draws-the-hook-at-its-rope-s-end` | `dedicated-two-cba` | `p1` throws a short hook onto open ground and fires the gun's short hook low into the face; in every frame `p2` shows its bare hook in flight, the end of its rope is within 0.3 m of it, and the hook shows for most of the flight; `p2` has the missed hook with one rope tied within 0.3 m of its eye (M06-001). |
| `backend/rope/MP-01-the-server-s-rope-runs-through-the-hip-it-sees` | `sp-cba`, `dedicated-hc-cba` | `p1` walks the wall to the right with 6 m of rope above the hip: the server's `[anchor] call agh_fnc_ropePose` runs through the hip of `agh_fnc_ropeHands`, `p1`'s drawn rope lies within 1 m of it, and `[anchor, []]` still hangs straight from the lip (M06-003). |
| `backend/gun/US-013-the-shot-is-quiet` | singleplayer | The shot's sound set and its 50 m, no muzzle device, `audibleFire` below a suppressed 6.5 mm shot's, no harm; a rifleman 30 m behind a miss not alerted. |
| `backend/spk/SPK-08-swing`, `-step-off`, `-house`, `-watcher` | `sp-cba`; `dedicated-hc-cba` for the watcher | SPK-08 (`docs/milestones/m02.md`). |
| `backend/start/G5-start` | `dedicated-hc-*` | G5, below. |
| `backend/start/G5-log-rule` | `dedicated-hc-cba` | G5's log rule, below. |
| `backend/start/G3-failure-caught` | `dedicated-hc-cba` | Fails on purpose, below. |
| `backend/g7/ROPE-05-rope-seen-far`, `backend/g7/CTL-02-let-go-in-the-scroll-menu` | `sp-cba` | The hand overs of M00's G7, below. |
| `backend/g7/US-001-throw-at-edges-and-misses` | `sp-cba` | The hand over of M01's G7 (`docs/milestones/m01.md`). |
| `backend/g7/CLB-14-climb-and-swing`, `backend/g7/US-005-descend-short-rope-and-shot` | `sp-cba` | The hand overs of M02's G7 (`docs/milestones/m02.md`). |
| `backend/g7/US-019-refusal-hints`, `backend/g7/US-050-a-broken-ropes-hook`; `backend/g7/US-053-actions-after-respawn`, `backend/g7/US-029-crash-while-holding`; `backend/g7/US-057-watch-a-climber`; `backend/g7/US-057-watch-a-climber-after-joining-late` | `sp-cba`; `dedicated-hc-cba`; `dedicated-two-cba`; `dedicated-late-cba` | The hand overs of M03's G7 (`docs/milestones/m03.md`); the user's looks in the last two are carried to M06 (DEF-07). |
| `backend/g7/US-076-hooks-thrown-and-fired-with-their-rope`, `backend/g7/US-003-the-motor-and-the-balcony` | `sp-cba` | The hand overs of M17's G7 (`docs/milestones/m17.md`). |
| `backend/climb/US-008-1-get-on-holding-the-weapon`, `-2-switch-turn-aim-fire-reload`, `-3-leave-holding-the-last-weapon` | `sp-*` | US-008: the weapon kept on getting on, up at rest and climbing; the switch through the mod's switch state, the climber hanging from nothing, the turn and the game's own turn of the unit about the rope, all the way round against the face, the sights, a round fired and a reload; crouched after a climb over and standing after the ground or a let go, holding the weapon last held. |
| `backend/climb/US-008-2-get-on-while-a-weapon-switch-plays` | `sp-*` | On the top with the P07 up `p1` switches to the MX and gets on at the top while the game's switch still plays in the gesture layer: on the rope the gesture is ended and the MX fires holding still and climbing down (finding M05-003). |
| `backend/climb/CLB-08-the-room-fits-the-crouch` | `sp-*` | The crouch a climb over ends in, with each weapon and none, measured by its hit and fire geometry against the room's settings: its top within the height, its reach behind its feet within the 0.35 of the depth the end point lies from the lip, its reach ahead within the rest, and its width within the room's. |
| `backend/anims/PLAT-04-own-states` | `sp-*`, `dedicated-hc-cba` | Every rope state the mod's own, each pace of the climbs among them, its file there, nothing of the game's leading in; each plays and every machine sees it; an AI soldier walks past a rope in the game's states. |
| `backend/anims/CLB-01-the-slide-and-the-motor-hold-the-legs-round-the-rope` | `sp-cba` | On the motor `p1` plays `agh_rope_motor`, sliding with the rifle `agh_rope_slide_rfl`: in both the body is not drawn out from the rope, both feet are within 0.45 m of the rope below the hip and more than 0.2 m off the face; holding still between, the feet are back within 0.15 m of the face. |
| `backend/anims/CLB-01-the-climb-plays-at-its-pace` | `sp-*` | Carrying nothing, `p1` climbs up and down at 0.15, 0.3, 0.6 and 1.2 m/s: each in a climbing state of that way whose loops a second times 0.6 m lie within a quarter of the speed it climbs at; at the default 0.6 m/s up, `agh_rope_up_100`. |
| `backend/anims/CLB-09-the-weapon-is-used-while-climbing` | `sp-cba` | Climbing up, climbing down, sliding and walking the wall, the rifle stays within 0.3 m of the right hand and fires; with the sidearm in hand that fires and the rifle stays slung within 0.6 m of the chest; a switch made while climbing plays its switch state and the climb goes on. |
| `backend/items/ITM-03-own-models-and-pictures` | `sp-*`, `dedicated-hc-cba` | Every item's model and picture the mod's own and there on every machine, the gun hooks among them; the four hooks each with a name and picture of their own; the hook and the gun load at their size; a missed hook shows on every machine; the gun in hand. |
| `backend/g7/US-008-weapons-on-the-rope`, `backend/g7/CLB-03-a-climber-seen-and-the-models` | `sp-cba` | The hand overs of M05's G7 (`docs/milestones/m05.md`). |
| `backend/g7/FB-02-catch-and-miss-heard-by-a-second-player`, `backend/g7/MP-06-watch-a-swing-a-walk-and-a-push-off`, `backend/g7/US-031-a-placer-s-crash-leaves-the-rope-for-another-player`, `backend/g7/SIG-01-the-gun-s-shot-heard-by-a-second-player`, `backend/g7/PLAT-04-watch-every-rope-state-from-a-second-seat`, `backend/g7/CLB-03-watch-a-turned-climber-walk-and-turn`, `backend/g7/US-076-watch-hooks-fly-from-a-second-seat`, `backend/g7/CLB-15-watch-a-step-off-onto-a-balcony`, `backend/g7/GUN-07-watch-a-motor-climb`; `backend/g7/US-076-a-late-joiner-sees-missed-hooks-with-their-ropes` | `dedicated-two-cba`; `dedicated-late-cba` | The hand overs of the looks with a second player DEF-07 carries to M06's G7, from `p2`'s seat (`plan/deferred/07-multi-player-setups-on-another-machine.md`, "Current behaviour"). The server's loop in several takes each rope down 8 s after it went up (`g7RopesDown` of `tests/_lib/backend_rope.sqf`); how each scene holds its situation is under "The in-game checks of G7", below. The user skipped the two looks by ear, `FB-02` and `SIG-01`, as Shakedown 0.2.1 starts every game client with `-noSound`. |

### The check that fails on purpose

`backend/start/G3-failure-caught` raises a script error on `p1`, a game client, while the body runs on the server, and must end `fail` / `script-error` naming `p1`: it shows that a failure on a machine other than the lead reaches the result, which G3 and G4 rely on. It carries no area tag and no gate's tag, so no gate selects it; it runs alone and the round reads its outcome:

```
shakedown run --setup dedicated-hc-cba backend/start/G3-failure-caught
```

### The in-game checks of G7

Each `G7` check builds its situation, waits until what the user is to judge is there, and hands `p1`'s window to the user with the list of what to look for (`spec/07-tech-stack.md`, section 6.7, "In-game checks (G7)"). They carry the tags `G7` and `G7-mNN` alone, no `backend`, area, milestone or ID tag, which G2 holds (`docs/building.md`, "The name check"), so no selection but `--tag G7`, `--tag G7-mNN` or their ids starts a hand over, and each runs alone with the user at the machine; Ctrl+Shift+H in `p1`'s window hides the list and shows it again; the session then stays up until the round stops it:

```
shakedown run --setup sp-cba backend/g7/ROPE-05-rope-seen-far
shakedown run --setup sp-cba backend/g7/CTL-02-let-go-in-the-scroll-menu
shakedown run --setup sp-cba backend/g7/US-001-throw-at-edges-and-misses
shakedown run --setup sp-cba backend/g7/CLB-14-climb-and-swing
shakedown run --setup sp-cba backend/g7/US-005-descend-short-rope-and-shot
shakedown run --setup sp-cba backend/g7/US-019-refusal-hints
shakedown run --setup sp-cba backend/g7/US-050-a-broken-ropes-hook
shakedown run --setup sp-cba backend/g7/US-008-weapons-on-the-rope
shakedown run --setup sp-cba backend/g7/CLB-03-a-climber-seen-and-the-models
shakedown run --setup sp-cba backend/g7/US-076-hooks-thrown-and-fired-with-their-rope
shakedown run --setup sp-cba backend/g7/US-003-the-motor-and-the-balcony
shakedown session stop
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

**The performance run** (PERF-01, PERF-02, PERF-04 to PERF-06, US-065) is these checks, each in its own `shakedown run --setup`: `backend/perf/PERF-05-twenty-ropes-and-two-climbers-keep-the-frame-rate` in `dedicated-two-cba`, the frame rate of the server and both clients with 20 ropes up and two climbing against the same mission without ropes, read before and after, and no per-frame handler for ropes nobody is on (PERF-05, PERF-01); `backend/throw/ROPE-03-edge-finder-targets` in `dedicated-hc-cba`, the mean cost of a landing decision and a placement on a dedicated server (PERF-06); `backend/gun/PERF-01-ropes-and-hooks-at-rest-cost-no-frame` and `backend/throw/ROPE-11-the-loose-rope-is-the-game-s-rope` in `sp-cba`, ropes and loose ropes at rest and a hook in flight under 2.0 ms a frame (PERF-01, PERF-02); `backend/rope/PR-12-late-joiner` in `dedicated-late-cba`, each rope one join entry (PERF-04); and `backend/rope/AUTH-02-headless-client` in `dedicated-hc-cba`, a headless client that runs no player code (PLAT-05). The server and the clients share the machine's threads, so the run holds the frame rate with ropes against the mission without them on the same machine, and its absolute frame rates say nothing of a server of its own.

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

Without the rule, the first grep alone, the engine's line on `server` fails G5 as it does in every dedicated start. Shakedown 0.2.5 gives a check no way to read a machine's log, so the verdict is the round's reading of the two greps, not the check's outcome; the check itself passes once it has written its lines.

## Agent tools

`.mcp.json` at the root declares `shakedown mcp` as the server `shakedown`. A Claude Code session started at the root has every tool as `mcp__shakedown__<tool>`; the server finds the project from the folder it starts in. All 17 tools answered on 2026-12-08: `status`, `session_start`, `session_stop`, `list_checks`, `run_start`, `run_status`, `run_result`, `run_stop`, `reset`, `reload`, `exec`, `wait_until`, `expect`, `inspect`, `logs`, `errors` and `guide`.
