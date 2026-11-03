# M00 let go falls

A backend test of M00 (`plan/milestones/m00.md`) for US-009 criterion 1, US-064 criterion 2 and CLB-02: a player who lets go falls at once, at every height, however long they held still, at a low frame rate too, and a let go 15 m up is the game's own fall from there. It tries the let gos of finding M00-002 at the heights, holds and frame rates where it was seen.

## What the mission does

The server stacks seven containers as `tests/m00-placed-rope` does, and the player `p1` puts a long rope up at the top's south lip. Every check writes `AGH_CHECK|<id>|PASS|FAIL|<detail>`.

1. `let-go-falls-h<height>-wait<wait>`: the player gets on from the top, climbs down to 2 m, 3 m or 5 m (the last metre at the set speed), holds still for no time, one frame, 0.1 s, 0.5 s or 2 s, and lets go. It passes when the climb state is `OFF` at once, the player is 5 cm lower within 0.3 s, and comes to rest on the ground. The fifteen cases run one after another, as the finding's let gos did.
2. `let-go-falls-h<height>-wait<wait>-slow`: the same fifteen, with every frame held to about 50 ms, the frame rate of the run in which the finding saw a player stay in the air.
3. `let-go-15m-as-the-game-fall`: two riflemen of the player's class, made on the player's machine, so the player lives on. One gets on from the top, climbs down to 15 m, holds and lets go; it is read and removed, and the other is put at rest at the same point. The game's fall deals damage, and the most damage the engine deals in the two falls is within 0.1 (or 10 %) of each other. Whether they die is the game's, ACE's medical with ACE (CLB-02), and their end states are logged. The player waits on the top, 4 m from the line: a rifleman that lands on the player takes no fall damage.

Each let go also logs the real and the game seconds its 5 cm wait took: a game time well under the real time says the game's simulation stopped, not the mod. The waits of the mission run on real time (`uiSleep`, `diag_tickTime`), so a stopped simulation ends in a failed check, not at the run's ceiling.

## How to run it

From the repository root, in a PowerShell started with `powershell -ExecutionPolicy Bypass`:

```powershell
.\harness\run.ps1 -Mission tests\m00-let-go-falls -Setup sp -Mods cba
.\harness\run.ps1 -Mission tests\m00-let-go-falls -Setup sp -Mods cba,ace
```

`harness/gates.ps1 -Gate G3,G4` runs it in both setups with both mod sets; on a dedicated server the climber is `p1` and the other machines only watch. A run takes about four minutes.
