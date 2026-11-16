# Acceptance suite

The test developer's checks of arma-grappling-hook, written from the contract: `docs/`, `spec/07-tech-stack.md`, section 6, the requirements and stories in `spec/`, and the milestones in `plan/`. A check drives the built mod through `harness/run.ps1` and asserts only on what the contract names. Gate G6 is this suite.

The M00 checks also run as Shakedown checks, from `shakedown/`, one command per setup: `acceptance/docs/shakedown-suite.md`.

## Running it

From the repository root, in a PowerShell started with `powershell -ExecutionPolicy Bypass`, with Steam running and logged in:

```powershell
.\acceptance\run.ps1 -Milestone m00                                   # each check in the setups its promise needs
.\acceptance\run.ps1 -Milestone m00 -Quick                            # the quick runs: singleplayer, CBA
.\acceptance\run.ps1 -Milestone m00 -Full                             # every check in every setup, before a milestone closes
.\acceptance\run.ps1 -Finding acceptance\findings\m00\002-<name>.md   # only the checks the finding names
.\acceptance\run.ps1 -Milestone m00 -Checks US-009-1,CTL-01-hold      # only these checks
.\acceptance\run.ps1 -Milestone m00 -Checks US-009-2#5                # one case of a check: the let go 5 m up
.\acceptance\run.ps1 -Milestone m00 -Checks US-009-2@sp-cba           # one check in one run
.\acceptance\run.ps1 -Milestone m00 -List                             # what would run; nothing starts
```

| Parameter | Meaning |
|---|---|
| `-Milestone mNN` | The milestone whose suite file, `acceptance/suite/mNN.psd1`, says which missions hold which checks and cases, and which runs need which checks. |
| `-Finding <file>` | Runs the checks in the finding's `checks:` list, in the milestone of its `milestone:` key. |
| `-Checks a,b` | Runs only these checks, each in the runs its setup rule gives it. `<check>#<case>` runs one case; `<check>@<run>` runs a check in that run, even one its setup rule leaves out. |
| `-Runs a,b` | Runs only these runs of the suite file. |
| `-Quick` | Only the runs the suite file lists as quick, with their checks. For M00 that is `sp-cba`, every check but the ACE runs and the multiplayer one, in one game start: about 2 minutes. A fix round runs it first. |
| `-Full` | Every check of every mission, in every run, whatever its setup rule. The whole-suite run before a milestone closes. |
| `-NoBuild` | Uses the last build in `.hemttout\build`. Without it, the first run builds the mod and the others reuse that build. |
| `-List` | Prints each run, mission and the checks and cases it would run, and starts nothing. |

A run counts only while the test machine's remote stream (Shadow) is connected for its whole length. While the stream is cut, the game drops to about 19 frames a second and its clock, `time`, stands still, so nothing falls, the game's own fall included (finding M00-002). A `US-009-1` line with `gameSecondsWaited=0.000` after about 10 s of real time shows that, and the run is started again with the stream connected.

All the missions of a run go to one game start (`harness/run.ps1 -Mission a,b,...`). Each mission is a temporary copy: the shared files of `missions/common/`, then the mission's own, then `acc_checks.sqf` with the filter, `acc_only = [...]`. A mission runs only the steps the named checks and cases need, and logs only their lines. The runner prints one row per check and run, `PASS`, `FAIL`, `MISSING` (no line logged) or `MISSING <machine>` (a machine of `MultiplayerMachines` logged none), one verdict row per mission with its seconds, and each run's seconds. It then prints the path of each mission's `result.txt` and the suite's seconds, and exits 0 only when every row passed. Every run stops every process it started, as the harness does, and the runner deletes its temporary copies.

## Which setup each check needs

The rule of 2026-11-03 (`coordinator.md`): a check runs in singleplayer unless its promise needs more than one machine, and with ACE only when its promise concerns ACE. `-Full` runs everything everywhere, before a milestone closes.

| Check | Runs | Why |
|---|---|---|
| `CTL-01-keys`, `CTL-01-defaults`, `CTL-01-hold` | `sp-cba` | A keybind and what it does act on the player's own machine. CTL-01 names no ACE behaviour. |
| `US-009-1` | `sp-cba` | Letting go drops the player on the player's own machine (PR-09 step 2). Nothing in "at once" concerns another machine or ACE. |
| `US-009-1-freed` | `dedicated-cba`, cases `top`, `down`, `up`; `sp-cba` for the local part | That the rope reads free on every other machine, the late joiner included, needs a server, other players and a late client (PR-09 step 3, PR-12). One let go of each kind is enough; heights add nothing to it. |
| `CLB-02-velocity` | `sp-cba` | The velocity is the climber's own machine's. |
| `MP-01-drawn` | `dedicated-cba`, cases `top`, `down`, `up` | That every machine draws the rope as the server's needs a server, other players and a late client. Its promise names no ACE behaviour. |
| `US-009-2`, `US-064-1`, `US-064-2` | `sp-cba`, `sp-cba-ace` | The fall damage is the game's, and with ACE the game's is ACE's medical (CLB-02, finding M00-001), so the promise concerns ACE. The damage is dealt on the unit's own machine, so one machine is enough. |

