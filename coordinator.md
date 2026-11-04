# Coordinator playbook

The coordinator session loads this file at its start, together with CLAUDE.md, which it does not repeat. It holds how the coordinator runs the build and test loop for this mod: the loop for one milestone, what every subagent prompt carries, the rules for each role's prompts, the checks after every report, what has been learned about the machine, the user's decisions about the method, and the state of the loop at the end of the last session.

Decisions about the product do not go here. They go into `spec/` through a backend round. This file is the one file in the repository the coordinator edits itself. A coordinator adds what it learns to the section it belongs in, as a dated entry, and commits it.

## The coordinator's job

The coordinator writes no code, no checks, no spec and no plan. It spawns subagents in one of the roles from CLAUDE.md, reads what each reports, checks the repository and the machine after each one, and decides what to spawn next. Every repository change other than this file goes through a subagent in the role that owns the file. A plan or spec change is a backend developer's task, even a one-line one. This mod has no client app, so there is no frontend developer. A technical writer round is spawned only for a document change with no code change.

The coordinator runs on the Windows test machine, because every gate except G1 and G2 starts Arma 3.

## The loop for one milestone

1. **Spikes.** If `plan/implementation-plan.md`, section 4, names a spike before the milestone, a backend developer runs it first. If the spike fails and its fallback changes what the spec promises, stop for the user (ORD-04).
2. **Build.** A backend developer builds the milestone from `plan/milestones/mNN.md`. If the report leaves deliverables open, spawn another backend round on what remains. A backend round decides which open items are this milestone's by the milestone's `stories` and `requirements` keys and its exit criteria, builds those, and moves the rest into the milestone that owns them. It may not defer something because it is hard. Work that belongs to no milestone goes into `plan/deferred/`.
3. **Test.** When the backend reports the milestone built, spawn a test developer. It writes acceptance checks until every story and requirement of the milestone has a check, or a stated reason it cannot be checked by the harness. A look or a feel is such a reason, and goes to G7. If a tester calls testing done but lists stories it did not drive, spawn another tester round for those before the fix loop.
4. **Fix.** Show the user the new findings and go on without waiting. Spawn a backend developer on the open findings in `acceptance/findings/mNN/`. The backend grounds a finding that questions the spec before it fixes it (see "When to stop and ask the user").
5. **Verify.** Spawn a fresh test developer to verify every new `addressed` entry from the contract and record it in the finding's `verified` key. A finding that does not hold becomes a new numbered finding.
6. Repeat 4 and 5 until the verifying tester says yes: every finding closed and coverage complete in `acceptance/coverage/mNN.md`.
7. **Gates.** A backend round runs G1 to G5 on `main` for everything the milestone touched, on the setups ORD-09 names. The tester's last verify runs the whole acceptance suite once (G6). In the last milestone of a phase, G8 runs too.
8. **In game.** Stop for the user's G7 checks (see "When to stop and ask the user").
9. **Close.** A small backend round records the G7 sign-off in the milestone, sets its `state` to `done`, writes or completes `docs/milestones/mNN.md`, and names the next milestone. In the last milestone of a phase it runs `hemtt release`. Publishing the release is the user's call.

### Keep the fix loop narrow

- Every finding names the checks that prove it in its `checks` key. The acceptance suite takes a filter that runs only the named checks. The first tester round builds that filter if the suite lacks it, and documents it in `acceptance/README.md`.
- A backend fix round runs the checks its findings name, through the filter, before it hands back. It never reads their source. A finding whose checks stay red is not addressed.
- A backend round runs only the test missions of the area it touched, and the gates that area needs. Never the whole of G3 and G4 while the milestone is being built.
- A verify round runs only the checks behind the new `addressed` entries, through the filter. It runs them three times on each setup where the finding showed (the flake check), and once on every other setup the checks run on.
- The whole acceptance suite runs twice per milestone: once when the tester's first round is done, and once at the last verify before the milestone closes.

## When to stop and ask the user

The coordinator goes from one step of the loop to the next by itself. Fix and verify rounds follow each other with no stop. It shows the user each set of findings as it goes on, and does not wait for the user to read them. It stops only at these points, reports what it has, and waits:

