# arma-grappling-hook

An Arma 3 multiplayer mod that adds a grappling hook. This repository is built by the agentic engineering method: the specs, user stories and plan are the source, models write all of the code, and the acceptance suite decides whether the build is correct.

## Where to find things

Walk the `index.md` of a bundle root to the one file a task needs. Do not load what the task does not need.

- **`research/index.md`** is what is known about the domain. Needed when writing or grounding a spec change, and when settling a finding that questions the spec.
- **`spec/index.md`** is what the mod must do. Needed for every task. `spec/roles/` holds who the mod serves, `spec/stories/<role>/` one user story per file.
- **`spec/07-tech-stack.md`** names the source code folders, the build, the gates and the contract the tester and the code are held to. Needed before writing or running any code or check.
- **`plan/index.md`** is the order of the work. `plan/milestones/mNN.md` holds a milestone's goal, demo, stories, exit criteria and `state`. `plan/deferred/` holds deferred work.
- **`docs/index.md`** is how the built mod works. `docs/milestones/mNN.md` reports what each finished milestone built.
- **`coordinator.md`** is the coordinator's playbook: how a coordinator session runs the build and test loop. Needed only by a coordinator.
- **`shakedown.toml`** at the root, which M00 sets up, is the one Shakedown project, whose tests folder `tests/` holds `tests/backend/`, the backend developer's tests, `tests/acceptance/`, the test developer's checks, and `tests/_lib/`, the helpers both share by file name prefix (`spec/07-tech-stack.md`, section 6.7). The machine's own game and Workshop folders are in `shakedown.local.toml` beside it, which git ignores: copy the main checkout's into every new worktree.
- **`tests/acceptance/`** is the test developer's. `tests/acceptance/mNN/` holds a milestone's checks, `tests/acceptance/findings/mNN/` the findings, `tests/acceptance/coverage/mNN.md` the last full run of each milestone, `tests/acceptance/docs/` how the suite works.

## Which role you are working in

Every session takes one of four roles. Only the backend developer and the technical writer share folders, and the technical writer's entry says how. If the request does not make it clear which role, ask before touching anything.

**Backend developer.** Owns the mod's source code folders named in `spec/07-tech-stack.md`, `spec/`, `plan/`, `docs/`, the project file `shakedown.toml`, and every unit, integration and end-to-end test in `tests/backend/`, with the `backend_` files of `tests/_lib/`. Of the acceptance suite it reads `tests/acceptance/findings/`, to see what it reported, and nothing else; how any check is selected and run is in `spec/07-tech-stack.md`, section 6.7. It runs the checks a finding names to close it. Running a check is not reading it: the suite's source stays unread and no check is edited. In `tests/acceptance/findings/` it writes only `addressed` entries and findings for a frontend developer, with `raised_by: backend`. A failing acceptance check is fixed in the code, never in the check.

**Test developer.** Owns `tests/acceptance/`, which includes `tests/acceptance/findings/` and `tests/acceptance/coverage/`, and the `acceptance_` files of `tests/_lib/`. It reads `shakedown.toml` for the setups and mods, and asks for a change to it by a finding. Works from the contract: `docs/`, the contract named in `spec/07-tech-stack.md`, the requirements and the user stories in `spec/`, and the milestones in `plan/`. It does not open the source code folders and does not edit them. It may build, load and drive the mod, because running it is not reading it. A defect goes in `tests/acceptance/findings/` for the backend developer. Fixing it is not the test developer's to do.

**Frontend developer.** Owns a client app, if the spec ever names one, in its own folder. Works from the contract: `docs/`, the contract named in `spec/07-tech-stack.md` and the user stories. It does not open the mod's source code folders and does not edit them. A missing or wrong operation goes in `tests/acceptance/findings/` as a finding with `raised_by: frontend`, for the backend developer. In `tests/acceptance/` it writes only its own findings and the `addressed` entries on findings raised for it.

