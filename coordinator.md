# Coordinator playbook

The coordinator session loads this file at its start, together with CLAUDE.md, which it does not repeat. It holds how the coordinator runs the build and test loop for this mod: the loop for one milestone, what every subagent prompt carries, the rules for each role's prompts, the checks after every report, what has been learned about the machine, the user's decisions about the method, and the state of the loop at the end of the last session.

Decisions about the product do not go here. They go into `spec/` through a backend round. This file is the one file in the repository the coordinator edits itself. A coordinator adds what it learns to the section it belongs in, as a dated entry, and commits it.

## The coordinator's job

The coordinator writes no code, no checks, no spec and no plan. It spawns subagents in one of the roles from CLAUDE.md, reads what each reports, checks the repository and the machine after each one, and decides what to spawn next. Every repository change other than this file goes through a subagent in the role that owns the file. A plan or spec change is a backend developer's task, even a one-line one. This mod has no client app, so there is no frontend developer. A technical writer round is spawned only for a document change with no code change.

The coordinator runs on the machine that holds the checkout, where every gate runs, the ones that start Arma 3 included.

## The loop for one milestone

1. **Spikes.** If `plan/implementation-plan.md`, section 4, names a spike before the milestone, a backend developer runs it first. If the spike fails and its fallback changes what the spec promises, stop for the user (ORD-04).
2. **Build.** A backend developer builds the milestone from `plan/milestones/mNN.md`. If the report leaves deliverables open, spawn another backend round on what remains. A backend round decides which open items are this milestone's by the milestone's `stories` and `requirements` keys and its exit criteria, builds those, and moves the rest into the milestone that owns them. It may not defer something because it is hard. Work that belongs to no milestone goes into `plan/deferred/`.
3. **Test.** When the backend reports the milestone built, spawn a test developer. It writes acceptance checks until every story and requirement of the milestone has a check, or a stated reason it cannot be checked on Shakedown. A look or a feel is such a reason, and goes to G7. If a tester calls testing done but lists stories it did not drive, spawn another tester round for those before the fix loop.
4. **Fix.** Show the user the new findings and go on without waiting. Spawn a backend developer on the open findings in `tests/acceptance/findings/mNN/`. The backend grounds a finding that questions the spec before it fixes it (see "When to stop and ask the user").
5. **Verify.** Spawn a fresh test developer to verify every new `addressed` entry from the contract and record it in the finding's `verified` key. A finding that does not hold becomes a new numbered finding.
6. Repeat 4 and 5 until the verifying tester says yes: every finding closed and coverage complete in `tests/acceptance/coverage/mNN.md`.
7. **Gates.** A backend round runs G1 to G5 on `main` for everything the milestone touched, on the setups ORD-09 names. The tester's last verify runs the whole acceptance suite once (G6). In the last milestone of a phase, G8 runs too.
8. **In game.** Stop for the user's G7 checks (see "When to stop and ask the user").
9. **Close.** A small backend round records the G7 sign-off in the milestone, sets its `state` to `complete`, writes or completes `docs/milestones/mNN.md`, and names the next milestone. In the last milestone of a phase it runs `hemtt release`. Publishing the release is the user's call.

### Keep the fix loop narrow

