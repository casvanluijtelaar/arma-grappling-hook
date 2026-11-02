# SPK-02 Holding the climber with setVelocityTransformation

The spike of `plan/implementation-plan.md`, section 4, run before M00. It serves CLB-01, CLB-02, CLB-05, CLB-10, MP-06 and choice C3 of `spec/07-tech-stack.md`. Its result, with the readings, is in `docs/milestones/m00.md`.

## What the mission does

The server places a cargo tower (`Land_Cargo_Tower_V1_F`) 30 m north of the players. A rope's line runs straight up its south face, 0.35 m out from it. A sandbag ledge (`Land_BagFence_Long_F`) juts from the face across the line, its top 4 m up. A second line 3 m along the face is clear of the ledge, for the falls. There is no engine rope: SPK-01 holds the rope, this spike holds the climber.

The climber is p1 (the player in singleplayer). Its own machine holds it: each frame, a mission `EachFrame` handler steps a commanded point toward the target at the movement's speed and puts the player there with `setVelocityTransformation`, with the movement's velocity and the direction the player faces. Before it steps, it measures how far the engine moved the player off the commanded point since the last frame. It releases the player the first frame they are dead or `lifeState` is neither `HEALTHY` nor `INJURED`. While moving and holding, the player plays the vanilla placeholder states `LadderCivilUpLoop`, `LadderCivilDownLoop` and `LadderCivilStatic`.

The server asks the climber's machine for each step and judges it, logging `AGHT_SPK|pass|<part>|PASS|FAIL|<readings>`:

1. `hold-10m-60s`: moved to 10 m at 1 m/s, held 60 s; the height, sampled every 0.25 s, stays within 0.05 m. On a dedicated server the late client p3 is started as the hold begins, and `late-joiner-in` records that it joined.
2. `slide-3ms`, `ledge-slide-held`: slides from 10 m to 1 m at 3 m/s, through the ledge from above; arrives within 0.05 m of the target, within 0.5 s of the 3 s it should take, and the engine never moved the player more than 0.25 m off the commanded point in a frame.
3. `climb-03ms`, `ledge-climb-held`: climbs from 1 m to 9 m at 0.3 m/s, through the ledge from below; the same bars, within 1 s of the 26.7 s. Meanwhile every other machine with a player samples where it sees the climber each frame; `watcher-<name>-no-step-back` passes when the drawn height (`getPosASLVisual`) never falls more than 0.1 m below the highest seen so far, over more than 100 frames. The simulated height (`getPosASL`) is logged beside it.
4. `hit-stays-held`: a 9 mm round created 3 m behind the climber flies at the legs, then the hips, then the back, until one hits; the player is hit, alive, awake, still held and within 0.05 m of the commanded point.
5. `letgo-8m-legs`: on the second line, moved to 8 m and let go of at rest: the hold stops, the state is cleared and the velocity kept. Once on the ground, the leg damage is within 0.05 of 0.63.
6. `released-when-down`, `fallen-whole-<name>`, `woke-free`: on the second line at 6 m, the player is made unconscious with `setUnconscious`; the hold releases them. 10 s later every machine reports where it has the body: it passes when nine skeleton memory points are found, lie within 2.2 m of each other, the highest is under 1 m above the ground, and the unit is within 1 m of where its own machine has it. Then the player wakes: healthy, not held, not attached, on the ground.

`AGHT_SPK|verdict|PASS|FAIL` closes the run. Every wait has a ceiling. `-Define SPK02_QUICK` holds 10 s instead of 60 s, to try the mission out; it fails `hold-10m-60s` on purpose. `-Define SPK02_NOSTATE` plays no animation state while held.

## How to run it

The research runner finds a test by its folder under `research/tests/`, so a run links this folder there for its duration and removes the link after. From the repository root, in a PowerShell started with `powershell -ExecutionPolicy Bypass`:

```powershell
New-Item -ItemType Junction -Path research\tests\spk-02-svt-hold -Target (Resolve-Path tests\spk-02-svt-hold) | Out-Null
try {
    & .\research\tests\run-test.ps1 -Test spk-02-svt-hold -Setup sp -CeilingSec 400
    & .\research\tests\run-test.ps1 -Test spk-02-svt-hold -Setup dedicated -Clients 2 -LateClients 1 -CeilingSec 900
} finally { (Get-Item research\tests\spk-02-svt-hold).Delete() }
```

Each run writes `result.txt` in its run folder under `%TEMP%` and stops every process it started.

## The user's check in manual mode

```powershell
New-Item -ItemType Junction -Path research\tests\spk-02-svt-hold -Target (Resolve-Path tests\spk-02-svt-hold) | Out-Null
try { & .\research\tests\run-test.ps1 -Test spk-02-svt-hold -Setup dedicated -Clients 2 -LateClients 1 -Manual }
finally { (Get-Item research\tests\spk-02-svt-hold).Delete() }
```

p1 and p2 start; the tower stands 30 m north of them. p1 has "start the late client p3", "climb 9 m past the ledge, hold 20 s, slide and let go", and "the same with no animation state (scroll menu, turning)", which adds "let go" to the scroll menu while held. p2 and p3 have "watch: stand 15 m from the climb". During each hold the climber tries to turn with the mouse and looks for the scroll menu; p1's RPT logs the direction at the start and end of the hold as `AGHT_SPK|manual`, and `result.txt` collects it. `run-test.ps1 -Stop`, or closing every game window, ends the run.