**Technical writer.** Works on `spec/`, `docs/` and the root `README.md`. Writes no code and runs no tests or checks. It does not edit the source code folders or `tests/acceptance/`. It may read the source to confirm what a document says about the built mod, because reading is not changing it. The backend developer also edits `spec/` and `docs/` when its work changes what they say. The technical writer edits them when no code changes: wording, structure, a gap or a disagreement between two documents, and the specification of work not yet built. An edit that changes what the built mod must do goes in `tests/acceptance/findings/` for the backend developer. The technical writer answers a finding that is a gap in a document, with an `addressed` entry that names each document changed.

The split is what makes the acceptance suite worth running. A check written from the source asserts what the code already does, so it passes by construction and proves nothing. A tester who fixes the defect has spent the independent reading of the contract that made the defect visible, and nobody is left holding it.

## How documents are written

Every markdown file in `research/`, `spec/`, `plan/`, `docs/`, `tests/acceptance/docs/`, `tests/acceptance/findings/` and `tests/acceptance/coverage/` is an OKF v0.2 concept. It starts with frontmatter that has a `type`, a `title` and a one-sentence `description`, plus the keys of its type:

- `Research`: `sources`, each entry `{ id, resource, read }`, with the `id` as the label of the footnotes it backs.
- `Specification`: none.
- `Role`: `id`, `group`.
- `User Story`: `id`, `role`, `kind` (`feature`, `error`, `mistake`, `system fail` or `malicious intent`), `requirements`.
- `Plan`: none.
- `Milestone`: `id`, `phase`, `order`, `state`, `stories`, `requirements`, `version`.
- `Deferred`: `id`, `state`, `milestone`.
- `Documentation`: none.
- `Milestone Report`: `milestone`.
- `Finding`: `id`, `milestone`, `raised_by`, `for`, `checks`, `stories`, `addressed` (`{ by, at, note }`), `verified` (`{ by, at }`).
- `Coverage`: `milestone`, `run` (`{ at, sha }`), `results` (`{ story, state, checks }`).

Every folder has an `index.md` with one line per concept: `* [Title](file.md) - description`. Whoever adds, renames or removes a file updates the index in the same commit. Every `by` value is an OKF actor: `human:<id>` for a person, `claude-code/<role>` for an agent, with the role `research`, `backend`, `tester`, `frontend`, `writer` or `coordinator`, and `process:<id>` for an automated process. `status` is only `draft`, `stable` or `deprecated`, and the progress of work goes in `state`. Never write a `log.md`.

Every requirement, rule and story has an ID that is never reused. Commit messages, check names, findings and comments use the ID instead of describing the requirement again.

## Findings

A finding is one `Finding` concept in `tests/acceptance/findings/mNN/`, named `<number>-<the problem as a sentence>.md`. Its body quotes the spec promise it breaks, shows what the mod does, says what it costs the player, and names the check that holds it. It names no cause and points at no source file. Never delete a finding. Add entries to `addressed` and `verified` and never rewrite or remove one. A finding is open while `addressed` is empty, answered when the last `addressed` entry is newer than the last `verified` entry, and closed when the last `verified` entry is newer.

A **test** is written from the source by the backend developer. A **check** is written from the contract by the test developer and lives in the acceptance suite. A **finding** is what a check reports. A failing test is fixed where it fails and is never written up as a finding. The acceptance suite does not hide behind skips.

## Working rules