- Every finding names the checks that prove it in its `checks` key, and each of those checks carries the finding's ID as a tag, so `shakedown run --tag <finding ID>` runs only them (`spec/07-tech-stack.md`, section 6.7).
- A backend fix round runs the checks its findings name, through the filter, before it hands back. It never reads their source. A finding whose checks stay red is not addressed.
- A backend round runs only the checks of the area it touched, and the gates that area needs. Never the whole of G3 and G4 while the milestone is being built.
- **One fix round and one verify round per batch.** A fix round takes every open finding of the milestone at once, and a verify round verifies every new `addressed` entry at once. No round is spawned for a single finding while others are open or on their way.
- **A verify sized to the fix.** A verify round runs only the checks behind the new `addressed` entries, through the filter: three times (`--repeat 3`) in one setup where the finding showed, the smallest that shows it (`sp-cba` before a dedicated setup, `dedicated-hc-*` before `dedicated-two-*` and `dedicated-late-*`), and once in one other setup the checks run on, of the other ACE state. It does not run the flake check in every setup the finding showed in.
- **Dedicated setups only where the promise needs them.** While writing and fixing, a round works in `sp-cba` and takes a dedicated setup only for a check whose promise is about more than one machine (SPD-02). The dedicated setups run in full only in the milestone's whole-suite run.
- **The whole acceptance suite runs once per milestone (G6)**, at the last verify before the milestone closes. The tester's first round runs each check it writes in the setups it names, and writes `tests/acceptance/coverage/mNN.md` from those runs, with no `--each-setup` pass of its own.
- **A flaky test is not a round of its own.** A flaky backend test the coordinator sees goes into the next backend round's prompt, unless it blocks a gate now.
- **Continue an agent instead of starting one** for the same role and milestone, by message, so it does not read the repository and build the mod again. Only the verify round is always a fresh tester, for an independent reading.
- **Two fix rounds at most per finding.** A finding still open after its second fix round is deferred to `plan/deferred/` with every reading, its checks tagged to the deferral, and the milestone goes on. M01-004 took five backend rounds and three verify rounds over one night.
- **Small samples while fixing, the full set at the last verify.** A check that throws or places many times runs a small sample while a fix is worked on; the full set runs at the milestone's last verify.
- **G6 one setup per run.** The whole-suite run is one `shakedown run --setup <setup>` per setup, never `--each-setup`, so a run Claude Code stops loses one setup and not the pass.
- **Rounds overlap.** A backend round of the next milestone may start while a tester holds the machine: it writes its code and tests and takes the machine when it is free (CLAUDE.md, "One Shakedown session at a time"). Two rounds that change the same files are still never run at once. At most one round waits on the machine at a time: a round that holds it for a G6 pass keeps it for hours, and every other round then stops on the 2-hour rule with nothing run. The coordinator hands the machine on, continuing the waiting rounds by message one after another when the lock comes free.
- **No setup with two players on this machine.** `dedicated-two-*` and `dedicated-late-*` are deferred to another machine (DEF-07); G4 and G6 run `sp-*` and `dedicated-hc-*` here.

## When to stop and ask the user

The coordinator goes from one step of the loop to the next by itself. Fix and verify rounds follow each other with no stop. It shows the user each set of findings as it goes on, and does not wait for the user to read them. It stops only at these points, reports what it has, and waits:

| Stop | By default | What lifts it |
|---|---|---|
| A finding questions the spec, and the research and the client requirements cannot settle it | Show the user the finding and the backend's report. Fix nothing for it. Other findings go on. | Nothing. The user decides. |
| A spike fails and its fallback changes what the spec promises | Show the user the spike's result and the fallback. Build nothing that depends on it. | Nothing. The user decides. |
| G7: the milestone's in-game checks | Give the user the list of checks from the milestone's exit criteria, and run each G7 check's hand over (`skd_fnc_handOver`) one at a time while the user is at the machine. A backend round records what the user saw. | Nothing. Only the user can look. |
| The end of a milestone | Report that the milestone is done and ask whether to start the next. | "Go on to the next milestone without asking." The coordinator then reports and starts the next milestone, and still stops at G7. |
| A round reports a problem in Shakedown (SPD-11) | Show the user the round's report and the way forward it suggests. Start no round that needs what is broken. | Nothing. The user decides. |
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
> Read CLAUDE.md in full and follow it. [For a tester: Do not open `addons/`, `tests/backend/`, the `backend_` files of `tests/_lib/` or any other source folder named in `spec/07-tech-stack.md`, section 3, and do not edit them.] [For a backend developer: Of `tests/acceptance/`, read only `tests/acceptance/findings/`. Do not edit any check.]
>
> [The task, pointing at files. No summary of findings and no suggested fix. No list of what to test.]
>
> - Answer your own questions from the user stories and the spec. Where they are silent or disagree, choose the reading that fits the engineering principles in `spec/07-tech-stack.md`, section 1, write it into the spec, and name it in your report. A finding that questions the spec is the exception: ground it in the research and the client requirements, or report it as open.
> - Read `spec/07-tech-stack.md`, section 6.7, before your first Shakedown run.
> - Give every background shell and every wait a ceiling: a counted loop, never an open-ended wait. Every Shakedown session you start ends with `shakedown session stop` before you report, and `shakedown status` then shows none.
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
- A verify round's prompt names the setups of "A verify sized to the fix" for each finding, and asks for G6 only when it is the milestone's last verify.

