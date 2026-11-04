# M01 thrown hook

The backend test of M01 (`plan/milestones/m01.md`): hooks thrown with the game's own throw onto edges and onto what is not an edge, and forged landings, through the mod's own functions, in singleplayer and on a dedicated server with two clients, a headless client and a late joiner. `docs/thrown-hook.md` says how a throw is found and decided.

## What the mission does

The server builds, on VR with simulation off, a stack of two containers `Land_Cargo20_military_green_F` 40 m north of the players, a single container 70 m north, a wall `Land_CncWall4_F`, a car `B_MRAP_01_F`, a soldier `B_Soldier_F`, a wire fence `Land_New_WiredFence_5m_F` and a tree (the model `t_ficusb1s_f` as a simple object). These are the passing targets of SPK-03 (`docs/milestones/m01.md`). The thrower is `p1`. Each throw is the game's throw (`forceWeaponFire` with the hook's muzzle, retried up to four times, as a throw sometimes does not leave the hand); a script cannot aim, so a frame after the hook leaves the hand the test puts it back where it left the hand and gives it the velocity that brings it onto the target at a set angle. Every check writes `AGH_CHECK|<id>|PASS|FAIL|<detail>`.

1. `scene`, `FB-02-files`: the targets stand where the test measures them, and the catch and miss sounds are two different files that exist.
2. Catches, US-001 and US-025 criterion 3: onto the stack's top 1 m behind its south lip, descending at 45° (`top`); level onto its north face 0.3 m below the lip (`face`); onto the wall's top (`wall`); and the long hook onto the stack's east lip from 20.5 m (`far-long`). For each, `decided-<case>`: one `agh_decided` with `catch`; `US-001-1-<case>`: one new anchor within 0.5 m of the lip, source `thrown`, the thrown item, and the rope drawn on the thrower's machine within 1 s of the hook's contact; `US-001-2-<case>`: the rope faces the thrower, its bottom is on the ground, its coil lies out from the face, and nothing is attached; `US-001-3-<case>`: exactly one sound, `agh_snd_catch`, at the anchor; `US-001-4-<case>`: one hook fewer in the inventory, the rope count one higher, and no missed hook.
3. Misses, US-025 criteria 1 and 2 and US-016 criteria 1 and 2: the single container's face 1 m up (`wallface`), the car's roof, the soldier, the fence, the tree, open ground thrown as the game throws it (`ground`), and the short hook onto the stack's east lip from 20.5 m (`far-short`, reason `outOfReach`, US-018 criterion 1, US-015 criterion 3). For each, `decided-<case>` with `miss` and the reason; `miss-holder-<case>`: one `agh_hook_holder` with the thrown item that has come to rest on a surface, no anchor, the rope count unchanged; `miss-sound-<case>`: exactly one sound, `agh_snd_miss`, within 1 m of the touched point.
4. `THR-01-speed`: the throw onto open ground leaves at the speed `agh_fnc_throwSpeed` gives for its elevation, within 0.5 m/s, and lands within 1 m of where a throw at that speed with no air friction lands.
5. US-061, forged landings sent by the thrower's machine for its own unit: a touched point beyond the short rope's reach from a genuine origin, and an origin 6 m from the thrower, are misses with `outOfReach` and no rope; a touched point on a face with no edge and one in mid-air are misses with `noEdge` and no rope; a wrong type, a short argument list, an item that is not a hook and a vector of two numbers get no decision; an arrival of two numbers is not used, and the landing is decided along its normal (`arrival-ignored`). On a dedicated server, a landing naming another player's unit gets none.
6. `AGH_T|perf`: the server's cost of the edge check of the two container catches, 20 times each, unscheduled. Logged, not judged: PERF-06 waits on the user (`docs/milestones/m01.md`).
7. `US-016-3-take`: the thrower takes the hook that missed onto open ground with the game's `TakeMagazine` action and has it back.
8. `reads-<player>` (dedicated): the watcher `p2` and the late joiner `p3` list every rope the server has and see every missed hook with its hook.
9. `US-016-4-stays`: every other missed hook still lies there with its hook at the end.

## How to run it

From the repository root, in a PowerShell started with `powershell -ExecutionPolicy Bypass`:

```powershell
.\harness\run.ps1 -Mission tests\m01-thrown-hook -Setup sp -Mods cba
.\harness\run.ps1 -Mission tests\m01-thrown-hook -Setup dedicated -Clients 2 -LateClients 1 -HeadlessClients 1 -Mods cba
```

A singleplayer run takes about two and a half minutes.

## The user's check in manual mode

```powershell
.\harness\run.ps1 -Mission tests\m01-thrown-hook -Setup sp -Mods cba -Manual
```

`docs/milestones/m01.md`, "G7", gives the steps.
