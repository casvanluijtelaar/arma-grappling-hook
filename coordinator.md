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
- **A verify sized to the fix.** A verify round runs only the checks behind the new `addressed` entries, through the filter, once, in `sp-cba`, or in `sp-cba-ace` when the check needs ACE.
- **Dedicated setups only where the promise needs them.** While writing and fixing, a round works in `sp-cba` and takes a dedicated setup only for a check whose promise is about more than one machine (SPD-02). The dedicated setups run in full only in the milestone's whole-suite run.
- **The whole acceptance suite runs once per milestone (G6)**, at the last verify before the milestone closes. The tester's first round runs each check it writes in the setups it names, and writes `tests/acceptance/coverage/mNN.md` from those runs, with no `--each-setup` pass of its own.
- **A flaky test is not a round of its own.** A flaky backend test the coordinator sees goes into the next backend round's prompt, unless it blocks a gate now.
- **Continue an agent instead of starting one** for the same role and milestone, by message, so it does not read the repository and build the mod again. Only the verify round is always a fresh tester, for an independent reading.
- **Two fix rounds at most per finding.** A finding still open after its second fix round is deferred to `plan/deferred/` with every reading, its checks tagged to the deferral, and the milestone goes on. M01-004 took five backend rounds and three verify rounds over one night.
- **Small samples while fixing, the full set at the last verify.** A check that throws or places many times runs a small sample while a fix is worked on; the full set runs at the milestone's last verify.
- **G6 one setup per run.** The whole-suite run is one `shakedown run --setup <setup>` per setup, never `--each-setup`, so a run Claude Code stops loses one setup and not the pass.
- **Rounds overlap.** A backend round of the next milestone may start while a tester holds the machine: it writes its code and tests and takes the machine when it is free (CLAUDE.md, "One Shakedown session at a time"). Two rounds that change the same files are still never run at once. At most one round waits on the machine at a time: a round that holds it for a G6 pass keeps it for hours, and every other round then stops on the 2-hour rule with nothing run. The coordinator hands the machine on, continuing the waiting rounds by message one after another when the lock comes free. A round starts its runs with the Shakedown MCP tool `run_start`, which the runner owns, so Claude Code's low-memory kill of a shell cannot take a dedicated run down; the MCP server reads the main checkout's `tests/`, so checks are merged before their G6, and a fix to a check is merged before its rerun; it also loads the main checkout's `.hemttout/build`, so a round that runs through it runs `testsackend
ebuild.cmd` in the main checkout first. A backend round testing its own branch uses the CLI from its worktree. A run started detached from a shell lost its dedicated server at start.
- **Singleplayer only.** G3 and G6 run each test once in `sp-cba`, and in `sp-cba-ace` only what needs ACE. G4, G5 and any dedicated run happen only when the user asks (ORD-09). `dedicated-two-*` and `dedicated-late-*` run on this machine since 2026-12-22, like the other dedicated setups (DEF-07).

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
- **Run each G7 scene through before calling the user.** A backend round runs each hand over's scene once and reads it by `exec` at the start, after about 1 minute and after about 5 minutes, to see the situation holds. On 2026-12-26 the first G7-m06 scene threw hooks backwards and a grenade that killed p1, in front of the user.
- An acceptance check that does by script what the player does by key proves nothing about the keys; a G7 hand over has the user press the real keys (2026-12-16, US-008).
- A rate or bar put to the user names the test set it was measured on, and both roles' readings where they differ (2026-12-09, ROPE-03).

## Sequencing rules

- Run rounds one at a time. Two rounds never run at once, because both would start Arma 3 on one machine: one Steam session, one set of ports, 16 GB of memory.
- Do not start the next milestone's work while the current one has open findings.
- When two coordinators run on two machines at once (2026-12-23), each has its own lock and Shakedown, their rounds change disjoint files, and each fetches and rebases before it pushes `main`.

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
> - Every shell command must be auto-approvable, so the user is never prompted. Send one simple command per call. Never `cd` before a git command: use `git -C <worktree path> <args>`. No chains with `&&`, `;` or pipes, and no line breaks inside a command: write a commit message to a file in the scratchpad with the Write tool and commit with `-F <file>`. Never put backticks inside a double-quoted shell argument.
> - Use `[scratchpad]/[worktree name]/` for temporary files. Nothing else in the scratchpad is yours.
> - Never use `git stash`. Never use memory. Never publish anything outside this machine.
> - Commit when you are done. This overrides the rule of waiting to be asked. Work in `git worktree add .worktrees/[role]-[topic] -b [role]/[topic]`, a folder inside the main checkout, and copy the main checkout's `shakedown.local.toml` into it. When done, rebase on main, fast-forward merge into main, remove the worktree and delete the branch. If the main checkout has uncommitted changes, do not merge, and say so. Do not push.
>
> End with a short numbered report: each item done or not, the tests and gates you ran and their results, the decisions you made and where you recorded them, the commit hashes, that the worktree is removed, what you stopped, and that no game process or background shell of yours is running.

- **Never pass a model override.** Every subagent runs on the coordinator's own model, however small the task.
- The role is `claude-code/backend`, `claude-code/tester` or `claude-code/writer` in every `by` value it writes.
- Tell every round to commit its progress on its branch as it goes, so a session that ends mid-round loses little (2026-12-22, 2026-12-26).
- Write the game folder path with forward slashes: a backslash path once mirrored into a stray folder `C:\SteamLibrarysteamappscommonArma` (2026-12-19).

## Rules for tester prompts

- **Never tell a tester what to test.** No focus areas and no suggested checks. The tester derives every check from the user stories, the requirements and the milestone's exit criteria. The coordinator may say which findings to verify and what a previous tester left uncovered, because that is the task itself.
- A backend developer's claim about which checks must change is a claim to check against the contract, not an instruction. Say so in the prompt.
- An answer that changed the contract must itself agree with the stories and requirements, or it is a finding.
- A tester may not dismiss a failure that shows in one run out of three as load or a slow machine. Each one is a flaky product, which is a finding, or a flaky check, which the tester fixes.
- A tester's reason for not driving a story is checked against the story. A malicious-intent story assumes a player who sends their own requests from the debug console or a modified client.
- A tester never edits `spec/`. A gap or contradiction it finds in the spec goes in a finding for the backend or the writer (CLAUDE.md, test developer). The frame line "write it into the spec" applies to backend and writer rounds only; say so in tester prompts.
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
- A change to the contract is not a reason to defer: the backend changes the spec and docs, and a tester brings the checks in step (2026-12-19, DEF-13).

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
- Before an unattended run, remind the user not to use the machine: input on a game window moves a player and spoils the run (2026-12-22, US-036-2; 2026-12-24, a map left open).
- Reached over Moonlight with the game windowed, the mouse spins the view; Alt+Enter, fullscreen in the game, fixes it.
- A run Shakedown marks `invalid` is rerun, never dismissed. A long frame on a fixed beat with nothing of the mod in the world (2026-12-20) went away after a restart of the machine; report it under SPD-11 if a restart does not clear it.

## Interruptions

- When a task notification says an agent was stopped by the user, inspect its worktree and the game processes, report what is left, and ask what to do. Do not restart or clean up on your own. When it says the agent was resumed by the user, wait for its next report.
- A message to a subagent that is just finishing can arrive too late. Check the report for the item, and send it again if it is missing.
- When a session ends mid-round, the next coordinator stops the round's Shakedown session, removes its lock, saves the uncommitted work as a WIP commit on the round's branch, and continues the same agent by message from it.
- Worktrees, locks or sessions found on the machine at a session's start are not touched until the user decides (2026-12-22).
- A tester can be made to hand back while its run is still up: follow `shakedown status` and the run's result, and continue the same tester by message when the run ends.

## Decisions the user made about method

- 2026-11-02: A coordinator drives the backend and tester loop, from M00 on.
- 2026-11-02: This playbook lives in the repository, so every coordinator session finds it in its checkout.
- 2026-12-02: Every check, gate and in-game check runs on Shakedown and on nothing else. The acceptance suite was cleared, and the M00 and M01 tester rounds are written again from the start in `tests/acceptance/m00/` and `tests/acceptance/m01/`; the earlier suite, its findings and its coverage are in git at `0709033`. M15 is deleted: M00 and M01 move the backend's tests and the gates to Shakedown. Singleplayer and the Windows dedicated server are the core; the player-hosted and Linux dedicated servers are M16, at the end of phase 3.
- 2026-12-09: The user judged the fix loop too slow: M00-006 took 2 h 40 min from finding to verified, for a small change (fix round about 55 min, an extra round for a flaky test 27 min, a verify round of 12 dedicated sessions 50 min, a second whole-suite run 30 min). The user agreed to "Keep the fix loop narrow" as it reads now: one fix and one verify round per batch, a verify sized to the fix, dedicated setups only where the promise needs them, the whole suite once per milestone, no round for a flaky test, and continuing an agent instead of starting one.
- 2026-12-09: The user, going to bed, asked the coordinator to finish the rounds of `prompts-m00-m01.txt` and the work after them on its own: the M00 tester round, the fix and verify loop, the M01 tester round and its loop. The stops of "When to stop and ask the user" still hold; what waits for the user is written up for the morning.
- 2026-12-10: The user, seeing M01 take the whole night, agreed to let rounds overlap: a round goes on with its code and tests while another holds the machine, and takes it when free (CLAUDE.md changed). The user also deferred the setups with more than one player, `dedicated-two-*` and `dedicated-late-*`, to another machine: they are not run here, and the promises only they show wait in `plan/deferred/` (DEF-07). The coordinator added the cap of two fix rounds per finding, small samples while fixing, and G6 one setup per run.
- 2026-12-15: The user asked the coordinator to finish M05 and push: "keep going, finish the whole thing and push". The coordinator runs M05's build, tester, fix and verify rounds and G6 without stopping, pushes `main` after each clean set of checks, and leaves G7 for the user on the other machine.
- 2026-12-16: The user, on the rounds after their G7 look repeating tests: "that's so overkill. lets run all tests once and in singleplayer only." Every round runs each test or check once, in `sp-cba`, and in `sp-cba-ace` only what needs ACE; no `--repeat`, no dedicated setups. This overrides the setups and repeats named elsewhere in this playbook ("Keep the fix loop narrow", G4 to G6 in "The loop for one milestone"). A test that fails is fixed and run again. A report says what was not run on a dedicated server.
- 2026-12-22: The user moved the work to a stronger machine (AMD EPYC, 8 threads, 16 GB, NVIDIA RTX 2000 Ada, Steam under `C:\Program Files (x86)\Steam`, Arma 3 Tools installed there) and decided it runs the setups with two players: M06 does DEF-07 here, first, before its own work. This lifts the "wait on another machine" of the 2026-12-10 entry and of "Singleplayer only" for M06's DEF-07 runs and its G8; the rest of 2026-12-16 holds. The machine's Steam paths live in `.local/this-machine-paths.patch`, applied in a worktree before its runs and never committed (`.local/README.md`).
- 2026-12-22: The user's release decisions for M06 (Advanced Grappling, item 3123207499, `hemtt publish`, HEMTT's key per release, `tools/media` made autonomously, the video uploaded by the user, one look by the user before publishing) were written into spec and plan in b0193e7 by the session before it was told it was the coordinator, outside the coordinator's role; a backend round owns any further change to them.

## Knowledge about the tooling

- 2026-12-21: the power plan turned the display off after 15 min on mains power; with it off the game ran at about 25 fps (and likely caused the earlier long frames). The user agreed to set it to never: `powercfg /change monitor-timeout-ac 0` (undo with 15). Idle measure afterwards: 60 fps, worst frame 22 ms over 30 s (s-20261221-084416). Before a long unattended stretch, check `powercfg /query SCHEME_CURRENT SUB_VIDEO VIDEOIDLE` reads 0 on AC.
- 2026-11-02: Steam is not running at the start of a session, and can stop again when a session ends. Before each round, check for a `steam` process. If none is running, start it with `Start-Process 'd:/program files (x86)/steam/steam.exe' -ArgumentList '-silent'` (Steam is on D:; `HKCU:\Software\Valve\Steam` `SteamExe` names it), then poll `HKCU:\Software\Valve\Steam\ActiveProcess` until `ActiveUser` is nonzero, with a ceiling. It logs in by itself. Steam also stopped during the M00 build round, so check it again after every round, not only at the start of a session.
- Both machines run HEMTT at its latest version through the self-updating winget launcher `BrettMayson.HEMTT` (spec 07 section 2). On the first machine `%LOCALAPPDATA%\Programs\HEMTT\hemtt.exe`, which comes first on the path, is a hard link to the launcher, and the 1.24.0 of the zip install lies beside it as `hemtt-1.24.0.exe` (2026-12-27).
- 2026-12-08: HEMTT keeps the game's wiki in `%LOCALAPPDATA%\acemod\arma3-wiki`. When it cannot update that clone it logs "Failed to load Arma 3 wiki from git, falling back to bundled version", and G1 fails on it. The user removed the stale clone (2.20, from February 2026), HEMTT cloned it again (2.22), and G1 passed with no warning on 2026-12-08. If the warning comes back, the user removes the folder.
- 2026-12-08: This machine (4 cores, 15.8 GB, about 11 GB free with no game) cannot hold a full dedicated setup of section 6.7. The server and the headless client take about 2.5 GB each, each client 3.0 to 3.4 GB, so the server, p1, p2 and hc1 take 10.5 to 11.3 GB, free memory falls to 0.2 to 0.6 GB within a minute, the machine pages, and Shakedown's health watch marks checks invalid at 0.9 to 9.4 frames a second. A singleplayer setup takes about 3.2 GB. Shakedown 0.2.1's project file has no key for a game's launch options, so a memory cap such as `-maxMem` cannot be set there.
- 2026-12-08: The GitHub CLI is installed (`C:Program FilesGitHub CLIgh.exe`, logged in by the user). The coordinator may not use git's stored credential to call the GitHub API; it uses `gh`.
- 2026-11-02: Git has no user identity on this machine. Subagents commit with the repository's existing author through per-command `-c user.name=... -c user.email=...`, and leave the git config unchanged.
- Two machines, two sets of paths: the first machine's Steam library is `C:\SteamLibrary` (Steam on D:), the second's (AMD EPYC) is under `C:\Program Files (x86)\Steam`. Each names its folders in its own `shakedown.local.toml` at the root, which git ignores and a round copies into its worktree (`docs/testing.md`, "One machine's folders"). Steam stops between sessions on both machines.
- 2026-12-22: on a new machine the user starts Arma 3 Tools once, so its registry key exists; without it HEMTT warns BBW1, packs models and animations unbinarized, and G1 fails.
- 2026-12-26: the winget HEMTT launcher (`BrettMayson.HEMTT`) updates itself. The user decided to use the latest HEMTT and keep the auto-update ("the latest version is good. auto update is fine."); a release's milestone report records the `hemtt --version` it was built with.
- Start `tests/backend/rebuild.cmd` from PowerShell and check its exit code and that it copied, before `session start`; Git Bash breaks the quoting of its path and it then copies nothing.
- A game client is silent unless its session names it with `--sound <machine>` (`shakedown session start`, `shakedown run --setup`; `sound` in the agent tools), from Shakedown 0.2.6 on (issue #6). The choice holds for the whole session.
- In a G7 sitting on this machine, keyboard and mouse input reaches every game window, focused or not: minimise every client window but the one handed over (user32 `ShowWindow` 6 on the `arma3_x64` process whose title names the machine) before the user plays (2026-12-26).
- A screenshot is taken through Windows (System.Drawing `CopyFromScreen`); the game's `screenshot` command saves nothing.
- Claude Code kills a shell that waits on a run when free memory falls low, and the permission check refuses a detached `Start-Process`. A round starts a batch through `run_start` or from a background shell; when the shell is killed the run goes on in the runner, and the round follows it with `shakedown status` and the result file and does not stop the session.

## State of the loop

### Summary of the log to 2026-12-24

Condensed from the dated entries of 2026-12-02 to 2026-12-24. Run ids, readings and round-by-round detail are in git history, in `docs/milestones/mNN.md` and in the findings; this keeps what was built, what is left open and the user's decisions.

**M00, the Shakedown move (2026-12-02 to 2026-12-09)**
- The Shakedown project is set up (683a923) and M00's tests and gates run on it (72070dc). M00-001 to M00-006 are closed; G6 passed at 5a39d99.
- Every dedicated server start logs the engine line "dependent on downloadable content that has been deleted. a3_characters_f" (Shakedown issue #1, closed as the engine's). The user decided it must not block G5: G5 accepts that exact line on the server only (5d7ac40). G5's log rule is two `shakedown logs` greps the round reads, since a Shakedown 0.2.1 check cannot read a machine's log.
- The user chose HEMTT 1.24.0 everywhere (6716aa3).

**M01, the thrown hook (2026-12-09 to 2026-12-10)**
- The user answered SPK-03 (`docs/milestones/m01.md`): the placing reach counts a railing, parapet or sill up to the catch height; a rock lip's drop is measured down the face; a face up to 30° below level counts; PERF-06 on the dedicated server is held to the mean landing cost.
- The user set ROPE-03's bar per kind of target (flat roof, tower platform, rock cliff): at least 95% of landings and 85% of placements decided right, and a miss target never catches. The rounded top is about 1.2 m and the landing walk looks past the catch depth behind a railing.
- Rough rounded rocks are deferred as DEF-06 (4373339); the rock cliff target holds only rocks with a real lip. M01-004 to M01-006 are closed (3821085).

**M02 to M04, climbing, authority and the gun (2026-12-10 to 2026-12-11)**
- M02: SPK-08 passed with two fallbacks, fewer keep-out rays and the hold by a helper (a5a5281). The writer put the swing's top at 0.31 m in CLB-14 (d0b380b).
- M02-007, M02-011 and M02-012 (how other machines draw a hitched swing, a let go into an opening and a slide in a swing) share one cause and are deferred to DEF-08. M02-001 to 006 and 008 to 010 are closed.
- M03 is built (858415c): a reported height outside the rope is dropped and logged (AUTH-03). A crash while holding is DEF-05's fallback. M03-001 is closed.
- M04's grapple gun is built (a89805c, G6 c365711); its own gun line was later removed by M17.

**M05, animations and models (2026-12-15 to 2026-12-18)**
- The user did G7 of M00 to M04 on 2026-12-15. Blender 4.2.23 LTS and the Object Builder add-on v2.5.1 are installed, so DEF-09 and DEF-10 went back into M05.
- Each rope state is relayed through the server, because the engine takes a remote unit only into states its own moves lead to (c4a8a5c).
- The user allowed Advanced Grappling and Advanced Urban Rappelling as the base for how a player handles weapons, looks and uses the scroll menu on a rope (2026-12-16). The climber hangs from the hip and walks the wall with the weapon in hand (3622168); the grapple gun has a new model (326d295); a turn with the feet planted, at most 135° each side (df06e03). DEF-11 is done.
- The 2026-12-16 US-008 look found the player could not do by key what the acceptance checks did by script.
- M00 to M05 are complete (b645c0c); the second-player work moved to DEF-07, owned by M06.

**SPK-09 and M17, the rope that goes with the hook (2026-12-17 to 2026-12-21)**
- The user's three.js prototype passed SPK-09 (5012054): 1.30 ms a frame for each held rope, PERF-05 15%. SPK-10 failed (0da0f37, cost, rest, collision, MP-01; readings in `docs/milestones/m17.md`). The user took option 1: M17 builds on the posed rope, and the rope's physics comes after 0.1.0 (DEF-03).
- The G7 looks reshaped M17. The user decided: the gun has its own hooks, `agh_gunhook_short` and `agh_gunhook_long`, and a retrieved rope gives back the item that put it up (DEF-13 done, a0e598c); the loose rope in flight is the game's own rope, made on the thrower's machine and allowed to differ between machines, while a climbing rope may not; a gun shot is a throw from the gun, placed by the same code, and ties nobody; climbing with the gun in hand is the motor, with its own pose, and drawing the main weapon goes back to the hand climb; a rope's length never stops a hook in flight.
- Also decided at the looks: landing on any flat surface takes the climber off the rope as at its foot, the rope stays, and no code keeps a player tied on foot (US-079 deprecated for US-080); a climber never passes through a solid object and stops at a surface the rope runs through; the sideways walk is 1.2 m/s with a swing brake; `agh_loadSlowdown` defaults to 0.5; the slide and motor poses come from `research/15`; `agh_gunSpeed` defaults to 31.3 m/s and `agh_throwSpeed` to 14 m/s, each used as set.
- M17 is complete (a8a18c8): M17-001 to M17-019 are closed, G6 passed, G7 signed off by the user. DEF-14 (GUN-08, reload by pushing the hook into the barrel) and DEF-15 (take a missed hook back from any point of its rope) are written.

**The rope's physics after 0.1.0 (DEF-03), the user's answers of 2026-12-18**
- The user's four-part example (profile of a landed rope, a held rope straight from its last edge, the rope split at the climber, the original swing kept and tuned) is an example, not the plan. OQ-01: the swing stays and is tuned toward the prototype.
- Every player sees close to the same climbing rope, without the server doing work a player's machine can do. Never through roofs, walls, buildings or rocks; a thin railing or fence is fine. A rough gravity is enough. Cost as low as possible; the original limits may come back. No custom drawing by distance: the game's rope at its own size and draw distance (ROPE-05).
- A sharp step such as a balcony ends the climb; a kink of about 10° is climbed past; the round picks the rule. A taut rope over a lower edge is climbed over and on up. Below the climber, a free hanging rope may use simple physics or the engine's rope; a rope lying over an edge stays where it lies.
- The round first builds quick variants, times them on SPK-10's cases and brings the user a recommendation with numbers and what each gives up in looks. Nothing goes into the spec until the user chooses.

**SPK-07 for M14, on the other machine (2026-12-23 to 2026-12-24)**
- Two coordinators ran at once by the user's word: the i5-6300HQ machine (Steam library `C:\SteamLibrary`, the paths `shakedown.toml` holds) ran SPK-07 while the new machine ran M06.
- SPK-07 is merged switched off (881c7dc, 40aa0be) and passed on the user's acceptance and look (c8449c2, aba1c54; `docs/milestones/m14.md`). The user decided ropes may pass through thin fences for now, and that the three facings that match no wall need no fix. The rays for a climb's facing stay, on the condition that the logic is not very complex.

**M06 up to the DEF-07 fixes, on the new machine (2026-12-22 to 2026-12-24)**
- FFmpeg 9.1 is installed. The user had the leftover worktrees `backend-m00-build` and `backend-m02-fixes` and their stale lock removed unsaved. Arma 3 Tools was started once by the user (registry 1.044.0).
- DEF-07's two-player and late-joiner setups run here (6bed525, eabe005). MP-06 had regressed since 197c6f4 (M05): other machines drew a climber sagging about 0.9 m; fixed in 632f157 by calling `switchMove` rarely and kicking an update with `agh_fnc_holdSwitch`.
- M06-001 to M06-003 are fixed (6e642e4, landed as 51661ba). Spec 04 section 1 reads that the 2.5 m hook-to-loose-end bar holds on the maker's machine. Ten G7 hand overs are tagged `G7-m06`; M02's let go into a doorway stays a by-hand step.
- The p2 unit that turned by itself on 2026-12-22 was the user at the mouse; not a defect.

### Open items carried forward

- DEF-03, the rope's physics: the user wants to discuss it before it is planned; then the variant-timing round above. After 0.1.0.
- M14 starts when M06 is merged and the user says so, with its spec round (`plan/milestones/m14.md`). That round settles the exit criteria that hold single worst readings as limits, and records the user's "no fix" on the three facings.
- DEF-12: CLB-03 fails after `PLAT-04-own-states` in one session; its option 2, one looped state per walk row, needs planning and a tool change.
- DEF-06 (rough rounded rocks), DEF-08 (other machines' drawing of swings, M02-007, -011, -012), DEF-14 (GUN-08 reload look) and DEF-15 (take back a missed hook from its rope) stay deferred.
- Late in a long session only, cause unknown: a CLB-03 foot 0.82 m off the wall, and SPK-08's swing at 0.30 to 0.31 ms against 0.3 ms, a risk for PERF-02.
- MP-06: a turned climber dips 0.03 to 0.10 m on other machines at each re-placement; MP-06 sets no bar; the user judges it in the G7-m06 looks.
- In `dedicated-hc-cba`, one patrol-tower throw of `US-001-thrown-hook-catches` or `ROPE-03-touch-reported-off-the-geometry` flew through once (6e642e4 report).
- Whether the acceptance suite can drive the player's own key input, asked on 2026-12-16 after the US-008 look; no answer recorded.
- Shakedown issue #2 (health thresholds per project, a session that outlives a worktree) has no recorded outcome.
- The branch `backend/m06-fixes` is still on origin, folded into main; delete it on the user's word.

### Entries from 2026-12-24

- 2026-12-24: the user had the project moved to Shakedown 0.2.5. `shakedown.toml` names no folder of a machine: each machine names its game and Workshop folders in `shakedown.local.toml` at the root, which git ignores and which is copied into every new worktree, and `tests/backend/rebuild.cmd` reads the game folder from it and takes no argument (`docs/testing.md`, "One machine's folders"). For the coordinator on the other machine, before `backend/m06-fixes` takes this `main`: install 0.2.5, write that machine's `shakedown.local.toml` in the main checkout and in the round's worktree with the folders under `C:\Program Files (x86)\Steam`, and drop `.local/this-machine-paths.patch`, which it replaces. Shakedown 0.2.1 refuses this `shakedown.toml`, since it names no `game`.
- 2026-12-24: fresh tester verified M06-001 to M06-003 and closed them (268ac80, pushed; the fix landed as 51661ba after a rebase, not 6e642e4). Runs r-20261224-170916-1 to -172234-6 and -171300-1 on 67e843b; the tester fixed its own `looseWatch` helper to skip hidden hooks. Coverage: US-001, ROPE-01, US-066, US-076 to pass. For G7: p2 sees a thrown hook move about every 0.11 s and a gun hook in 2 to 3 steps; no requirement sets a bar, so it goes to the user's look `US-076-watch-hooks-fly-from-a-second-seat`. Open before the user's G7 looks: MP-06's flaky `US-057-watchers-see-a-climber-turn-on-the-wall` in `dedicated-hc-cba` (server draws p1 3.0 m low) and `SPK-08-watcher` just over its bar after other climb checks. Next: the backend agent of M06-fixes continues on those, then the user's ten G7-m06 looks.
- 2026-12-26: the MP-06 flake round (`backend/m06-mp06b`) was interrupted again when the session ended, with uncommitted changes in `addons/climb` (holdMove, holdSwitch, script_component) and a diagnostic test, lock still held by it, no session up. Started Steam; resumed the same backend agent by message, told to commit progress on its branch as it goes.
- 2026-12-26: MP-06 flake round merged (f84e786, pushed). `US-057-watchers-see-a-climber-turn-on-the-wall` fixed (the kick lasts the put's frame plus 3, `AGH_NET_KICK_FRAMES`): 15 of 15 in `dedicated-hc-cba`, 5 of 5 in `-ace`. `SPK-08-watcher`: the test now measures steps between distinct drawn places; a product catch-up of 0.101 to 0.109 m as a push off returns to the wall, in runs that start at once, stays open at the 0.1 m bar. Reruns in hc, hc-ace, two, late all pass. `sp-cba --tag backend-climb`: CLB-03 (DEF-12) fails as known; `CLB-16-a-swing-onto-a-balcony-takes-the-climber-off-the-rope` flaky 1 of 3 (p1 stays hanging), not from this round's multiplayer-only code, open. HEMTT on this machine is the winget launcher (`BrettMayson.HEMTT`), which updated itself to 1.25.0 during the round; spec pins 1.24.0; G1 passes on 1.25.0 with three L-S76 suggestions on SPK-07's files. Asked the user: pin back or move the pin. Next: the user's ten G7-m06 looks (they include judging SPK-08's catch-up and the turned dip), then a backend round on CLB-16, then M06 step 2.
- 2026-12-26: G7-m06 with the user. Shakedown 0.2.1 starts every game client with `-noSound` (hard-coded in `runner/session.rs`; no project or run key), so FB-02 and SIG-01 cannot be heard. The user decided to skip those two sound looks ("okay nvm skip it"), not to change Shakedown and not to do them by hand. The release video's game sound meets the same limit; raise it again at M06 step 3.
- 2026-12-26: G7-m06 stopped at the second look. In `US-076-watch-hooks-fly-from-a-second-seat` (s-20261226-185740) p1 threw hooks behind itself and a grenade that killed it, then respawned about 1,300 m away and kept throwing. The scenes were never run through before the user sat down. The M06 backend agent continues: find whether the backwards throws are the mod or the scene, make the eight silent scenes and the two US-057 watch scenes hold their situation (read by exec at start, 1 min and 5 min) before the user looks again, and fix the flaky CLB-16. Lesson for every G7: a backend round runs each hand over's scene through once and reads it before the user is called.
- 2026-12-26: at the user's request, the coordinator filed Shakedown issue https://github.com/casvanluijtelaar/shakedown/issues/6 on `-noSound` (asks for a run or session flag to start clients with sound).
- 2026-12-26: the user said the 2026-12-09 instruction "you are the coordinator dont ask for more questions, if you cant do something defer it" has lapsed; the stops in "When to stop and ask the user" hold as written.
- 2026-12-26: G7 scenes round merged (b71fa87, pushed). The backwards hooks were the scene's aim (fixed); the grenade came from game input reaching every client window at once with nobody at the machine (read on both clients: inventory, turn, move back), which fits a gamepad. This machine is a Shadow cloud PC with the "Nefarius Virtual Gamepad Emulation Bus" (ViGEm) present. Scenes now strip throwables, give the thrower only hooks and stop if p1 dies or moves. All eight silent G7-m06 scenes and the two US-057 watch scenes were run through and read at start, 1 and 5 min: ready. CLB-16 fixed in its check (balcony 0.5 m from the rope, 5 of 5), mod unchanged. G1 on HEMTT 1.25.0 clean, G2 passes. Next: the user's G7 sitting, after disconnecting any gamepad or turning off Steam Input for Arma 3.
- 2026-12-26: the user's G7-m06 sitting is done: all ten silent scenes looked good (hooks flying, late joiner's missed hooks, swing/walk/push off incl. the catch-up at the wall, the turned climber, every rope state, balcony step-off, motor climb, placer's crash with the server log confirming no removal before the user's retrieve, watching a climber, and after joining late). The user accepts the turned climber's dip (up to about 0.1 m) for release: "acceptable for now". FB-02 and SIG-01 skipped (no sound). The user's keyboard and mouse input reached p1's unfocused window too (in scene 3, judged good anyway); from scene 4 on the coordinator minimised p1's window with `ShowWindow` and input stayed with p2. Notes per scene in the scratchpad file `g7-m06-results.txt`. Next: a backend round records the sitting in `docs/milestones/m06.md`, DEF-07 and the milestones' "G7 results", then M06 step 2 (release work).
- 2026-12-26: the user decided HEMTT runs at its latest version with the launcher's auto-update; the release work round changes spec 07 section 2 and `docs/building.md` to say so.
- 2026-12-26: at the user's request, the coordinator filed Shakedown issue https://github.com/casvanluijtelaar/shakedown/issues/7 on input reaching every game client (keyboard and mouse in unfocused windows; input with nobody at the machine); cause not settled, the minimise workaround and a test to tell causes apart are in it.
- 2026-12-26: release-work round merged (824c936, pushed). G7 sitting recorded (m06, DEF-07, M01 to M05, M17); the turned climber's dip written into spec 04 §1 as up to 0.12 m for a few frames. DEF-07 open only for G8. HEMTT latest in spec 07 §2 and `docs/building.md`. Built: MP-05 (a client's `hideObjectGlobal` on the server replaced by `agh_fnc_srvTaken`), AUTH-07 check, CLB-10 through lag passes with no change, PERF-06 and PERF-04 pass, README (GEN-03, DOC-01, DOC-02, written offer), G8 script `check_release.rhai`, G1/G2 clean on 1.25.0. Moved: 40mm docs to M07, ACE docs to M10, Zeus whitelist and rope limit to M12. Open: PERF-05 fails, both clients drop from about 152 to 2.6 fps once two players climb among 20 ropes 0.6 m apart (cause unknown; mod per-frame costs measured small); `ROPE-11-the-loose-rope-is-the-game-s-rope` flaky in `sp-cba` (5 of 6), and a session left after it fires every later gun shot at no speed; PERF-01 gun check unsettled. Next: the same backend agent on PERF-05's cause, ROPE-11 and the gun-after-ROPE-11 state.
- 2026-12-26: the user stopped the session for the night and asked for everything to be pushed and a prompt for the next coordinator. The PERF-05 round had just started: its only work, a diagnostic check `tests/backend/throw/DIAG-rope11-fails-after-the-first-throw.sqf`, is saved as WIP commit a1648e3 on branch `backend/m06-perf`, pushed to origin, not merged; its worktree is removed. No session, lock or game is left. The branch `backend/m06-fixes` on origin is folded into main and can be deleted on the user's word. **Where M06 stands:** step 1 (DEF-07) done but its G8 pass; step 2 built but PERF-05 fails (both clients about 152 to 2.6 fps once two players climb among 20 ropes 0.6 m apart, cause unknown), `ROPE-11-the-loose-rope-is-the-game-s-rope` flaky in `sp-cba` (5 of 6), and a session after it fires every later gun shot at no speed, `PERF-01-ropes-and-hooks-at-rest-cost-no-frame` unsettled; no tester has written acceptance checks for step 2 yet; step 3 (Workshop page, `tools/media`, `meta.cpp`, `publish.toml`, `CHANGELOG.md`, `docs/releasing.md`) not started, with the open question of the video's sound (`-noSound`, Shakedown issue #6); steps 4 and 5 not started. **Next:** a backend round on PERF-05, ROPE-11 and the gun state (continue from `backend/m06-perf`, the task as sent on 2026-12-26 in this log's entry for 824c936), then a tester round on step 2, then step 3. The two-client setups (PERF-05, G8) need a machine with about 8 threads; singleplayer work and step 3 can run on the first machine.
- 2026-12-27: the session moved to the first machine (i5-6300HQ, 4 threads, `C:\SteamLibrary`). `origin/main` is merged with the Shakedown 0.2.5 commit (235c237, pushed). The user went to bed and asked the coordinator to go on by itself from `next-coordinator-prompt.txt`; the stops hold, and what waits for the user is written up for the morning. This machine does not run `dedicated-two-*`, so PERF-05's two-client run and G8 wait for the other one. Started: a backend round (`backend/m06-perf`, from a1648e3) on ROPE-11, the gun state after it, PERF-01 and what singleplayer shows of PERF-05. Then a tester round on step 2, then step 3 up to the video, whose sound (issue #6) is the user's to answer first. The user decided that a leftover worktree is removed only once all its work is merged; `.worktrees/backend-shakedown-0.2.5` was, and is removed with its branch.
- 2026-12-27: the user decided the release video has the game's sound, since Shakedown 0.2.6 (released 2026-12-26) starts a named client with its sound on; this answers step 3's open question. Not installed while the singleplayer round holds the machine. Next, once that round is in: a backend round moves the project to 0.2.6 (install, spec 07, `docs/testing.md`, the other places that name the version), before the tester round, and step 3 makes the video with `--sound`. For the user: `FB-02` and `SIG-01`, skipped on 2026-12-26 because the clients were silent, can now be heard, on the machine that runs `dedicated-two-cba`; whether to do them is their call.
- 2026-12-27: step 2's singleplayer round merged (e801ad6, pushed; G1 and G2 pass on HEMTT 1.25.0). PERF-05's collapse is found and fixed: the engine looks through every simple object near one it moves, and the mod moved a held rope's 64 at each redraw (410 ms a frame among 20 ropes with one climber; 27.8 ms after, against 22.0 with no rope, frames held at 18 ms). The hanging part of a held rope is drawn with the game's `RopeSegment` (spec 07 C4, ROPE-08). ROPE-11's flake was the test helper, fixed. PERF-01 passes. The gun shots at no speed did not reproduce at 60 frames a second; a helper flaw is fixed, the cause is not proven. **Left for the other machine** (`docs/milestones/m06.md`): PERF-05 in `dedicated-two-*`, ROPE-11 then the gun tag at about 150 frames a second, and the new drawing seen from a second machine. **For the user:** PERF-05 may still miss 15% at 150 frames a second, since 1,900 resting rope objects cost the engine about 3.4 ms a frame; and the new drawing of a held rope needs the user's look, since the looks of 2026-12-26 were on the old one. Next: the same backend agent moves the project to Shakedown 0.2.6, measures the bare hook in flight against PERF-02 among many ropes, runs the drawing with ACE and prepares the look; then a tester round on step 2.
- 2026-12-27: Shakedown 0.2.6 is not installed: its installer refuses while a `shakedown mcp` runs from its folder, and the coordinator's own Claude Code session holds one (PID 9664). **For the user:** end the Claude Code sessions open in this repository, run in PowerShell `$env:SHAKEDOWN_VERSION = '0.2.6'` and then `irm https://github.com/casvanluijtelaar/shakedown/releases/download/v0.2.6/install.ps1 | iex`, and start Claude Code again; a backend round then moves the documents to 0.2.6. Only the release video needs it, so the hook in flight, the two ACE tests of G3 and the look at the held rope go on with 0.2.5 (`backend/m06-perf2`), then the tester round on step 2, then step 3 without the video.
- 2026-12-27: the hook in flight missed PERF-02 among PERF-05's ropes (3.7 and 4.0 ms a frame against 2.0) and is fixed on `backend/m06-perf2` (d641d61), not merged: the hook is drawn with a class of the mod's own and the loose rope has one segment a metre; at most 1.91 ms over 8 runs, a thin margin. Three checks of `acceptance/m17` (US-017-1-3, US-017-2-4, US-076-1-6) find no hook in flight with it, so a tester round on step 2 starts from that branch, brings the suite in step with the contract and writes step 2's checks, and both land on `main` together. The two ACE tests of G3 pass. **For the user:** `backend/g7/ROPE-01-a-held-rope-among-others` shows the new drawing of a held rope and the loose rope's 1 m segments, each a change of look since the user approved them. **For the other machine:** the list in `docs/milestones/m06.md`, with three second-seat looks to do again.
- 2026-12-27: the tester round on step 2 is merged with `backend/m06-perf2` (0447ada, pushed; G1 and G2 pass). 18 checks in `tests/acceptance/m06/`: 10 of the 13 that singleplayer runs pass, 3 fail on M06-004 to M06-006; 5 need a dedicated setup and have never run. M17's three checks follow the new hook class and pass. Open: M06-004 (the look for a top among 20 ropes, 7.6 ms on average against 5), M06-005 (the loose rope's hidden end opens as an inventory), M06-006 (the gun's description says it ties you to its rope), and M06-007 to M06-009, documents that disagree. The backend's PERF-02 reading of a hook in flight (up to 1.91 ms) and the tester's (about 0.5 ms) differ, each on its own check. Next: one backend fix round on all six, then a fresh tester verifies, then step 3 without the video. **For the other machine:** the dedicated runs in `tests/acceptance/coverage/m06.md` beside the list in `docs/milestones/m06.md`.