## Rules for backend prompts

- Point the agent at the findings folder and the contract. Do not summarise the findings or suggest fixes. It reads them itself.
- It runs the checks its findings name, through the suite's filter, and confirms them green before it writes an `addressed` entry. A failing check is fixed in the mod, never in the check.
- Each fix comes with a test in `tests/backend/` that proves it, ideally one confirmed to fail without the fix.
- A round that changes a rule searches every live document for that rule first, and fixes every place it is stated.
- A round that rewrites a hint or message runs every test that asserts its text.
- Backend rounds sometimes report defects they saw and did not fix. Send the round back to fix them.
- A report that claims a path works because a test covers a helper is sent back for a test that drives the real path in the game.

## Checks after every report

Run these before reporting to the user or spawning the next agent, one command per call:

```
git -C <repository path> log --oneline -3
git -C <repository path> status --short
git -C <repository path> status -sb        # commits ahead of origin
git -C <repository path> worktree list
shakedown status                           # no session left running
```

Look for an agent's worktree left behind, a Shakedown session or a game process from an interrupted run, free space on the drive of the game and the checkout, and run folders piling up under `.shakedown/runs/`. Then push `main` to `origin`, as CLAUDE.md's git rule says, once the checks are clean.

If an agent was denied a command, do not run it for the agent. Tell the user and offer the command.

## Machine hygiene

- Steam must be running and logged in before a Shakedown session starts; `shakedown session start` refuses and names Steam without it.
- A game window renders only while the machine's display is on and unlocked; unattended runs do not need a window, but the game's clock stands still while the display sleeps, so keep it awake for a run.

## Interruptions

- When a task notification says an agent was stopped by the user, inspect its worktree and the game processes, report what is left, and ask what to do. Do not restart or clean up on your own. When it says the agent was resumed by the user, wait for its next report.
- A message to a subagent that is just finishing can arrive too late. Check the report for the item, and send it again if it is missing.

## Decisions the user made about method

- 2026-11-02: A coordinator drives the backend and tester loop, from M00 on.
- 2026-11-02: This playbook lives in the repository, so every coordinator session finds it in its checkout.
- 2026-12-02: Every check, gate and in-game check runs on Shakedown and on nothing else. The acceptance suite was cleared, and the M00 and M01 tester rounds are written again from the start in `tests/acceptance/m00/` and `tests/acceptance/m01/`; the earlier suite, its findings and its coverage are in git at `0709033`. M15 is deleted: M00 and M01 move the backend's tests and the gates to Shakedown. Singleplayer and the Windows dedicated server are the core; the player-hosted and Linux dedicated servers are M16, at the end of phase 3.
- 2026-12-09: The user judged the fix loop too slow: M00-006 took 2 h 40 min from finding to verified, for a small change (fix round about 55 min, an extra round for a flaky test 27 min, a verify round of 12 dedicated sessions 50 min, a second whole-suite run 30 min). The user agreed to "Keep the fix loop narrow" as it reads now: one fix and one verify round per batch, a verify sized to the fix, dedicated setups only where the promise needs them, the whole suite once per milestone, no round for a flaky test, and continuing an agent instead of starting one.
- 2026-12-09: The user, going to bed, asked the coordinator to finish the rounds of `prompts-m00-m01.txt` and the work after them on its own: the M00 tester round, the fix and verify loop, the M01 tester round and its loop. The stops of "When to stop and ask the user" still hold; what waits for the user is written up for the morning.
- 2026-12-10: The user, seeing M01 take the whole night, agreed to let rounds overlap: a round goes on with its code and tests while another holds the machine, and takes it when free (CLAUDE.md changed). The user also deferred the setups with more than one player, `dedicated-two-*` and `dedicated-late-*`, to another machine: they are not run here, and the promises only they show wait in `plan/deferred/` (DEF-07). The coordinator added the cap of two fix rounds per finding, small samples while fixing, and G6 one setup per run.