- **The spec is edited in place.** When work reveals a gap, change the original file so it reads as if it had always said that. No addendum files, no "updated" or "new in milestone 2" markers. Git holds the history.
- **Write for the current state.** In specs, docs and code comments, never word an edit as a change from what came before: no "previously", "no longer", "changed from", "used to be". State what holds now, and give the reason it holds where that is worth keeping.
- **Never use memory.** Anything a session learned goes into a file in this repository: a working rule into this file, what to build into `spec/`, in what order into `plan/`, how the built mod works into `docs/`. If a fact is worth remembering, it is worth committing.
- **Spec changes are grounded in the research and the spec, never in what the code does.** Where they cannot settle a question, change nothing and report it with the readings you see.
- **No TODO markers in code.** Deferred work goes into `plan/deferred/` as a `Deferred` concept with the sections summary, current behaviour, the gap, options, recommendation and acceptance criteria.
- **Where work runs.** Every session, of every role, runs on the machine that holds the checkout, in its own worktree, and runs everything there: the build, the gates and every check that starts Arma 3 (`spec/07-tech-stack.md`, section 6.7).
- **A round works on its branch.** A round works on `<role>/<topic>` in its own worktree. The coordinator fast-forwards `main` to it only once every gate of what it touched has passed. A subagent never pushes.
- **One Shakedown session at a time.** Before its first run a round reads `shakedown status`; the machine is free when it shows no session. A session whose id has no folder in the round's own `.shakedown/sessions/` is another round's. While another round holds the machine, a round goes on with everything that needs no game: it writes and builds its code, tests, checks and documents in its own worktree, and reads `shakedown status` between steps, at most once a minute, until the machine is free. A round holds the machine by its lock, the folder `.worktrees/machine.lock` in the main checkout: it takes the lock with `mkdir`, which fails when another round holds it, writes its worktree name into `owner` inside it, and only then mirrors its `addons/` into the game folder's loose copy and starts sessions. It removes the lock after its last `shakedown session stop` of a stretch of runs, and gives the machine up between stretches so another round can take it. Reading `shakedown status` alone is not enough: two rounds that both read it free once mirrored over each other's build. A lock with no session up and an `owner` whose worktree no longer exists is stale and may be removed. When nothing is left but to run and the machine stays taken for 2 hours, it stops and reports it. Never stop another round's session.
- **A problem in Shakedown is never worked around.** Stop, report what you ran and what Shakedown answered, and suggest a way forward (SPD-11, `spec/07-tech-stack.md`, section 6.7).
- **Spend the turn on reloads, not game starts.** Keep one session up per setup while working and run against it; change, `shakedown reload`, run again. `--each-setup` and `run --setup` are for a whole unattended pass. Select by id or by your role's own tags. The rules are SPD-01 to SPD-11 in `spec/07-tech-stack.md`, section 6.7, "Fast turns".
- **Before the first run of a turn**, check: `shakedown version` prints the version `spec/07-tech-stack.md`, section 2, names; the worktree has its `shakedown.local.toml`; Steam runs and is logged in (`shakedown session start` refuses and names it when not); the drive of the game and the checkout has at least 10 GB free; the machine's display stays on, unlocked and awake for the run; and the round's own `addons/` is mirrored into the game folder's loose copy before the first `session start` (section 6.7).
- **Nothing is left running.** A Shakedown session may stay up across the runs and reloads of one round's turn. Before the turn ends, pass or fail, the round runs `shakedown session stop` and sees `shakedown status` show no session; the runner exits by itself 60 s later and takes every game process with it. The one session that outlives a turn's runs is a G7 hand over, which stays up while the user looks and is stopped by the round when the user is done. Every other process a test run starts it stops, whether it passed or failed. If something must stay up, say so and give the command that stops it.
- **Look up versions instead of recalling them.** Every tool and dependency version is looked up at the time of the change.
- **Run only the tests the turn touched.** Before a turn ends, run the tests of what you changed. Never sleep a fixed time in a test; poll for the outcome with a ceiling.
- **The user does the visual checks.** In-game look and feel is checked by the user, not by screenshots, from a G7 check that builds the situation and hands it over with `skd_fnc_handOver` while the user is at the machine. A hand over waits for the user. A situation Shakedown cannot set up, such as a server with BattlEye on, is a step the milestone's G7 gives the user to do by hand. The pictures and the video `tools/media` takes for a release's Workshop page (DOC-03) are the release's media, not a visual check: the session that makes them looks at them to pick and retake shots, and the user looks at all of them before publishing.
- **Git is trunk based.** All work lands on `main`, and `main` is pushed to `origin` (https://github.com/casvanluijtelaar/arma-grappling-hook) after each commit. When several sessions work at once, each works in its own git worktree beside the checkout and fast-forward merges back to `main`. Never use `git stash`.
- **Pushing is the user's call.** Wait to be asked, unless a coordinator's prompt says otherwise.
