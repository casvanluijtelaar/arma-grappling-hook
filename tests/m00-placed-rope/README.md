# M00 placed rope

The backend test of M00 (`plan/milestones/m00.md`): a placed rope put up, got on, climbed, let go of and retrieved, through the mod's own functions, in singleplayer and on a dedicated server with two clients, a headless client and a late joiner. `docs/placed-rope.md` says how the placed rope works.

## What the mission does

The server stacks seven containers (`Land_Cargo20_military_green_F`, simulation off) 40 m north of the players, a top 18.5 m up, and drives each step on the machine of the unit it concerns, judging the result. The placer is `p1`; the climber is `p2` on a dedicated server and `p1` in singleplayer. Every check writes `AGH_CHECK|<id>|PASS|FAIL|<detail>`.

1. Every player's unit has the five actions, "Let go of the rope" among them, the three keys and the climb state `OFF`.
2. Placing on open ground is refused with `noEdge` and the item stays. Placing at the top's south lip, facing out, puts rope A up: long, 30 m, reaching the ground; the item is taken; every machine with a player reads the same anchor, length, bottom, item, source, facing, holder and count, from one join entry. Every machine with a player draws it within 1 m of the server's rope (`agh_fnc_ropePose`), with the same coil, no point at the map origin, and one object from each point to the next (`drawn-*`, MP-01); the server's rope runs from the top of the line, is 30 m long and lays a coil on the ground (`drawn-a-shape`). Every machine with a player draws each object of it to its object view distance: each is of the rope model and the engine took it as a feature (`drawn-far-<player>`, ROPE-05); in singleplayer the engine takes all 2,000 objects of 20 long ropes as features (`drawn-far-capacity`).
3. The headless client lists no rope, draws none, records no event, and its calls to the mod's functions send nothing.
4. (dedicated) Forged and malformed requests from `p1`, naming `p2`'s unit, with wrong arguments, or of the wrong types, change nothing.
5. Getting on from 12 m away is refused with `outOfReach`; from below, the climber is `HOLDING`, the holder on every machine, and `agh_holderChanged` reaches each. Every machine draws the rope through the climber's hands as it sees them.
6. (dedicated) While the climber holds it, `p1` is refused `taken` for getting on and for retrieving, and the rope stays. The late client `p3` joins and reads rope A with its holder, from one entry, and draws it through the climber's hands as the others do.
7. The climber climbs up 3 m in 10 s, down 1 m in 2 s, and lets go 2 m up: at once, with no damage. Twice while the climber climbs up, every machine draws the rope within 1 m of the server's, through the hands it sees. The rope is free on every machine and drawn straight again. Getting on again and climbing down ends the climb on the ground.
8. The climber retrieves rope A from below and gets the long hook; it comes down on every machine, `agh_ropeDown` with `retrieved` reaches each, the count is 0, and no machine draws anything of it or runs the drawing handler.
9. The placer puts rope B up with the short hook: 15 m, ending above the ground; every machine draws it hanging its whole length with no coil, its end 15 m below the top. The placer gets on from the top (`AT_TOP`) and lets go 16.7 m up, from the scroll menu: "Let go of the rope" is not offered before getting on, is offered on the rope, drops the placer when chosen, and is not offered after (`let-go-scroll-menu`, CTL-02); the engine deals fall damage, which the mod does not define (CLB-02; the test keeps the unit alive to go on, and heals it, ACE's medical included).
10. (dedicated) `p1`'s process is ended as a crash. Rope B stays, free, read and drawn alike by the machines left; the climber gets on it from the top, lets go, and retrieves it.

## How to run it

From the repository root, in a PowerShell started with `powershell -ExecutionPolicy Bypass`:

```powershell
.\harness\run.ps1 -Mission tests\m00-placed-rope -Setup sp -Mods cba
.\harness\run.ps1 -Mission tests\m00-placed-rope -Setup dedicated -Clients 2 -LateClients 1 -HeadlessClients 1 -Mods cba,ace -CeilingSec 900
```

`harness/gates.ps1 -Gate G3,G4` runs it in both setups with both mod sets. A singleplayer run takes about a minute, a dedicated one under three.

## The user's check in manual mode

```powershell
.\harness\run.ps1 -Mission tests\m00-placed-rope -Setup dedicated -Clients 2 -Manual
```

The server builds the containers and gives each player present a backpack with both placed hooks, and drives nothing more. The players use the scroll menu and the keys; the debug console is on. `.\harness\run.ps1 -Stop`, or closing every game window, ends the run. Every player sees each rope drawn as `docs/placed-rope.md` says. `docs/milestones/m00.md`, "G7", gives the steps of the user's look at how far the rope shows and at let go in the scroll menu.