## Knowledge about the tooling

- 2026-11-02: Steam is not running at the start of a session, and can stop again when a session ends. Before each round, check for a `steam` process. If none is running, start it with `Start-Process 'c:/program files (x86)/steam/steam.exe' -ArgumentList '-silent'`, then poll `HKCU:\Software\Valve\Steam\ActiveProcess` until `ActiveUser` is nonzero, with a ceiling. It logs in by itself. Steam also stopped during the M00 build round, so check it again after every round, not only at the start of a session.
- 2026-12-08: The winget package `BrettMayson.HEMTT` installs HEMTT's launcher (`hemtt/launcher`, 2.1.0), not HEMTT itself. HEMTT is installed from its GitHub release zip, checked against the release's SHA-256 digest, into `%LOCALAPPDATA%\Programs\HEMTT`, and that folder goes on the user PATH by the user's hand: the coordinator may not change PATH.
- 2026-12-08: HEMTT keeps the game's wiki in `%LOCALAPPDATA%\acemod\arma3-wiki`. When it cannot update that clone it logs "Failed to load Arma 3 wiki from git, falling back to bundled version", and G1 fails on it. The user removed the stale clone (2.20, from February 2026), HEMTT cloned it again (2.22), and G1 passed with no warning on 2026-12-08. If the warning comes back, the user removes the folder.
- 2026-12-08: This machine (4 cores, 15.8 GB, about 11 GB free with no game) cannot hold a full dedicated setup of section 6.7. The server and the headless client take about 2.5 GB each, each client 3.0 to 3.4 GB, so the server, p1, p2 and hc1 take 10.5 to 11.3 GB, free memory falls to 0.2 to 0.6 GB within a minute, the machine pages, and Shakedown's health watch marks checks invalid at 0.9 to 9.4 frames a second. A singleplayer setup takes about 3.2 GB. Shakedown 0.2.1's project file has no key for a game's launch options, so a memory cap such as `-maxMem` cannot be set there.
- 2026-12-08: The GitHub CLI is installed (`C:Program FilesGitHub CLIgh.exe`, logged in by the user). The coordinator may not use git's stored credential to call the GitHub API; it uses `gh`.
- 2026-11-02: Git has no user identity on this machine. Subagents commit with the repository's existing author through per-command `-c user.name=... -c user.email=...`, and leave the git config unchanged.

## State of the loop