| Stop | By default | What lifts it |
|---|---|---|
| A finding questions the spec, and the research and the client requirements cannot settle it | Show the user the finding and the backend's report. Fix nothing for it. Other findings go on. | Nothing. The user decides. |
| A spike fails and its fallback changes what the spec promises | Show the user the spike's result and the fallback. Build nothing that depends on it. | Nothing. The user decides. |
| G7: the milestone's in-game checks | Give the user the list of checks from the milestone's exit criteria and the harness command for each in manual mode, one at a time. A backend round records what the user saw. | Nothing. Only the user can look. |
| The end of a milestone | Report that the milestone is done and ask whether to start the next. | "Go on to the next milestone without asking." The coordinator then reports and starts the next milestone, and still stops at G7. |
| An agent the user stopped | Report what is left and ask (see "Interruptions"). | Nothing. |

**Findings that question the spec.** A finding questions the spec when its fix would change what a story, requirement or spec document says. The backend round that takes it grounds the change in the research and the client requirements, never in what the code does. It changes the spec only when they support the change with confidence, and its report names the sources. When they do not, it changes nothing for that finding and reports the open question with the readings it sees. Then the coordinator stops for that finding.

A lift holds until the user takes it back, in this session and in a resumed one. Record each lift with its date under "Decisions the user made about method".

## Sequencing rules

- Run rounds one at a time. Two rounds never run at once, because both would start Arma 3 on one machine: one Steam session, one set of ports, 16 GB of memory.
- Do not start the next milestone's work while the current one has open findings.

## What every subagent prompt carries

Every prompt uses the frame below. Fill in the parts in brackets.

> You are the [backend developer | test developer | technical writer] for this repository, [repository path]. You run as a subagent. A coordinator reads your final report. Nobody watches you live and nobody answers questions.
>
> Read CLAUDE.md in full and follow it. [For a tester: Do not open `addons/`, `tests/` or any other source folder named in `spec/07-tech-stack.md`, section 3, and do not edit them.] [For a backend developer: Of `acceptance/`, read only `acceptance/README.md` and `acceptance/findings/`. Do not edit any check.]
>
> [The task, pointing at files. No summary of findings and no suggested fix. No list of what to test.]
>
> - Answer your own questions from the user stories and the spec. Where they are silent or disagree, choose the reading that fits the engineering principles in `spec/07-tech-stack.md`, section 1, write it into the spec, and name it in your report. A finding that questions the spec is the exception: ground it in the research and the client requirements, or report it as open.
> - Give every background shell and every wait a ceiling: a counted loop, never an open-ended wait. Every harness run stops every process it started. Before you report, list the `arma3_x64` and `arma3server_x64` processes and stop any you started, by id, never by name.
> - Run `git worktree list` first. Do not touch another session's worktree.
> - Every shell command must be auto-approvable, so the user is never prompted. Send one simple command per call. Never `cd` before a git command: use `git -C <worktree path> <args>`. No chains with `&&`, `;` or pipes, and no line breaks inside a command: write a commit message to a file in the scratchpad with the Write tool and commit with `-F <file>`.
> - Use `[scratchpad]/[worktree name]/` for temporary files. Nothing else in the scratchpad is yours.
> - Never use `git stash`. Never use memory. Never publish anything outside this machine.
> - Commit when you are done. This overrides the rule of waiting to be asked. Work in `git worktree add .worktrees/[role]-[topic] -b [role]/[topic]`, a folder inside the main checkout. When done, rebase on main, fast-forward merge into main, remove the worktree and delete the branch. If the main checkout has uncommitted changes, do not merge, and say so. Do not push.
>
> End with a short numbered report: each item done or not, the tests and gates you ran and their results, the decisions you made and where you recorded them, the commit hashes, that the worktree is removed, what you stopped, and that no game process or background shell of yours is running.

- **Never pass a model override.** Every subagent runs on the coordinator's own model, however small the task.
- The role is `claude-code/backend`, `claude-code/tester` or `claude-code/writer` in every `by` value it writes.

## Rules for tester prompts

