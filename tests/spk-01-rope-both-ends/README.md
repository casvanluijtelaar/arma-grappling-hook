# SPK-01 A rope held at both ends is drawn alike on every machine

The spike of `plan/implementation-plan.md`, section 4, run before M00. It serves ROPE-01, MP-01 and choice C4 of `spec/07-tech-stack.md`. Its result, with the readings, is in `docs/milestones/m00.md`.

## What the mission does

The server places two shops (`Land_i_Shop_02_V1_F`, a flat roof 8.2 m up) 35 m north of the players. From each roof lip a rope runs to a foot on the ground 3 m out from the face, toward the players: a 15 m rope (R15) and a 30 m rope (R30), each longer than the 8.7 m from lip to foot, so spare length lies at the bottom. The anchor is a hidden, simulated helper attached to the shop with `attachTo`; the foot is a hidden helper attached to an empty helipad. Until the mod has its own helper classes, the helpers are vanilla quad bikes.

- **Run A** (default): the ropes settle on the server (no segment moves 2 cm in 2 s, ceiling 90 s). The server then sends its segment positions to every game client, each client compares them with its own and reports back. It repeats until p1 and p2 agree (ceiling 90 s), starts the late client p3 and repeats until p3 agrees (ceiling 150 s), then compares all three every 30 s for 5 minutes.
- **Run B** (`-Define SPK01_MOVE`): each rope is drawn through a point that the server moves down the face to 1.5 m above the ground and back at 0.5 m/s, as through a climber's hands: a top rope from the anchor to a helper at the point and a bottom rope from it to the foot, their lengths kept adding up to the rope's length with `ropeUnwind`. It compares every 2 s while the point moves, starts p3 while it moves, then stops the point and compares once more.

A comparison fails when a client has no rope, a different segment count, any segment more than 0.5 m from the server's, the centre of its segments on the ground (the spare length) more than 0.5 m from the server's, or any segment within 100 m of the map origin. The server logs `AGHT_SPK|check|<label>|pass|fail|<reasons>` for each, and `AGHT_SPK|verdict|PASS|FAIL` at the end; `raw` lines hold every segment position at the main checkpoints, as each machine has it.

Probes that tell set-ups apart, which do not count as the spike's runs:

- `SPK01_VARIANTS`: five 15 m and 30 m ropes whose anchor and foot are each attached or stand free (an anchor resting on the roof, a foot resting on the ground).
- `SPK01_REATTACH`: attaches every attached helper again after the ropes settle and 20 s after each join.
- `SPK01_QUICK`: holds run A for 30 s instead of 5 minutes.
- `SPK01_SHOW_HELPERS`: leaves the helpers visible.

## How to run it

The research runner finds a test by its folder under `research/tests/`, so a run links this folder there for its duration and removes the link after. From the repository root, in a PowerShell started with `powershell -ExecutionPolicy Bypass`, since the machine does not run scripts otherwise:

```powershell
New-Item -ItemType Junction -Path research\tests\spk-01-rope-both-ends -Target (Resolve-Path tests\spk-01-rope-both-ends) | Out-Null
try {
    # Run A
    & .\research\tests\run-test.ps1 -Test spk-01-rope-both-ends -Setup dedicated -Clients 2 -LateClients 1 -CeilingSec 1080
    # Run B
    & .\research\tests\run-test.ps1 -Test spk-01-rope-both-ends -Setup dedicated -Clients 2 -LateClients 1 -Define SPK01_MOVE -CeilingSec 900
} finally { (Get-Item research\tests\spk-01-rope-both-ends).Delete() }
```

Each run writes `result.txt` in its run folder under `%TEMP%` and stops every process it started.

## The user's check in manual mode

```powershell
New-Item -ItemType Junction -Path research\tests\spk-01-rope-both-ends -Target (Resolve-Path tests\spk-01-rope-both-ends) | Out-Null
try { & .\research\tests\run-test.ps1 -Test spk-01-rope-both-ends -Setup dedicated -Clients 2 -LateClients 1 -Manual }
finally { (Get-Item research\tests\spk-01-rope-both-ends).Delete() }
```

In the same PowerShell. Add `-Define SPK01_MOVE` to watch the moving drawn point. p1 and p2 start, and the server hangs the ropes once p1 is in, from the two shops ahead of the players. The scroll actions are "start the late client p3", "mark the server's rope" (a small sphere at each segment where the server has it), "remove the marks" and "compare my rope with the server's" (the result shows in chat). `run-test.ps1 -Stop`, or closing every game window, ends the run.

## The follow-up (`-Define SPK01_FOLLOW`)

The follow-up spike measures ways of drawing the rope against the user's bar of 2026-11-03 (`spec/04-functional-requirements.md`, MP-01): every point of a client's rope within 1 m of the server's, the same hang (spare length on the ground or not, its centre within 1 m), still and while the drawn point moves, the late joiner included, and no point within 100 m of the map origin. Its result is in `docs/milestones/m00.md`, beside SPK-01's.

The server builds one shop per rope, 25 m apart, and publishes the inputs (`SPK_defs`): the shop, the lip, the foot, the length and, for a moving rope, a hidden global marker it moves down the face to 1.5 m above the ground and back at 0.5 m/s, as a climber's hands would go. Every machine, the server and a joining client included, then draws its own copy of every rope from those inputs (`spk_fn2.sqf`, `spk_chain.sqf`). A comparison sends the server's points to each client, which measures the furthest any point of either line lies from the other (`SPK_fnc_hausdorff`). The run: the ropes settle, p1 and p2 compare until they agree (ceiling 90 s), p3 joins and compares (150 s), all three compare every 15 s for a minute, the markers move and all compare 20 times, p3 is restarted while they move and compares (120 s), all compare 10 more times, the markers stop and all compare once more. The server logs `AGHT_SPK|check|<label>|pass|fail|<reasons>` and `AGHT_SPK|verdict`; `AGHT_SPK|ropesSeen` lines give each machine's count of engine ropes and, for the scripted ropes, the per-frame cost.

- Without `SPK01_CHAIN`: every machine hangs its own engine ropes from local helpers (`createVehicleLocal`): `L15` and `L30` as SPK-01's, `L30s` with 30 segments, `L30u` made 9 m long and unwound to 30 m, and `LM15` and `LM30` split at a local helper that follows the marker, with `ropeUnwind`.
- With `SPK01_CHAIN`: every machine draws each rope as local simple objects of the game's rope segment model, `\A3\Data_F\proxies\Rope\rope.p3d` (0.3 m along its model z axis). `P15` and `P30` are posed straight down from the lip and coiled on the ground; `PM15` and `PM30` are posed through the marker's hands every frame; `VM15` and `VM30` start from the same pose as a Verlet chain at a fixed 50 Hz step, pinned at the top and at the hands, with a floor at the bottom.

```powershell
.\harness\run.ps1 -Mission tests\spk-01-rope-both-ends -Setup dedicated -Clients 2 -LateClients 1 -Mods cba -Define SPK01_FOLLOW -CeilingSec 900
.\harness\run.ps1 -Mission tests\spk-01-rope-both-ends -Setup dedicated -Clients 2 -LateClients 1 -Mods cba -Define SPK01_FOLLOW,SPK01_CHAIN -CeilingSec 900
```

Each takes about 11 minutes. In a PowerShell started from another shell, pass the two defines through `-Command`, as `-File` hands `-Define` one string.