- 2026-12-02: M00 and M01 are `in-progress`. Next: the M00 and M01 tester rounds on Shakedown, and backend rounds that move M00's and M01's tests and gates to Shakedown.
- 2026-12-08: The backend round that sets up the Shakedown project is merged (683a923, pushed). Stopped for the user on SPD-11: every dedicated server start logs the warning "dependent on downloadable content that has been deleted. a3_characters_f", and G5 fails on it. The coordinator reproduced it on a bare `arma3server_x64.exe` with no Shakedown, no mod and no mission, so the engine writes it at start-up; reported as https://github.com/casvanluijtelaar/shakedown/issues/1. The user chose HEMTT 1.24.0 everywhere: installed on the machine, and a backend round updates section 2 and `docs/building.md` and runs G1 again once `hemtt` is on the path. Left of M00 after that: the round that ports the backend tests to `tests/backend/`, G2's `check_names.rhai`, G3 and G4 on Shakedown, the first `tests/_lib/` file, then the tester rounds, G6 and the second G7 look.
- 2026-12-08: G1 passes under HEMTT 1.24.0 (6716aa3, and the wiki cache renewed). The user decided the dedicated server's engine start-up line must not block G5; G5 accepts that exact line on the server only and passes in both dedicated setups (5d7ac40). G5's log rule is two `shakedown logs` greps the round reads, not an automatic verdict: a Shakedown 0.2.1 check cannot read a machine's log. Next: the backend round that builds the rest of M00 (the backend tests on Shakedown, G2, G3, G4, the G7 hand-over checks), then the M00 tester round.
- 2026-12-08: The user agreed the order: the backend round on the rest of M00 (running), then the M00 tester round, then the M01 tester round, each from `prompts-m00-m01.txt` at the root with this machine's checkout and scratchpad paths and the Steam and git identity notes added. Then the fix and verify loop, G6 and the user's G7 look.
- 2026-12-08: The rest of M00 is built (72070dc), with the defect of a long frame that ends a hold in the air fixed (78f718c). G1, G2, G3 and G5 pass; G4 does not pass, because a dedicated setup fills the machine's memory. Stopped for the user on how G4 and the dedicated setups run on this machine. The M00 tester round waits for that decision, because its dedicated checks would hit the same limit.
- 2026-12-09: M00's acceptance suite is written and every finding is closed: M00-006, a respawned player with no actions, fixed (25ce4d2) and verified (20e29f9). G6 passed at 20e29f9 with 41 of 42 checks passing and one `invalid` on the health watch that passed 3 of 3 on a rerun (5a39d99, pushed). Left of M00: the user's G7 look with `backend/g7/ROPE-05-rope-seen-far` and `backend/g7/CTL-02-let-go-in-the-scroll-menu`. The M01 tester round runs next. M01 still waits on the user's SPK-03 answer, and the backend's M01 tests and G3 to G5 on Shakedown are not written yet: `prompts-m00-m01.txt` has no round for them.
- 2026-12-09: M01's first tester round is merged: 21 checks, coverage from its development runs (6475c0d), with no full pass, by the narrower loop. M01-005 is fixed (c20bd67) and verified (949d063). M01-006 is fixed (c20bd67), held by its own check `acceptance/m01/THR-03-a-thrown-hook-never-disappears` (949d063) and addressed (adfed6b); its verify waits to go with M01-004's, by "one verify round per batch". M01-004 is SPK-03's open question and waits on the user. Also waiting on the user: whether a backend round moves M01's tests to Shakedown and runs G3 to G5, and the G7 looks of M00 and M01. Shakedown issue #2 asks for health thresholds per project and a session that outlives a worktree; issue #1 was closed as the engine's line, with the advice to read G5's server log from the run on.
- 2026-12-09: The user answered SPK-03's options (`docs/milestones/m01.md`, "Options for the user"): 1, the placing reach counts a railing, parapet or sill up to the catch height above the feet; 2, a rock lip's drop is measured down the face; 3, a face up to 30° below level counts as a face; 4, PERF-06 on the dedicated server is held to the mean landing cost. One backend round makes these changes, moves M01's backend tests to Shakedown and runs G3 to G5; then one tester round verifies M01-004 and M01-006 and runs G6.
- 2026-12-09: Claude Code stops a subagent's shell that waits on a Shakedown run when the machine's free memory falls low, which a dedicated setup's start does (about 3.3 GB free as `dedicated-hc-cba` started). It stopped a tester's full pass and a backend round's G4 and G5 pass. A round that runs a whole pass drives it through the agent tools, `run_start` and `run_status` with waits of up to 50 s (SPD-09), and holds no shell open on it.
- 2026-12-09: The user's SPK-03 answer is built (94a244a, pushed). M01-004 stays open: part of the landings on the HQ's roof, the tower platforms and the rocks still miss, for reasons the answer does not cover (`docs/milestones/m01.md`, "What the answer gives, and what still misses"). G1 and G2 pass; G3 passes in `sp-cba-ace` and in `sp-cba` but for `backend/throw/ROPE-03-edge-finder-targets`; G4 and G5 did not run. Stopped for the user on the remaining misses.
- 2026-12-09: The user closed SPK-03's remaining misses with a rate: per kind of ROPE-03 target (flat roof, tower platform, rock cliff), at least 95% of landings and 85% of placements are decided right, and a miss target never catches. No further finder change. A backend round writes it into ROPE-03, addresses M01-004 on it, and runs G4 and G5 through the agent tools; the verify tester brings its checks to the new bar.
- 2026-12-09: The rate bar was chosen on the backend test's readings, whose oracle leaves out rounded rock lips. On the acceptance checks' aimed throws, rock cliffs caught 25 of 50 and tower platforms 14 of 16 (r-20261209-185152-1). Told, the user also took SPK-03's options "the top could be allowed to round over within 0.6 m of the lip" and "the landing walk could look further than the catch depth behind a railing"; the 95% / 85% bar stays. Lesson: a rate put to the user names the test set it was measured on, and both roles' readings where they differ. G3 to G5 are still not run on the final code (the pass `e-20261209-190554-1` was stopped after 3 checks).
- 2026-12-09: After the rounded top and the longer walk (c8149af), rock cliffs stayed under the bar: backend test 74.6% of landings and 55% of placements, aimed throws 28 of 50; flat roofs and towers met it on the backend test, and the aimed misses there are a throw under a rail and a hook ROPE-03 calls no edge. The mean landing cost rose to 1.01 ms on a new mix. The user chose to widen the rounded top to about 1.2 m, and to measure the new code on the old mix, fixing the code if it is the cause.
- 2026-12-09: The 1.2 m rounded top (22711c9) left rock cliffs at 76.7% of landings, 55% of placements and 27 of 50 aimed throws; the landing cost is 0.80 ms. The user deferred rough rounded rocks: M01's rock cliff target holds only rocks with a real lip, and the rest goes to `plan/deferred/` with every reading. Next: that backend change, then G3 to G5 through the agent tools, then the verify tester with G6.
- 2026-12-09: The user lifted the stops: "you are the coordinator dont ask for more questions, if you cant do something defer it. Finish this then continue with the next milestones." The coordinator goes on to the next milestone without asking. Where a stop would ask the user (a finding that questions the spec and that the research cannot settle, a failed spike whose fallback changes the spec, a Shakedown problem), it takes the option a round recommends, or, where none fits, defers the work to `plan/deferred/` with the readings, and goes on. G7 cannot be done without the user: each milestone's G7 checks are listed for the user in `docs/milestones/mNN.md`, and the milestone is left `in-progress` on G7 alone while the next one starts. Every such choice is recorded here.
- 2026-12-09: The rock cliff target is held to rocks with a real lip, and rough rounded rocks are deferred as DEF-06 (4373339). The backend test meets the bar on every kind: flat roof 98.3% / 91.2%, tower platform 95.2% / 93.0%, rock cliff at its real lips 98.2% / 21 of 21; mean 0.79 ms a landing. G3 and G4 pass on 4373339 (57 of 58; `backend/rope/PR-12-late-joiner` was `invalid` on the health watch in `dedicated-late-cba-ace` and passed 1 of 3 with 2 `invalid` on its rerun, since that setup runs near the 10 fps floor on this machine). G5 passes in both dedicated setups (e9301ad, pushed). Next: the last verify tester of M01 (M01-004, M01-006) with G6, then M02.
- 2026-12-10: The last verify round of M01 closed M01-006 (verified in `sp-cba` 3 of 3, `sp-cba-ace`, `dedicated-hc-cba`) and brought the US-025 checks to ROPE-03's bar per kind, read from all four sides (b3dc582). M01-004 stays answered: flat roof 28 of 31, tower platform 18 to 19 of 27 (`Land_Cargo_Patrol_V1_F` 10 of 18), rock cliff at its real lips 51 of 65 (`Land_SharpRock_monolith` 0 of 12). G6 is partial (9d78503): `sp-cba`, `sp-cba-ace` and `dedicated-hc-cba` ran, `dedicated-hc-cba-ace` was stopped after 9 checks when Claude Code stopped the tester's shell at low memory, and the two-client and late setups and M00's regression pass did not run. Open for the next verify: `US-001-1` missed its aim once in `dedicated-hc-cba`, and `US-025-5` in `sp-cba-ace` could not throw at `Land_BluntRock_spike`, both read by the tester as its own checks. Next: one backend fix round on M01-004, with what it cannot meet deferred to `plan/deferred/`; then a fresh verify tester that finishes G6 setup by setup.
- 2026-12-10: DEF-07 is written (93d7f50). The M02 backend round wrote SPK-08's checks, the swing, the climb states, stamina, step off, the keys and `docs/climbing.md` while the M01 tester held the machine, and handed back before the machine came free: nothing ran in the game and nothing is merged. Its work is on the branch `backend/m02` (a2a9295, 3 commits on 93d7f50), kept on purpose; its worktree is removed. Next: when the M01 tester reports, continue the same backend round by message to run SPK-08, record its result, merge the spike, then the tests and gates.
- 2026-12-10: M01 is closed but for G7. M01-004 is verified (3821085): flat roof 31 of 31, tower platform 30 to 31 of 31, rock cliff at its real lips 64 of 65, in each of `sp-cba`, `sp-cba-ace`, `dedicated-hc-cba` and `dedicated-hc-cba-ace`. G6 passed in those four setups with no failure and no `invalid`, and M00's suite passed 8 of 8 in `sp-cba`; the checks that need two players are `not run` on DEF-07. No finding is open on M01. The M02 backend round is continued to run SPK-08 and its gates, and to bring `docs/milestones/m01.md` to "open on G7 alone".
- 2026-12-10: M02 is built and SPK-08 passes with two fallbacks, fewer keep-out rays and the hold by a helper (a5a5281, pushed). The watcher's drawn rope read 0.25 to 0.53 m off the server's against the spike's 0.5 m; the backend kept the swing's values under the standing instruction and the watcher test holds MP-01's 1 m; the readings go to the user in G7. G1 to G5 pass on `sp-*` and `dedicated-hc-*`. M01 is open on G7 alone (bfb72ad). Running at once, by the overlap rule: the M02 tester's first round, and the M03 backend round, which takes any M02 findings by message as its first batch so no two backend rounds change the same files.
- 2026-12-10: The M02 tester's first round wrote 32 checks (30 run here, 2 wait on DEF-07) and four findings, M02-001 to M02-004 (7d2d4d6, pushed); it ran in `sp-cba` and `sp-cba-ace` only, since the M03 backend round held the machine for the dedicated setups. It mirrored its build into the game folder just as the M03 round started a session, so that session may have run the M02 build: two rounds that both read `shakedown status` free raced on the mirror. CLAUDE.md now has a machine lock, `.worktrees/machine.lock`, taken with `mkdir` before the mirror and released after the last session stop of a stretch. The M02 findings and the tester's open question on `agh_fnc_srvHeight` went to the M03 backend round by message, as its first batch, with the instruction to mirror again and rerun what started after 18:50.
- 2026-12-10: M03 is built (858415c, pushed). M02-001 to M02-004 are answered, each with a backend test, green in `sp-cba` and `sp-cba-ace`; a reported height outside the rope is dropped and logged, written into AUTH-03. G1 to G5 pass on `sp-*` and `dedicated-hc-*` on the final code; the AUTH-06 test was loosened to 5 cm and US-057's watcher on the headless client read 0.06 m against 0.05 m once in `dedicated-hc-cba-ace`, then passed twice. A crash while holding is DEF-05's fallback, a G7. M03 stays `in-progress` on G6, G7 and DEF-07. Running at once under the machine lock: the M02 verify tester (M02-001 to 004, the dedicated M02 checks, G6 of M02) and the M03 tester's first round. Next: the M04 backend round once the M02 verify reports.
- 2026-12-11: Three rounds overlapped and two of them stopped on the 2-hour rule with nothing run: the M02 verify held the machine from about 20:23 to 23:30 for its G6 and regression passes. The M03 tester's 23 checks (0ee31db) and the M04 backend's grapple gun (6bd0f1f, G1 and G2 clean) wait on their branches, unrun. The M02 verify closed M02-001 to 004 and ran M02's G6 in all four setups here, the first M02 runs on the dedicated setups; G6 does not pass on three new findings, M02-005 (wall walk 0.245 m/s against 0.323), M02-006 (a push off and slide does not swing into a gap) and M02-007 (a 0.54 s frame draws a 0.12 to 0.14 m jump on the server and hc1). Next, one round on the machine at a time: the M03 tester runs its checks and G6; the M04 backend codes the M02 fixes meanwhile, then takes the machine for them and for M04.