- **Never tell a tester what to test.** No focus areas and no suggested checks. The tester derives every check from the user stories, the requirements and the milestone's exit criteria. The coordinator may say which findings to verify and what a previous tester left uncovered, because that is the task itself.
- A backend developer's claim about which checks must change is a claim to check against the contract, not an instruction. Say so in the prompt.
- An answer that changed the contract must itself agree with the stories and requirements, or it is a finding.
- A tester may not dismiss a failure that shows in one run out of three as load or a slow machine. Each one is a flaky product, which is a finding, or a flaky check, which the tester fixes.
- A tester's reason for not driving a story is checked against the story. A malicious-intent story assumes a player who sends their own requests from the debug console or a modified client.
- **No documentation checks.** The suite drives the mod as the documentation says. A gap in a document is a finding with no check, closed on the document change.
- A failure caused only by another session's work in progress is not a finding.
- Continue the same tester by message for follow-up rounds on the same milestone. Start a fresh tester for each verify round, for an independent reading.

## Rules for backend prompts

- Point the agent at the findings folder and the contract. Do not summarise the findings or suggest fixes. It reads them itself.
- It runs the checks its findings name, through the suite's filter, and confirms them green before it writes an `addressed` entry. A failing check is fixed in the mod, never in the check.
- Each fix comes with a test mission in `tests/` that proves it, ideally one confirmed to fail without the fix.
- A round that changes a rule searches every live document for that rule first, and fixes every place it is stated.
- A round that rewrites a hint or message runs every test that asserts its text.
- Backend rounds sometimes report defects they saw and did not fix. Send the round back to fix them.
- A report that claims a path works because a test covers a helper is sent back for a test that drives the real path in the game.

## Checks after every report

Run these in PowerShell before reporting to the user or spawning the next agent:

```powershell
$R = '<repository path>'
git -C $R log --oneline -3
git -C $R status --short
git -C $R status -sb | Select-Object -First 1      # commits ahead of origin
git -C $R worktree list
Get-Process arma3_x64, arma3server_x64 -ErrorAction SilentlyContinue | Select-Object Id, ProcessName, StartTime
Get-PSDrive C | Select-Object Used, Free
```

Look for an agent's worktree left behind, game or server processes from an interrupted run, and run folders piling up under `%TEMP%`. Then push `main` to `origin`, as CLAUDE.md's git rule says, once the checks are clean.

If an agent was denied a command, do not run it for the agent. Tell the user and offer the command.

## Machine hygiene

- Steam must be running and logged in before any harness run; without it `arma3_x64.exe` exits at once.
- The machine is a cloud Windows VM. A game window renders only while the user is connected through Shadow PC; unattended runs do not need a window.
- Each harness run writes a run folder under `%TEMP%`. Check free disk on `C:` before a whole-suite run.

## Interruptions

- **A resumed session is not proof the old one ended.** Before resuming an agent, list the running agents and check for an older `claude` process whose shells work in that agent's worktree.
- When a task notification says an agent was stopped by the user, inspect its worktree and the game processes, report what is left, and ask what to do. Do not restart or clean up on your own. When it says the agent was resumed by the user, wait for its next report.
- A message to a subagent that is just finishing can arrive too late. Check the report for the item, and send it again if it is missing.
- A step only the user can do, such as G7, runs as a hand-off: the coordinator gives the user the harness command and the steps, and a backend round records what the user saw.

## Decisions the user made about method