| Run | Harness setup | Missions in its game start |
|---|---|---|
| `sp-cba` | `-Setup sp -Mods cba` | `m00-keys`, `m00-let-go`, `m00-falls` |
| `sp-cba-ace` | `-Setup sp -Mods cba,ace` | `m00-falls` |
| `dedicated-cba` | `-Setup dedicated -Clients 2 -LateClients 1 -HeadlessClients 1 -Mods cba` | `m00-let-go` (`US-009-1-freed`, `MP-01-drawn`) |
| `dedicated-cba-ace` | the same with `-Mods cba,ace` | none but with `-Full` |

### M01

| Check | Runs | Why |
|---|---|---|
| `THR-01`, `US-001-1`, `US-001-3`, `US-001-4`, `US-025-1`, `US-025-2`, `FB-01`, `FB-02`, `ROPE-02` | `sp-cba` | A throw and what it leaves are decided by the server and shown on each machine alike; one machine that is both shows them. None of these names ACE: ACE's throw and its pick-up are M10's. |
| `US-001-2` | `sp-cba`; `dedicated-cba` | "In the same place for every player" needs other players and a late joiner. |
| `US-025-3`, `US-025-3-spk03` | `sp-cba`, `dedicated-cba` | The criterion itself names singleplayer and a dedicated server. |
| `US-061-1` to `US-061-4`, `AUTH-03-malformed`, `AUTH-03-logged` | `dedicated-cba` | The server's authority over a client's report needs a server apart from the client. |

| Run | Harness setup | Missions in its game start |
|---|---|---|
| `sp-cba` | `-Setup sp -Mods cba` | `m01-throws`, `m01-reach` |
| `sp-cba-ace` | `-Setup sp -Mods cba,ace` | none but with `-Full` |
| `dedicated-cba` | `-Setup dedicated -Clients 2 -LateClients 1 -HeadlessClients 1 -Mods cba` | `m01-throws` (`US-001-2`, `US-025-3`, `US-025-3-spk03`), `m01-forged` |
| `dedicated-cba-ace` | the same with `-Mods cba,ace` | none but with `-Full` |

`US-025-3-spk03` is US-025 criterion 3 on the catch targets SPK-03 left failing in part (the flat roof, the tower platform and the rock cliff, `docs/milestones/m01.md`), kept apart from `US-025-3` on the targets it passed, as M01 is built on those by the user's word until the user answers SPK-03.

## Cases

A case is one height or one way of letting go, so a fix round can run one again alone: `-Checks US-009-1#5`, `-Checks US-009-2#5,US-064-1#5`. A check with no case runs all of its cases.

| Mission | Cases | Checks |
|---|---|---|
| `m00-keys` | `key`: the let go key at `HOLDING` | `CTL-01-keys`, `CTL-01-defaults` (no case), `CTL-01-hold`, `US-009-1`, `US-009-1-freed` |
| `m00-let-go` | `top` (at `AT_TOP`), `down` (while `CLIMBING_DOWN`), `up` (while `CLIMBING_UP`) | `US-009-1`, `US-009-1-freed`, `MP-01-drawn`, `CLB-02-velocity` (`down`, `up`) |
| `m00-falls` | `2`, `3`, `5`, `8`, `10`, `15`: holding that many metres up; `8x10`: ten let gos 8 m up in place of the five heights, run only when a filter names it (finding M00-004) | `US-009-1`, `US-009-1-freed`, `US-009-2` (2 to 10, `8x10`), `US-064-1` (3 to 10, `8x10`), `US-064-2` (15) |

