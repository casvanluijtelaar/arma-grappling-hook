# Acceptance suite

The test developer's checks of arma-grappling-hook, written from the contract: `docs/`, `spec/07-tech-stack.md`, section 6, the requirements and stories in `spec/`, and the milestones in `plan/`. A check drives the built mod through `harness/run.ps1` and asserts only on what the contract names. Gate G6 is this suite.

## Running it

From the repository root, in a PowerShell started with `powershell -ExecutionPolicy Bypass`, with Steam running and logged in:

```powershell
.\acceptance\run.ps1 -Milestone m00                                   # every check of M00, in every run
.\acceptance\run.ps1 -Finding acceptance\findings\m00\001-<name>.md   # only the checks the finding names
.\acceptance\run.ps1 -Milestone m00 -Checks US-009-1,CTL-01-hold      # only these checks
.\acceptance\run.ps1 -Milestone m00 -Checks US-009-2@sp-cba           # one check in one run
.\acceptance\run.ps1 -Milestone m00 -Runs sp-cba,dedicated-cba        # every check, in these runs
.\acceptance\run.ps1 -Milestone m00 -List                             # what would run; nothing starts
```

| Parameter | Meaning |
|---|---|
| `-Milestone mNN` | The milestone whose suite file, `acceptance/suite/mNN.psd1`, says which missions hold which checks and in which runs. |
| `-Finding <file>` | Runs the checks in the finding's `checks:` list, in the milestone of its `milestone:` key. |
| `-Checks a,b` | Runs only these checks. `<check>@<run>` names one run. |
| `-Runs a,b` | Runs only these runs of the suite file. |
| `-NoBuild` | Uses the last build in `.hemttout\build`. Without it, the first run builds the mod and the others reuse that build. |
| `-List` | Prints each mission, run and the checks it would run, and starts nothing. |

The filter reaches the mission as `acc_checks.sqf`, written into a temporary copy of it; a mission runs only the steps the named checks need and logs only their lines. The runner prints one row per check and run, `PASS`, `FAIL` or `MISSING` (no line logged), then the path of each run's `result.txt`, and exits 0 only when every row passed and every run's verdict is `PASS`. Every run stops every process it started, as the harness does; the runner deletes its temporary copies.

A run of all of M00 takes about 20 minutes: four runs of `m00-let-go`, each with a 900 s ceiling. A suite file can name, per check, the machines that must each log a line on a dedicated server (`MultiplayerMachines`); a check missing one shows `MISSING <machine>`.

## Runs of M00

| Run | Harness setup |
|---|---|
| `sp-cba` | `-Setup sp -Mods cba` |
| `sp-cba-ace` | `-Setup sp -Mods cba,ace` |
| `dedicated-cba` | `-Setup dedicated -Clients 2 -LateClients 1 -HeadlessClients 1 -Mods cba` |
| `dedicated-cba-ace` | the same with `-Mods cba,ace` |

## Layout

| Path | Holds |
|---|---|
| `run.ps1` | The runner above. |
| `suite/mNN.psd1` | A milestone's missions, their checks and their runs. |
| `missions/<name>/mission/` | One test mission. `acc_lib.sqf` is the shared helpers. |
| `findings/mNN/` | The findings, one `Finding` concept per file. |
| `coverage/mNN.md` | The last full run of each milestone. |
| `docs/` | How the harness of this suite works and what it learned. |

## Checks

A check is named by the ID it holds the mod to: a story's criterion (`US-009-1`), or a requirement (`CLB-02-velocity`, `CTL-01-defaults`). It logs `AGH_CHECK|<check>|PASS|<detail>` or `AGH_CHECK|<check>|FAIL|<detail>`, one line per case it tries, with the machine it ran on.

| Check | Holds | Mission |
|---|---|---|
| `CTL-01-keys` | CTL-01: `agh_climbUp`, `agh_climbDown` and `agh_letGo` are CBA keybinds under `Grappling hooks`, so a player can rebind them in the addon controls. | `m00-let-go` |
| `CTL-01-defaults` | CTL-01: climb up defaults to a move-forward key and climb down to a move-back key; let go is not V, Shift+V, Alt+V or Shift+X and has no binding in the game's default key mapping. | `m00-let-go` |
| `CTL-01-hold` | CTL-01: on a rope, climb down and climb up act while held and hold still on release, and let go drops the player; off a rope, each key passes through to the game. The keys' handlers are called, as the engine calls them on a press. | `m00-let-go` |
| `US-009-1` | US-009 criterion 1: letting go at the top, while climbing down, while climbing up and while holding at 2 m to 15 m drops the player at once: off the rope within two frames (or 0.1 s) and 5 cm lower within 0.3 s, both in game time. Each line also logs the real time, the frame rate and the engine's view of the unit after the wait. | `m00-let-go` |
| `US-009-1-freed` | US-009 criterion 1, PR-09 step 3: after each let go the rope is free on the climber's machine and on every other machine with a player, the late joiner included: `agh_holder` and `agh_onRope` are `objNull`, and each machine had one `agh_holderChanged` to the climber and one to `objNull` per let go. | `m00-let-go` |
| `US-009-2` | US-009 criterion 2: a let go 2 m up does no damage; from 3 m, 5 m, 8 m and 10 m the damage and the leg damage are the game's own fall from the same point, the same unit at rest there, within 0.05, and both falls landed. With ACE, whose falls are random, the let go's leg damage matches one of up to ten of the game's falls from that point, or lies within what they did: no more than the worst, and no wound only if one of them did none. | `m00-let-go` |
| `US-064-1` | US-064 criterion 1: from 3 m, 5 m, 8 m and 10 m, the leg damage is the game's own fall from the same point, within 0.05 (with ACE, as in `US-009-2`). | `m00-let-go` |
| `US-064-2` | US-064 criterion 2 and CLB-02: a let go 15 m up does what the game's own fall from that point does, and both land. Without ACE: alive or dead alike, damage and leg damage within 0.05. With ACE, whose 15 m falls end healthy, incapacitated or dead at random, the let go's leg damage is held to up to ten of the game's falls from that point as in `US-009-2`; the end states are logged. | `m00-let-go` |
| `CLB-02-velocity` | CLB-02: a let go while climbing down or up keeps the velocity the player had: the first frame off the rope is within 0.35 m/s of that velocity under gravity. | `m00-let-go` |