- 2026-11-02: A coordinator drives the backend and tester loop, from M00 on.
- 2026-11-02: This playbook lives in the repository, because the coordinator runs on the Windows machine and sessions also run on the Mac; `origin` carries it between them.
- 2026-11-02: The coordinator pushes `main` after each round's checks are clean, as CLAUDE.md's git rule says. Subagents never push.
- 2026-11-03: Testing is to be as fast and efficient as it can be. Every round keeps its wall-clock time and its game starts to the fewest that prove the work: many checks or tests per game start, `-NoBuild` when the mod is unchanged, singleplayer when a promise does not need a dedicated server, and no rerun that adds no new information. Every subagent prompt says so, and each round reports where its time went and any speed-up it sees. Where the harness or the suite can start faster, that is worth a round of its own.
- 2026-11-03: The flake check runs three times only on the setups where a finding showed, and once on the others. After the first M00 verify round, a backend harness round makes runs faster before any more testing: several missions or checks in one game start (singleplayer test mode with a list of missions, and a dedicated server that rotates missions while its clients stay connected), start flags that cut load time, and a stall detector that ends a run once the game has logged nothing for about 60 s.
- 2026-11-03: A check runs in singleplayer only, unless its promise needs more than one machine (multiplayer, a late joiner, a headless client, the server's authority). The CBA-and-ACE mod set runs only for checks whose promise concerns ACE, and in the whole-suite runs before a milestone closes.
- 2026-11-03: A defect that does not reproduce gets a budget of 5 game starts per round. If it still does not show, the round stops chasing it and reports the evidence, and the coordinator takes it to the user.
- 2026-11-03: From M01 on, the time spent testing is to be at most about twice the time spent writing code (a 1:2 ratio). M00 spent about 7 hours, almost all of it waiting on game starts. Every round reports its time split between writing and running. When a round runs over the ratio, the coordinator looks for the cause and fixes it in the method or the harness before the next round.
- 2026-11-03, for the night of 2026-11-03 to 04: the user asked the coordinator to run on its own through the rest of M00 and all of M01. Lifts, until the user takes them back:
  - **End of a milestone:** go on to the next milestone without asking.
  - **G7:** go on past M00's G7. The user does M00's and M01's G7 checks together in the morning, and M00 is set `done` only after its G7.
  - **SPK-01 follow-up fails:** take the fixed-rope fallback and go on. The backend changes ROPE-01 to name it, and records a reimplementation of dynamic ropes as a possible extra milestone in `plan/deferred/`.
  - **SPK-03 misses some targets:** build M01 on the targets that pass. The failing targets and their readings wait for the user, with no spec change for them.
- 2026-11-03: Product decision for the backend to write into the spec: a rope is drawn alike on every machine when every point is within 1 m of the server's, it hangs the same way, still and while moving, the late joiner included, and no point is ever at the map origin. A rope that hangs another way on one machine fails. A dynamic, moving rope is preferred over a fixed one.

## Knowledge about the tooling

- 2026-11-02: Steam is not running at the start of a session, and can stop again when a session ends. Before each round, check for a `steam` process. If none is running, start it with `Start-Process 'c:/program files (x86)/steam/steam.exe' -ArgumentList '-silent'`, then poll `HKCU:\Software\Valve\Steam\ActiveProcess` until `ActiveUser` is nonzero, with a ceiling. It logs in by itself. Steam also stopped during the M00 build round, so check it again after every round, not only at the start of a session.
- 2026-11-02: `research/tests/run-test.ps1` finds tests only under `research/tests/`. A spike in `tests/spk-NN-*` runs through a temporary directory junction there, which the round removes afterwards.
- 2026-11-03: Measured game start (`docs/harness.md`): singleplayer reaches the mission in 18–20 s; on a dedicated server the server takes 13 s, the headless client 17 s and the clients 24–25 s. No start option moved those times. A run takes minutes because of how long its missions run, not the start. Speed comes from short checks and many missions per start (`-Mission a,b,...`, about 1 s per extra mission in singleplayer and about 2 s on a dedicated server, where each mission still starts fresh clients). The stall detector ends a silent run after 90 s (`-StallSec`).
- 2026-11-02: Git has no user identity on this machine. Subagents commit with the repository's existing author through per-command `-c user.name=... -c user.email=...`, and leave the git config unchanged.

## State of the loop

- 2026-11-02: Research, the spec and the plan are done and approved. No milestone has started. Next: M00, starting with SPK-01 and SPK-02.
- 2026-11-02: SPK-01 failed (`aa4c20a`, readings in `docs/milestones/m00.md`). Its fallback changes ROPE-01, so it waits on the user, and nothing that depends on the rope is built. SPK-02 does not depend on it and runs next.
- 2026-11-02: SPK-02 passed on every measured part (`856b68e`), so C3 stands. Its manual-mode check from a second client and the M05 turning and scroll-menu note wait on the user. Next: a backend round builds the M00 work that does not depend on how the rope is drawn, while SPK-01's decision waits on the user.
- 2026-11-02: M00 is built except the rope's drawing (`e192e61`, `e096ed0`), and G1 to G5 pass. Next: the first tester round, which builds the acceptance suite and its filter.
- 2026-11-02: The first tester round built `acceptance/run.ps1` with its filter, plus one mission holding all 9 M00 checks (`54e74eb`), and took about 2 h 15 min. G6 passed 35 of 36 checks. Findings M00-001 (questions US-064 with ACE) and M00-002 (a player who lets go stays hanging in the air) are open. In `sp-cba-ace`, one `US-064-2` failure is still undecided between the check and the mod; the verify tester looks at it. The user wants the rope to look on every client as the server draws it, and moving if possible. A follow-up spike for that runs after the fix loop. Next: the backend fix round on M00-001 and M00-002.
- 2026-11-03: The fix round addressed M00-001 by the user's decision: a let go takes the game's own fall damage (`24ffced`, `3437ad8`). M00-002 stays open: it could not be reproduced, and in one run the game's simulation seemed to stop altogether. The backend proposed harness speed-ups (a stall detector in `harness/run.ps1`, `-Mods` on `gates.ps1`, tests that wait on real time) for a harness round of their own. Next: a fresh tester verifies M00-001 and takes up M00-002.
- 2026-11-03: The verify round closed M00-001 (`d8b9973`, about 65 min). M00-002 showed again, with the game's clock standing still and frames down from 160 to 19 a second, in 1 of 4 `sp-cba` runs. That makes it a flaky product, still open. M00-003 is a gap in `docs/milestones/m00.md`, for the writer. The tester loosened the ACE damage comparison: a let go passes if it does no worse than the worst of ten game falls. That reading is flagged to the user. Next: the backend harness speed round, then a tester speed round on the suite (the 10-case damage block takes most of each run), then M00-002 and M00-003.
- 2026-11-03: The harness speed round is done (`d46f4c4`, about 2 h 15 min, most of it on making a dedicated server change missions reliably). Next: the tester speed round on the suite.
- 2026-11-03: The tester speed round (`538d52f`, 37 min, inside the 60-minute limit the user set) cut the suite to 295 s by default, from 853 s. `-Quick` runs in 117 s and `-Full` in 830 s, and every check still passes. One 8 m let go while climbing at 2 m/s did leg damage 0.683 against 0.625 for the game's fall from rest. The tester set that check back to default speeds and raised no finding. The next verify tester judges it against CLB-02. Next: the backend on M00-002 (budget of 5 starts) and a writer on M00-003, side by side, then the SPK-01 follow-up spike.
- 2026-11-03: A writer round starts no game, so it can run beside a round that does.
- 2026-11-03: M00-003 is answered (`2421350`) and waits for a verify. M00-002 used its 5-start budget without showing (`463d257`, 222 let gos, plus `tests/m00-let-go-clock` to record the engine's state if the clock stops again). It waits for the user, and like a finding that questions the spec, it does not block the rest of the night run. Both times it showed, the machine was at 11-02 13:31 and 11-03 10:45 Pacific. Ask the user whether the Shadow stream was disconnected then. Next: one backend round runs the SPK-01 follow-up spike and builds M00's rope drawing on its result.
- 2026-11-03: The machine's clock is Pacific time. The user is on CET, nine hours ahead. Give the user times in CET.
- 2026-11-03: The SPK-01 follow-up found no engine rope that meets the 1 m bar. The rope is the posed scripted rope every machine draws from the server's state, within 0.061 m while moving, late joiner included (`b8d8f32`). A swinging Verlet chain passed at 0.833 m but costs 2.0 ms a frame per held rope, so it is DEF-03 for the user to weigh against the preference for a moving rope. M00's rope drawing is built, G1 to G5 pass and `-Quick` passes (`20322d5`, 65 min, testing about 1.4 times writing). Next: a tester round writes checks for the rope drawing, verifies M00-003, judges the 8 m let go against CLB-02 and runs the M00 whole suite.
- 2026-11-04: The machine rebooted at 11-03 23:59 Pacific and ended the coordinator's session in the middle of a tester round, which had stalled since about 16:00. A resumed agent picked up its uncommitted worktree. Keep each round committing early, so a cut loses little. The user's keepalive and Steam stop with a reboot.
- 2026-11-04: The tester round added `MP-01-drawn` (passes everywhere, worst 0.065 m while moving), closed M00-003, and ran `-Full` (1007 s, `4380528`). It raised M00-004 (a let go at 8 m does leg damage 0.683 against the game's 0.625 in about 6 of 10, `sp-cba`) for the backend, and M00-005 (where ROPE-01 puts a placed rope's coil) for the writer. Next: a backend fix round on M00-004 beside a writer round on M00-005.
- 2026-11-04: M00-005 is answered (`99d3af4`, ROPE-01's coil lies out from the face). The backend could not fix M00-004 (`db5cdcc`, 64 min, about 3:1 testing to writing, because each try in the acceptance mission took 3.5 min): in the acceptance `m00-falls` mission the engine steps a falling unit only every 9th or 10th frame, so the game's own fall from rest jumps from 0.625 to 0.693 on the legs between 8.08 and 8.10 m, and a let go lands on either side of that jump. In the backend's own missions every let go matched the game's fall within 0.011. The backend changed no spec. That evidence sits in `tests/`, which the tester may not read, so the coordinator relays it. Next: a fresh tester verifies M00-005 and judges M00-004 as a flaky check or a flaky product with that evidence.
- 2026-11-04: A defect that shows only inside an acceptance mission is chased with the one case that shows it, through the suite's filter (for example `US-009-2#8x10`), never with whole missions. Each try of the whole `m00-falls` mission takes about 3.5 min, and the M00-004 backend round spent 47 of its 64 min on 12 such starts. Every backend prompt for a finding says so. A round still running 40 min past its expected end is stopped and asked for what it has.
- 2026-11-04: The verify tester closed M00-005 and found M00-004 a flaky check (`071abb0`, `a27a8d4`, 22 min, about 2:1): `m00-falls` handed the player to an AI unit 40 m away after each let go, and the engine steps a far AI unit's fall coarsely. Falls that cannot kill now land as the player and match the game's fall within 0.006. Every M00 check passes. M00-004 still has an empty `addressed` key. Next: one backend round writes that entry, then runs SPK-03. A tester verify that starts no game runs beside it once the entry lands. M00 waits only on G7 and on M00-002, which waits on the user.
- 2026-11-04: The user answered M00-002: the Shadow stream was disconnected at both times, probably for inactivity. The user starts M00's G7 when they say so. Until then game rounds go on, and a round is held, between runs, before the user starts.
- 2026-11-04: SPK-03 missed in part (`35a575c` to `f9030a2`, readings in `docs/milestones/m01.md`). Every miss target misses. The balconies, wall tops and containers catch every time. The flat roofs, tower platforms and rock cliffs miss some landings and placements, mostly at railings above the placing reach and at rounded lips. A dedicated landing took 1.15 ms against PERF-06's 1 ms. The terrain targets cannot run on VR. By the lift, M01 builds on what passes, and the failing targets and the options in `docs/milestones/m01.md` wait for the user. The backend also wrote readings into ROPE-03: catch height 1.0 m and catch depth 3.0 m, railings up to the catch height count, and GEOM with VIEW as the LOD. These are flagged to the user. Next: a backend round records the user's M00-002 answer and builds M01, beside a tester verify of M00-004 that starts no game.
- 2026-11-04: Every M00 finding is closed (`83f94da`). M00 waits only on G7. The backend stamped M00-002's `addressed` entry 4 min after its commit, and the tester then stamped its `verified` entry 8 min ahead of its own clock so that it would read as newer. Every subagent prompt from now on says: stamp the time from the clock, never a later one; if an entry you answer carries a later stamp than now, report it instead of out-stamping it.
- 2026-11-04: The machine rebooted again at 03:56 Pacific and ended the session. The M01 build round was cut off with nothing committed, and its worktree `../arma-grappling-hook-backend-m01` is left for the next M01 round to remove or reuse. The user did M00's G7 with the coordinator walking each check: everything OK except that the drawn rope pops in at about 20 m. Keys: let go Ctrl+X, climb over Ctrl+C. The user decided that every action is also in the scroll menu. In manual mode a player reaches the top through the debug console, since nothing climbs up yet. Next: a backend round records G7, sets the keys, writes the scroll-menu decision into CTL-02 and fixes the draw distance. The user re-checks the look, a small round sets M00 `done`, and M01 restarts.
- 2026-11-04: G7 is walked with the user one check at a time. Give the command, how to reach the spot (a debug console line when the mod cannot get the player there yet), what to look for, and the spec value behind each reach. Run it while no other round holds the machine. A manual run needs `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass` in the user's PowerShell first.
- 2026-11-04: The user's three decisions after G7 are in the spec and plan (`08318af`): M14, a rope that swings and lies over lower lips by its own collision, after 1.0.0 with spike SPK-07. CLB-11 (walking the wall sideways) and CLB-12 (push off, bound, jump off) are in M02. ROPE-09, ROPE-10 and CLB-13 are in M14. The readings a to o in that round's report go to the user to confirm. Placing M14 after 1.0.0 (ORD-10) is itself one of the readings.
- 2026-11-04: The user rejected the set movements of `08318af` for a climber who swings like a weight on the rope, taut from the top and slack below, with gravity bringing them back under the top. The predecessor's code is a reference for ideas only and is never reused. Research section 8 of `research/01-advanced-grappling.md` (`fe8d79b`) covers it. The spec now has CLB-14 (the swing) and CLB-15 (step off onto a side ledge), with CLB-11 and CLB-12 rewritten as pushes on the swing, US-066 to US-074, and spike SPK-08 before M02 (`52d4e6a`). Its readings a to p go to the user. The entry above that names CLB-11 and CLB-12 as walking the wall and pushing off describes them before this rewrite.
- 2026-11-04: M01 is built on SPK-03's passing targets (`f6d8c23` to `87102e4`, 82 min, about 36 min waiting on games against 46 min writing). It waits on the user's SPK-03 answer, G7 and the tester's G6. It was sent back for two items: the duplicate item that a forged landing report creates (a defect it saw and did not fix), and `tests/m00-let-go-damage` on the final build. M00 still waits on the user's re-check of the rope's look.
- 2026-11-04: The user wants every worktree in a folder inside the main checkout: `.worktrees/<role>-<topic>`, ignored by git. It applies from the round after the M01 send-back. A backend round puts it into CLAUDE.md and `.gitignore`, and makes the harness, the gates and the suite skip `.worktrees/`.
- 2026-11-04: The M01 send-back is done (`523c871` to `c5ff96d`): a landing report counts only for an unanswered throw the server saw, with DEF-04 for M11. In singleplayer with ACE, 3 of 5 starts stalled at different steps, likely the stream. `.worktrees/` is excluded in this checkout's `.git/info/exclude`, so a worktree there leaves the main checkout clean. The user put the test-framework ideas aside for now. Next: the first M01 tester round (checks and the first whole-suite run), started 12:24 Pacific.
- 2026-11-04: The user asked for shell commands that can be auto-approved: one simple command per call, using `git -C <path>` instead of `cd`, and no chains (`&&`, `;`, pipes) that join a command the permission settings do not already allow.
- 2026-11-04: The first M01 tester round wrote the suite and ran it on all four setups (e22d500 to dcc1aec, 125 min, about 1.4:1). Findings: M01-001 (a thrown rope ends on what sticks out below its lip) and M01-003 (on a dedicated server a hook at a lip now and then misses), both for the backend; M01-002 (ROPE-03 names a pitched roof as a slope though it is level enough to be a top) for the writer. The SPK-03 targets fail as expected and wait on the user. A stray e in acceptance/coverage/m00.md in the main checkout, most likely typed in the open editor, blocked the merge; the coordinator restored the committed line and fast-forwarded. Next: a backend fix round on M01-001 and M01-003 beside a writer round on M01-002.