In `m01-throws` a case is a target, so `-Checks US-025-3#milwall` throws at the military wall alone, and `-Checks US-025-1#ground` makes only the throw on open ground that every run starts with. The catch targets SPK-03 passed: `container20`, `container40` (`Land_Cargo20_military_green_F`, `Land_Cargo40_military_green_F`), `cncwall`, `milwall` (`Land_CncWall4_F`, `Land_Mil_WallBig_4m_F`), and `house02` (the balconies and roof of `Land_i_House_Big_02_V1_F`; the suite's lip finder finds no lip on `Land_i_House_Big_01_V1_F` or `Land_i_Stone_HouseBig_V1_F`, `docs/m01-missions.md`). The catch targets it left failing in part: `shop`, `hq` (the flat roofs `Land_i_Shop_01_V1_F`, `Land_Cargo_HQ_V1_F`), `patrol`, `cargotower` (the tower platforms `Land_Cargo_Patrol_V1_F`, `Land_Cargo_Tower_V1_F`), `rockwall`, `monolith` (`Land_BluntRock_wallH`, `Land_SharpRock_monolith`). The miss targets: `ground`, `face` (a face of `Land_Mil_WallBig_4m_F` 3 m below its top), `slope` (`Land_VR_Slope_01_F`), `pitched` (the roof of `Land_i_House_Small_01_V1_F`), `mrap`, `truck`, `person`, `ficus`, `pine` (trees), `bushficus`, `nerium` (bushes), `wiredfence`, `wirefence`. `m01-reach` and `m01-forged` have no cases.

## Time

The M01 missions build their own targets and need no rope of M00. A throw takes about 5 s, as the game throws nothing for some seconds after the thrower is moved or throws the same muzzle, so `m01-throws` spends most of its time throwing (`docs/m01-missions.md`); a filter to one target makes the throw on open ground that every run starts with and that target's throws.

Each M00 mission places its own rope on the castle tower, so a mission does not depend on another and one can run alone. `m00-let-go` sets the climb speeds to their highest, 2 m/s, in its `cba_settings.sqf`, so its climber reaches 12 m in two seconds. No check of it is about a climb speed: a let go while climbing keeps a larger velocity, which `CLB-02-velocity` and `US-009-1` measure against free fall from that velocity. `m00-falls` keeps the default speeds, since its let gos start from the hold a player meets, and it saves the travel instead: it gets on from below and climbs up for 2, 3 and 5 m, and from the top and climbs down for 8, 10 and 15 m, the shorter climb each time. `m00-keys` keeps the default speeds. A let go that is not about damage does not wait for the player to land, but the last one of a mission does, before damage counts again.

The suite's time before and after this shape is in `coverage/m00.md`, "Time".

## Layout

| Path | Holds |
|---|---|
| `run.ps1` | The runner above. |
| `suite/mNN.psd1` | A milestone's missions with their checks and cases, its runs with the checks each needs, `MultiplayerMachines`, `LogChecks` (checks the runner judges from the log) and the quick runs. |
| `missions/common/` | What every mission shares: `initServer.sqf`, `initPlayerLocal.sqf`, `acc_lib.sqf` (helpers, the filter), `acc_watcher.sqf` (the other players' view), `acc_base.inc.sqf` (the climber and the keybinds) and `acc_rope.inc.sqf` (the tower, the hook and the helpers on the rope), which a mission's `acc_climber.sqf` includes; and for M01 `acc_throw.sqf` (the server's record of decisions and sounds, the lip finder, the throw's model, one throw, the rope a catch left, the same rope on every machine). An M01 mission brings its own `initServer.sqf` and `initPlayerLocal.sqf`. |
| `missions/<name>/mission/` | One mission's `acc_climber.sqf` (M00) or `acc_thrower.sqf` (M01), and its `description.ext` and `cba_settings.sqf` where it has its own. |
| `findings/mNN/` | The findings, one `Finding` concept per file. |
| `coverage/mNN.md` | The last full run of each milestone. |
| `docs/` | How the harness of this suite works and what it learned. |
| `shakedown/` | The M00 checks as Shakedown checks: `shakedown.toml` with the setups `sp-cba`, `sp-cba-ace` and `dedicated-cba` (with the late client `p3`), one SQF file per check in `tests/`, and the rope kit they share in `tests/_lib/` (`docs/shakedown-suite.md`). |

## Checks

A check is named by the ID it holds the mod to: a story's criterion (`US-009-1`), or a requirement (`CLB-02-velocity`, `CTL-01-defaults`). It logs `AGH_CHECK|<check>|PASS|<detail>` or `AGH_CHECK|<check>|FAIL|<detail>`, one line per case it tries, with the machine it ran on.

| Check | Holds | Missions |
|---|---|---|
| `CTL-01-keys` | CTL-01: `agh_climbUp`, `agh_climbDown` and `agh_letGo` are CBA keybinds under `Grappling hooks`, so a player can rebind them in the addon controls. | `m00-keys` |
| `CTL-01-defaults` | CTL-01: climb up defaults to a move-forward key and climb down to a move-back key; let go is not V, Shift+V, Alt+V or Shift+X and has no binding in the game's default key mapping. | `m00-keys` |
| `CTL-01-hold` | CTL-01: on a rope, climb down and climb up act while held and hold still on release, and let go drops the player; off a rope, each key passes through to the game. The keys' handlers are called, as the engine calls them on a press. | `m00-keys` |
| `US-009-1` | US-009 criterion 1: letting go with the key, at the top, while climbing down, while climbing up and while holding at 2 m to 15 m drops the player at once: off the rope within two frames (or 0.1 s), and 5 cm lower within 0.2 s of when a free fall from the velocity the player had would be (0.3 s from rest), both in game time. Each line also logs the real time, the frame rate and the engine's view of the unit after the wait. | all three |
| `US-009-1-freed` | US-009 criterion 1, PR-09 step 3: after each let go the rope is free on the climber's machine and on every other machine with a player, the late joiner included: `agh_holder` and `agh_onRope` are `objNull`, and each machine had one `agh_holderChanged` to the climber and one to `objNull` per let go. | all three |
| `US-009-2` | US-009 criterion 2: a let go 2 m up does no damage; from 3 m, 5 m, 8 m and 10 m the damage and the leg damage are the game's own fall from the same point, the same unit at rest there, within 0.05, and both falls landed. With ACE, whose falls are random, the let go's leg damage matches one of up to ten of the game's falls from that point, or lies within what they did: no more than the worst, and no wound only if one of them did none. | `m00-falls` |
| `US-064-1` | US-064 criterion 1: from 3 m, 5 m, 8 m and 10 m, the leg damage is the game's own fall from the same point, within 0.05 (with ACE, as in `US-009-2`). | `m00-falls` |
| `US-064-2` | US-064 criterion 2 and CLB-02: a let go 15 m up does what the game's own fall from that point does, and both land. Without ACE: alive or dead alike, damage and leg damage within 0.05. With ACE, whose 15 m falls end healthy, incapacitated or dead at random, the let go's leg damage is held to up to ten of the game's falls from that point as in `US-009-2`; the end states are logged. | `m00-falls` |
| `CLB-02-velocity` | CLB-02: a let go while climbing down or up keeps the velocity the player had: the first frame off the rope is within 0.35 m/s of that velocity under gravity. | `m00-let-go` |
| `MP-01-drawn` | MP-01, PR-05 step 4, PR-07 step 5: every machine with a player, the late joiner included, draws the rope as the server's rope (`agh_fnc_ropePose` through `agh_fnc_ropeHands` on the server, `spec/07-tech-stack.md`, section 6.5). Each machine's `agh_ropeDrawn` has every point within 1 m of the server's rope and the server's rope every point within 1 m of it; it hangs the same way: its top within 1 m of the anchor, every point more than 0.5 m above the ground within 1 m across of the line straight down from its top, and its lowest point on the ground; and no point lies within 100 m of the map origin. Sampled with the rope free once the late joiner is in, held at `AT_TOP` and 12 m up, while climbing down and up at 2 m/s, and freed after each let go. A still rope may take 3 s to agree; a moving one is compared once, when the server's rope arrives. | `m00-let-go` |

### M01

Each throw is made with the game's own throw (`forceWeaponFire`) by a thrower who stands where the throw's arc reaches the point aimed at (`docs/m01-missions.md`). A throw at a catch target is judged only where its first contact lies within 0.5 m of the point aimed at; a throw at a miss target is judged wherever it lands. Every catch and every miss is also held to the checks of what it leaves.

| Check | Holds | Missions |
|---|---|---|
| `THR-01` | THR-01: the hooks are muzzles of the game's `Throw` and the game's throwable selection has them; a throw leaves the hand at the speed its reach settings give (within 1%: `sqrt(g H)` below 45°), at the defaults (15 m, 8 m) and set to 25 m and 10 m, and flies with no air friction: the speed across the ground stays within 0.5%, the fall's acceleration within 3% of 9.81 m/s², and on flat ground it lands within 0.3 m of where such an arc does. Speed and climb at the hand are taken from the flight, after every fired handler has run. | `m01-throws` (case `default`), `m01-reach` (`tuned`) |
| `US-001-1` | US-001 criterion 1, FB-01, ROPE-01: a hook thrown at a flat roof's lip (`shop`, `hq`) catches, and within 1 s of the hook's first contact this machine draws the rope from the lip straight down the face to the ground (as `FB-01`). | `m01-throws` |
| `US-001-2` | US-001 criterion 2, ROPE-01: after every catch the coil, the drawn points on the ground, lies on the thrower's side of the rope's line; nothing is attached to the thrower, the anchor is attached to nothing, the rope has no holder, and its drawn points do not move when the thrower walks 10 m off. On a dedicated server every machine with a player, the late joiner included, draws each rope within 1 m of the server's rope both ways (`agh_fnc_ropePose` through `agh_fnc_ropeHands`). | `m01-throws` |
| `US-001-3` | US-001 criterion 3, FB-02: each catch plays one sound, `agh_snd_catch`, within 1 m of the anchor (the server's `agh_soundPlayed`), and the sound's distance in `CfgSounds` is about 50 m (40 m to 60 m). That players hear it is G7's. | `m01-throws` |
| `US-001-4` | US-001 criterion 4: each throw takes one hook of the item from the inventory; a catch raises `agh_ropeCount` by one and raises one `agh_ropeUp`, a miss neither. | `m01-throws` |
| `US-025-1` | US-025 criterion 1, ROPE-03: a hook thrown at a flat wall face, open ground, a slope, a vehicle, a person, a tree, a bush or a wire fence is decided a miss and puts no rope up. One summary line per target needs at least one throw. | `m01-throws` |
| `US-025-2` | US-025 criterion 2, FB-01, THR-03: after each miss an `agh_hook_holder` holds the item, falls from where the hook touched and comes to rest on what lies below; where that is the ground the thrower takes it back with the game's "Take" and has the hook again, and the empty holder goes. | `m01-throws` |
| `US-025-3` | US-025 criterion 3, THR-02, ROPE-03: a hook thrown at a lip of a container, a wall top, a balcony or a roof of the targets SPK-03 passed, arriving straight on, 45° either way, onto the top or onto the face just below the lip, catches every time. One summary line per target needs at least one landing on the point aimed at. | `m01-throws` |
| `US-025-3-spk03` | As `US-025-3`, on the flat roofs, tower platforms and rock cliffs SPK-03 left failing in part. | `m01-throws` |
| `FB-01` | FB-01, ROPE-01: after every catch, this machine draws the rope within 1 s of the hook's first contact, from the anchor on the lip (within 0.6 m across, and up to the catch height over a railing), facing out over the drop, every point more than 0.5 m above the ground within 1 m across of the line straight down from the top, its lowest point on the ground, none near the map origin; after every miss, as in `US-025-2`, the missed hook falls and lies. | `m01-throws` |
| `FB-02` | FB-02: the catch and the miss sounds name two different sound files; each decision plays exactly one sound, the catch's within 1 m of the anchor, the miss's within 0.5 m of the hook's first contact. | `m01-throws` |
| `ROPE-02` | ROPE-02: a catch's rope has its item's length (`agh_length` 15 m or 30 m, `agh_item` the item, `agh_source` `thrown`); a long hook whose first contact lies 15 m to 30 m from where it left the hand catches, a short one thrown the same way is a miss with the reason `outOfReach`, and a short one within 15 m catches. | `m01-throws`, `m01-reach` (`far`) |
| `US-061-1` | US-061 criterion 1, PR-04 step 1.2: during a real throw the client reports a landing on a lip 31 m from its origin; the server decides a miss with the reason `outOfReach`, puts no rope up, and decides nothing else for that throw. | `m01-forged` |
| `US-061-2` | US-061 criterion 2: during a real throw the client reports an origin 8 m from where it stands, with a lip within 15 m of it; no rope goes up and nothing catches. | `m01-forged` |
| `US-061-3` | US-061 criterion 3: during a real throw the client reports a top where a wall's face is, 2.5 m below its top, and one in mid-air; no rope goes up and nothing catches. | `m01-forged` |
| `US-061-4` | US-061 criterion 4: a report with no throw, a report naming a long hook while a short one flies, and a real catch's report sent again each leave no rope, no missed hook and no decision of their own within 4 s. | `m01-forged` |
| `AUTH-03-malformed` | AUTH-03: reports with too few arguments, an origin that is not numbers, a touched point that is not finite, a normal of two numbers, an item that is not a hook, no unit, and on a dedicated server another player's unit, are dropped: no decision, no rope, no missed hook, and no script error on any machine. | `m01-forged` |
| `AUTH-03-logged` | AUTH-03, "logged once": the server's log has exactly one `AGH|refused|agh_fnc_srvLanding|` line for each report the mission sends that the server must drop, the mission's count in `AGH_INFO|AUTH-03-expected|<n>`. Judged by the runner (`LogChecks` in `suite/m01.psd1`). | `m01-forged` |
