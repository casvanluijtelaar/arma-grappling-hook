# Contributing to Advanced Grappling

Thank you for helping. This page says how to report a bug, propose a change, build the mod and check your work.

- [Report a bug](#report-a-bug)
- [Propose a change](#propose-a-change)
- [How this project is made](#how-this-project-is-made)
- [Build the mod](#build-the-mod)
- [Check your change](#check-your-change)
- [Commits and pull requests](#commits-and-pull-requests)
- [License of contributions](#license-of-contributions)

## Report a bug

Look through the [open issues](https://github.com/casvanluijtelaar/arma-grappling-hook/issues) first. If yours is not there, open one with:

- **What happened**, and what you expected.
- **The steps** that make it happen, from the start of a mission. Name the map and the building or object the hook was on, if it matters.
- **Where you played**: singleplayer, a dedicated server or a player-hosted server, and Windows or Linux. The mod is checked in singleplayer and on Windows dedicated servers only.
- **The versions** of Arma 3, this mod, CBA_A3 and, if you use it, ACE3. The mod writes its own in the game's log, in the line `AGH|start|<version>`.
- **Your other mods.** Try it with CBA_A3 and this mod alone, and say whether it still happens.
- **The log**, the `.rpt` file of that session. The game writes one per start in `%LOCALAPPDATA%\Arma 3`. For a problem in multiplayer the server's log helps too. The mod's own lines start with `AGH|`.
- **A picture or a video**, if there is something to see.

Issues are public, and a log can hold player names, folder names and server details. Read it and take out what you do not want to share.

## Propose a change

Open an issue before you write code. Say what a player or a server admin cannot do today, and what should happen instead. Compare it with what the mod must do, in [`spec/`](spec/index.md), and with what is planned, in [`plan/`](plan/index.md): it may be there already.

A small fix, such as a typo or a wrong sentence in a document, can go straight to a pull request.

## How this project is made

The repository is built by the agentic method. The specs, the user stories and the plan are the source. AI models write the code from them, and a separate acceptance suite decides whether the build is correct. So a change in what the mod does starts in the spec, not in the code.

| Folder or file | What it holds |
|---|---|
| [`spec/`](spec/index.md) | What the mod must do: the requirements, each with an ID such as `ROPE-03`, and the user stories, such as `US-001` |
| [`plan/`](plan/index.md) | The order of the work, in milestones, and the work that is deferred |
| [`docs/`](docs/index.md) | How the built mod works, and how to build, test and release it |
| [`research/`](research/index.md) | What is known about the game's engine and about other mods |
| `addons/` | The mod itself, one folder per PBO |
| `include/` | The headers of CBA_A3 the mod includes, unchanged |
| `tests/backend/` | The tests written along with the code |
| `tests/acceptance/` | The acceptance suite, written from the spec without reading the code, and its findings |
| `tools/` | The scripts that make the models, the animations and the pictures, and that hold a release to its checks |
| [`CLAUDE.md`](CLAUDE.md) | The working rules, for people and models alike |

Two rules matter most:

- **Do not change an acceptance check to make your code pass.** Fix the code. If you think the check is wrong, say so in an issue and quote the spec.
- **The spec, the docs and the code say the same.** A change that makes one of them wrong corrects it too, in the same pull request.

## Build the mod

You need Windows and:

1. [HEMTT](https://github.com/BrettMayson/HEMTT), the build tool: `winget install BrettMayson.HEMTT`, then open a new terminal.
2. Arma 3 Tools, free in the Tools section of your Steam library. Start it once and accept its license. HEMTT uses it to binarize the models and animations. `hemtt check` works without it.

Then:

```
git clone https://github.com/casvanluijtelaar/arma-grappling-hook.git
cd arma-grappling-hook
hemtt check
hemtt build
```

The mod is now in `.hemttout/build`. Load that folder in the Arma 3 launcher as a local mod, together with CBA_A3.

You need Blender only to change a model or an animation. [`docs/building.md`](docs/building.md) has the details of the build, [`docs/assets.md`](docs/assets.md) those of the models and [`docs/animations.md`](docs/animations.md) those of the animations.

## Check your change

**Without the game.** Run these for every change to the mod:

```
hemtt check
hemtt script check_names
hemtt build
```

None may give an error or a warning. The notes marked `help` are suggestions and stop nothing. `check_names` holds that every file name under `addons/` is lower case and that every path is written as its file is, because a Linux server tells the two apart.

If you changed `README.md`, or what a release holds, also run:

```
hemtt release
hemtt script check_release
```

**With the game.** The tests in `tests/` run in Arma 3 itself, through [Shakedown](https://github.com/casvanluijtelaar/shakedown). You need Arma 3, Steam running and logged in, CBA_A3 from the Workshop, and a `shakedown.local.toml` that names your own folders. [`docs/testing.md`](docs/testing.md) says how to set it up. Then run the tests of the area you changed, one of `rope`, `climb`, `throw`, `gun`, `anims`, `items` and `perf`:

```
cmd /C tests\backend\rebuild.cmd
shakedown run --setup sp-cba --tag backend-climb
```

`rebuild.cmd` builds the mod and copies `addons\` to `z\agh\addons` in your game folder, where it replaces what is there. Delete that folder when you are done testing. The run starts the game by itself and stops it at the end, so leave the mouse and the keyboard alone while it runs.

If you cannot run the game tests, say so in your pull request. Then try your change by hand in the game, and say what you tried.

## Commits and pull requests

- Work on a branch from `main`, and keep a pull request to one subject.
- Keep commits small. Start the message with the IDs it is about, then say what holds now: `ROPE-03: a hook dragged down a step catches on the lip below it`.
- Use an ID instead of repeating what the requirement says. Never give an ID a second meaning.
- Write documents and comments for the current state: say what is, not what it was before. Git keeps the history.
- Leave no TODO in the code.
- Never commit a key, a password, a local folder path or a file of the game.
- In the pull request, link the issue, and say what you changed, why, which checks you ran and what they gave. No check runs by itself on a pull request.

## License of contributions

The mod is under the GNU General Public License, version 2 or, at your option, any later version ([`LICENSE`](LICENSE)). By contributing you agree that your work is released under the same license, GPL-2.0-or-later. Send only work you have the right to release that way, and nothing taken from the game or from a mod whose license does not allow it.

A new source file starts with the notice the others have, whose first line is:

```
// SPDX-License-Identifier: GPL-2.0-or-later
```
