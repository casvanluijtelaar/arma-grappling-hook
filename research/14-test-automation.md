---
type: Research
title: "Running Arma 3 tests without a person"
description: "What the Windows test machine needs installed, how a script starts Arma 3 in singleplayer and on a local dedicated server with clients and headless clients, and how it drives a test and reads its result, so the engine tests and the mod's own tests run unattended."
status: stable
generated: { by: "claude-code/research", at: 2026-10-31T05:50:00-07:00 }
sources:
  - { id: startup, resource: "https://web.archive.org/web/20250409101407/https://community.bistudio.com/wiki/Arma_3:_Startup_Parameters (oldid 373124)", read: 2026-10-31 }
  - { id: mps, resource: "https://web.archive.org/web/20250416054121/https://community.bistudio.com/wiki/Multiplayer_Scripting (oldid 370893)", read: 2026-10-31 }
  - { id: servercfg, resource: "https://web.archive.org/web/20250409014848/https://community.bistudio.com/wiki/Arma_3:_Server_Config_File (oldid 370737)", read: 2026-10-31 }
  - { id: descext, resource: "https://web.archive.org/web/20250510031952/https://community.bistudio.com/wiki/Description.ext (oldid 373282)", read: 2026-10-31 }
  - { id: servercmd, resource: "https://web.archive.org/web/20250405033726/https://community.bistudio.com/wiki/serverCommand (oldid 370059)", read: 2026-10-31 }
  - { id: endmission, resource: "https://web.archive.org/web/20231215041425/https://community.bistudio.com/wiki/endMission (oldid 338926)", read: 2026-10-31 }
  - { id: hemtt-launch, resource: "https://hemtt.dev/commands/launch", read: 2026-10-31 }
  - { id: hemtt-rel, resource: "https://api.github.com/repos/BrettMayson/HEMTT/releases/latest (tag v1.23.1, published 2026-10-25)", read: 2026-10-31 }
  - { id: steamcmd, resource: "https://www.renode.space/blog/steamcmd-login-and-steam-guard; https://billet.gg/guides/arma-3-dedicated-server-steamcmd", read: 2026-10-31 }
  - { id: machine, resource: "The Windows test machine, inspected with PowerShell (Win32_Processor, Win32_ComputerSystem, Win32_VideoController, Steam libraryfolders.vdf, PATH)", read: 2026-10-31 }
  - { id: tests, resource: "research/tests/", read: 2026-10-31 }
  - { id: plan, resource: "research/00-plan.md", read: 2026-10-31 }
  - { id: r09, resource: "research/09-cba-and-ace.md", read: 2026-10-31 }
  - { id: r10, resource: "research/10-throw-mods-launchers-buildings.md", read: 2026-10-31 }
  - { id: autotest, resource: "research/tests/autotest-smoke/README.md (run 2026-10-31, Arma 3 2.22.154089 Stable)", read: 2026-10-31 }
  - { id: t-owner, resource: "research/tests/mp-remote-owner/README.md (run 2026-10-31)", read: 2026-10-31 }
  - { id: t-dc, resource: "research/tests/mp-disconnect/README.md (run 2026-10-31)", read: 2026-10-31 }
  - { id: t-jip, resource: "research/tests/mp-jip-state/README.md (run 2026-10-31)", read: 2026-10-31 }
  - { id: t-addon, resource: "research/tests/ace-optional-addon-start/README.md (run 2026-10-31)", read: 2026-10-31 }
  - { id: smoke, resource: "research/tests/harness-smoke/README.md (run 2026-10-31, Arma 3 2.22.154089 Stable)", read: 2026-10-31 }
  - { id: msmoke, resource: "research/tests/manual-smoke/README.md (run 2026-11-01, Arma 3 2.22.154089 Stable)", read: 2026-11-01 }
---

# Running Arma 3 tests without a person

The engine tests in `research/tests/` run on the Windows machine with Arma 3 and a dedicated server that the implementation loop drives[^plan]. The mod's own integration and end-to-end tests and the acceptance suite need the same machine. This file answers three questions for all of them: what the machine needs installed, how a script starts the game, and how a script runs a test and reads its result.

## 1. The test machine

The machine is a cloud Windows 11 virtual machine: 8 logical processors of an AMD EPYC 9354, 16 GB of memory, an NVIDIA RTX 2000 Ada beside a Red Hat QXL display adapter, and one disk, `C:`[^machine]. Steam is installed at `C:\Program Files (x86)\Steam` with one library folder on `C:`[^machine]. Arma 3 with the Global Mobilization and S.O.G. Prairie Fire creator DLC takes 113 GB there, and 193 GB stay free for RHS, CUP and 3CB[^machine].

What follows from that `(inference)`:

- Memory is the limit on how many machines one test can run. A dedicated server and two full game clients fit; more players than that are headless clients (section 3).
- Frame rates measured here can be compared with each other, not with a player's PC or a rented server. `rope-count-performance` reports relative costs only.
- A cloud machine may stop rendering, or shut down, when nobody is connected to it. With a person connected through Shadow PC, a game window renders, takes mouse and keys, and plays sound[^msmoke], so the in-game checks can be done on this machine. Whether it keeps rendering with no session open is not known (see Open questions).
- **Steam must be running and logged in.** Started without the Steam client, `arma3_x64.exe` exits at once with code 53 and Steam starts the game through the launcher instead[^msmoke]; after a restart of the machine, Steam is started before any run.

## 2. What to install

| What | Steam app or Workshop ID | How | Needed by |
|---|---|---|---|
| Arma 3 | app 107410 | Steam client, on an account that owns it | everything |
| Arma 3 dedicated server (`arma3server_x64.exe`) | — | ships in the Arma 3 game folder; app 233780 is not needed on this machine[^machine] | every dedicated and headless-client test |
| CBA_A3 | 450814997[^r09] | Workshop subscription | the mod (CMP-01), most tests |
| ACE3 | 463939057[^r09] | Workshop subscription | ACE tests and the ACE compatibility addon |
| Animated Grenade Throwing | 2935338016[^r10] | Workshop subscription | `throw-mod-hook` |
| RHS (AFRF, USAF, GREF, SAF) | 843425103, 843577117, 843593391, 843632231[^r10] | Workshop subscription, only for the tests that use them | `gl-40mm-magwells`, `edge-probe` |
| CUP Weapons, CUP Terrains Core | 497660133, 583496184[^r10] | as above | `gl-40mm-magwells`, `edge-probe` |
| 3CB Factions, 3CB BAF Weapons | 1673456286, 893339590[^r10] | as above | `gl-40mm-magwells`, `edge-probe` |
| HEMTT | v1.23.1[^hemtt-rel] | GitHub release or winget package `BrettMayson.HEMTT` | building the mod and the test addons |
| Git for Windows | — | already installed; `C:\Program Files\Git\cmd` is on the machine PATH[^machine] | the repository |

Notes on the table:

- **SteamCMD is not the way in.** The dedicated server cannot be downloaded with SteamCMD's anonymous login; a named account is needed, and Steam Guard then stands in the way of an unattended login[^steamcmd] `(unconfirmed)`. Guides disagree on whether that account must own Arma 3[^steamcmd]. The Steam client on this machine is already logged in, so the server and Workshop items come through it.
- **Workshop items are subscribed in Steam, not by the build.** `hemtt launch` loads Workshop mods by ID but does not subscribe to them; that is done in Steam[^hemtt-launch].
- **Arma 3 Tools is not needed** `(inference)`: HEMTT builds and signs PBOs itself; Arma 3 Tools only adds BI's binarize, which HEMTT uses when asked with `-b`[^hemtt-launch].
- **Python is not needed** `(inference)`: the machine has none, only the Microsoft Store alias[^machine], and Windows PowerShell 5.1 is enough to start processes, write config files and read logs.
- **Workshop items update themselves.** A mod version can change between two runs without anyone choosing it `(inference)`, so a run records the version of every mod it loaded.
- **A Linux dedicated server** (GEN-01) is a second target that this machine does not cover without WSL2 and a logged-in SteamCMD `(inference)`.

## 3. Starting the game from a script

Every executable is started directly, never through the Arma 3 Launcher; starting it directly is what HEMTT does too[^hemtt-launch]. BattlEye stays off on the server and the clients, because BattlEye closes any second game instance[^mps].

### Singleplayer: `-autotest`

`arma3_x64.exe -autotest=<path to a config>` runs a list of missions one after another "in special mode". A mission that ends with anything other than `END1` is logged in the RPT as an `<AutoTest result="FAILED">` block with its `EndMode` and path, and if any mission failed the game returns an error level to the caller[^startup]. The config is a `class TestMissions` with one class per mission, each with `campaign = ""` and `mission` as a path; a relative path is relative to the Arma 3 folder, or to the `-profiles` folder when one is given[^startup]. The wiki advises simple worlds such as VR to keep loading short[^startup]. A mission passes with `endMission "END1"` and fails with `endMission "LOSER"`[^endmission].

On the test machine the game closes by itself after the last mission, with exit code `1` when a mission failed and `0` when all passed; a passing and a failing mission with CBA and ACE loaded took 31 s altogether[^autotest]. A mission folder anywhere on disk runs when listed by absolute path, so test missions stay in the repository[^autotest]. A pass writes nothing to the RPT[^autotest], so a test mission logs its own result lines as well as ending with `END1` or `LOSER`. The harness still stops the process itself after a ceiling, for a mission that never ends. Under `-autotest` the game does not show the warning box for an addon whose required addon is missing: it logs the warning and goes on, where a normal start waits at the box until it is clicked away[^t-addon].

### Multiplayer: a local dedicated server, clients and headless clients

The wiki's recipe for testing locality on one machine is a dedicated server with `loopback = true` and `kickDuplicate = 0` in `server.cfg`, two game instances each with `-showScriptErrors`, `-noPause` and `-window`, and BattlEye off[^mps]. `kickDuplicate = 0` is what lets several instances on one Steam account join[^servercfg]. For headless clients the server also lists `headlessClients[]` and `localClient[]` as `127.0.0.1`[^mps].

The harness writes a `server.cfg` for the run with[^servercfg]:

| Key | Value | Why |
|---|---|---|
| `loopback` | `1` | LAN only |
| `kickDuplicate` | `0` | several instances on one Steam account |
| `BattlEye` | `0` | BattlEye closes extra instances[^mps] |
| `verifySignatures` | `0` | development builds are unsigned |
| `allowedFilePatching` | `2` | clients started with `-filePatching` may join |
| `persistent` | `1` | required for `-autoInit` |
| `serverCommandPassword` | a per-run string | lets the mission shut the server down |
| `headlessClients[]`, `localClient[]` | `{ "127.0.0.1" }` | headless clients on this machine |
| `class Missions` | one class with `template` = the test mission and a `difficulty` | the mission the run loads |

It starts the server, then the clients and headless clients, each with its own `-profiles` folder and `-name`, so that each writes its own RPT[^startup]:

- **Server:** `arma3server_x64.exe -port=<p> -config=<run>\server.cfg -profiles=<run>\server -name=server -mod=<mods> -filePatching -autoInit`. `-autoInit` starts the mission as the first client would, without anyone joining; it needs `persistent = 1` and makes mission parameters return their defaults[^startup].
- **Game client:** `arma3_x64.exe -connect=127.0.0.1 -port=<p> -password=<pw> -profiles=<run>\c<n> -name=c<n> -mod=<mods> -filePatching -window -noPause -noPauseAudio -noSound -skipIntro -world=empty -showScriptErrors`. `-connect`, `-port` and `-password` join a server at start; `-world=empty` skips the main menu world; `-noPause` keeps a window without focus running[^startup].
- **Headless client:** the same connection parameters with `-client`, which launches the game as a console client[^startup]. A headless client runs scripts and remote execution but has no interface `(inference)`, so it stands in for a second machine wherever a test needs network roles and not a player's view.

The test mission sets `skipLobby = 1` in `description.ext`: a joining player bypasses role selection and receives the first available role from the mission[^descext]. Without it a script cannot get a client past the lobby. A headless client is placed the same way when the mission has a playable `HeadlessClient_F` slot[^smoke].

The run ends from inside: the server, when the test is done, calls `"<serverCommandPassword>" serverCommand "#shutdown"`; the password form of `serverCommand` works from the server without an admin login[^servercmd]. The server then exits, but the game client and headless client stay running[^smoke], so the harness stops every process it started before it returns, whether the run ended by itself or not.

The `harness-smoke` test runs this whole chain on the test machine: server mission up in 16 s, a headless client and a game client reporting to the server within 23 s of starting, shutdown, and nothing left running, in 60 s altogether[^smoke]. The mission is a hand-written `mission.sqm` with no Eden step[^smoke].

### The engine-test runner

`research/tests/run-test.ps1 -Test <folder> -Setup sp|dedicated -Clients <n> -LateClients <n> -HeadlessClients <n> -Mods <cba,ace,agt> -Define <name> -NoAutoInit` runs one engine test with both mechanisms above. It builds the mission in `%TEMP%` from the test folder's files, a generated `mission.sqm` with playable riflemen `p1`…`pN`, headless-client slots `hc1`…`hcN` and an empty helipad whose init field logs `AGHT_TEST|SERVER_UP` on the server, and `skipLobby = 1` (and any `-Define`) put in front of the test's `description.ext`. It adds two files the test calls: `aght_run.sqf` returns the setup and the client counts, and `aght_done.sqf` logs `AGHT_TEST|DONE` and ends the run (`endMission` in singleplayer, `#shutdown` on a dedicated server). It collects every `AGHT_` line and script error from every machine's RPT into `result.txt` and stops every process it started. `mp-remote-owner` runs through it in 23 s in singleplayer and about 36 s on a dedicated server with two game clients and a headless client[^t-owner].

On a dedicated server the mission steers the game clients by logging on the server: `AGHT_TEST|START|p2` starts (or restarts) the client named `p2`, and `AGHT_TEST|KILL|p2` ends its process, which the server sees as a crash about 15 s later[^t-dc]. Clients beyond `-Clients` start only when asked, which is how a test has a player join in progress. A client's name is its profile name (`name player`); the slot it takes is the first free one, so a test finds players by name, not by slot.

A test addon is named in `-Mods` as `<test folder>/<addon>`, for example `hook-projectile/aght_t08`: the runner builds `research/tests/<test folder>/addons/<addon>` with HEMTT in a throwaway project under `%TEMP%` and loads the result. HEMTT needs a `version` table with `git_hash = 0` outside a git repository, and a `$PBOPREFIX$` file in the addon. A test folder with a `mission/` subfolder uses it as the mission.

**Manual mode.** `run-test.ps1 -Manual` serves the in-game checks a person does at the screen. The game clients start with sound, the mission gets `enableDebugConsole = 2`, `aght_run.sqf` returns `manual` true, and `aght_done.sqf` only logs `AGHT_TEST|DONE`, so the mission stays up after its script is done. A test then runs its `manual.sqf`, which adds scroll actions for what the person triggers (put me on the rope, switch the hold method, make me unconscious); every use of one logs `AGHT_MANUAL|<player>|<action>`. The runner's `aght_manual.sqf` holds the two helpers a test needs for that: `AGHT_fnc_manualAction` adds a logged scroll action, `AGHT_fnc_onServer` runs code on the server. A manual run has no ceiling unless `-CeilingSec` is given. It ends when the game exits (singleplayer), when the server or every game client exits (dedicated), or when `run-test.ps1 -Stop` is run. It then stops every process it started and writes `result.txt` as an unattended run does. Tests without a `manual.sqf` run their own script as usual, and stay up after it. In a mission whose `CfgRemoteExec` whitelists functions (`mode = 1`), the debug console ran nothing in multiplayer (test `mp-action-presence`), so such a test gives the person scroll actions instead of console lines.

What the runs taught about the setup:

- **`-autoInit` makes every client join in progress.** The server starts the mission before anyone is in, so `didJIP` is true for every client[^t-jip]. A test that needs a client present from the start runs with `-NoAutoInit`: the server waits in the lobby (it logs `sessionID:` when up), the first clients join, and the mission starts with them in[^t-jip]. Mission time then stays at 0 for about a minute after the start, so a wait counted in mission time is held up that long[^t-jip].
- **A slot must be free to join again.** With `disabledAI = 1` and no respawn, a client that left could not get back into the mission; with base respawn it rejoined in under 20 s[^t-dc].
- **A headless client runs `initPlayerLocal.sqf`**, so a test that sends something from `initPlayerLocal.sqf` sends it from headless clients too[^t-owner].
- **`CfgFunctions` names are final.** A helper defined in a test script must not reuse the name of one of the test's functions.
- **A server stuck at a start-up warning stays up.** A missing required addon stops a dedicated server at its warning with the process still running, so the runner waits out its whole ceiling before giving up[^t-addon]. `-CeilingSec` keeps that short for runs where a hang is the expected result.

### HEMTT's part

`hemtt launch` builds a development version of the mod and starts `arma3_x64` with the configured Workshop mods, DLC, startup parameters and an optional Eden mission; `-i` starts several instances[^hemtt-launch]. It does not start a dedicated server[^hemtt-launch]. HEMTT therefore builds the mod, and the harness starts the processes, using the build HEMTT left behind.

## 4. Running a test and reading the result

**Results go to the RPT.** Each instance writes its RPT under its own `-profiles` folder[^startup]. A check writes one line per result with `diag_log`, with a fixed prefix the harness can find, and the server writes a last line when the run is done `(inference)`. The harness reads the RPTs while the game runs, waits for the last line with a ceiling rather than a fixed sleep, then writes one summary per run: the checks, their results, the game version and the mod versions. Script errors shown by `-showScriptErrors` also land in the RPT and count against the run[^mps].

**Actions are called, not pressed.** A test calls the code an action or keybind runs, instead of sending key presses to a window `(inference)`. The key press itself (CTL-01, CTL-02) is part of the in-game checks the user does.

**A running game can take commands.** With `-filePatching` the game loads unpacked data from disk[^startup], and `loadFile` reads text files whose extension is in `allowedLoadFileExtensions`, where `sqf` and `txt` are allowed[^servercfg]. A development-only addon that reads a command file every fraction of a second, runs what it finds on the machine it names, and logs the result, would let a script run any code in a live session without restarting it `(unconfirmed)`: the `loadFile` page could not be read, so the path rules for a file outside a mod folder are open. This addon never ships with the mod.

## 5. What the engine tests need

Every test README today has a person place units in Eden, save the scenario and type into the debug console[^tests]. To run unattended, each needs a mission that creates its own units and objects in script, ends itself with `END1` or `LOSER` or a shutdown, and a short manifest: singleplayer or dedicated, how many game clients and headless clients, which mods, and which result lines it must write.

| Test | Setup in its README | Mods | Visual part for the user |
|---|---|---|---|
| ace-optional-addon-start | dedicated | CBA, ACE | no |
| ai-hearing | singleplayer | ACE | no |
| eden-edge-warning | Eden, dedicated, Zeus | CBA | Eden banner |
| edge-probe | singleplayer, dedicated | RHS, CUP, 3CB | no |
| gl-40mm-magwells | singleplayer | RHS, CUP, 3CB | no |
| grapple-gun-no-ammo | singleplayer, dedicated, 2 clients | ACE | partly |
| hook-ground-item | dedicated, 2–3 clients, JIP | ACE | inventory pickup |
| hook-projectile | singleplayer, dedicated, 2 clients | ACE | no |
| mp-action-presence | singleplayer, hosted, dedicated, JIP | — | action menu |
| mp-claim-race | dedicated and hosted, 2 clients | — | no |
| mp-disconnect | dedicated and hosted, 2 clients | — | no |
| mp-jip-state | dedicated, JIP | CBA | no |
| mp-remote-owner | singleplayer, hosted, dedicated, 2 clients | — | no |
| mp-zeus-identity | dedicated and hosted, 2 clients | — | no |
| player-hold-methods | singleplayer, dedicated, 2 clients | — | smoothness, animations |
| player-leaves-rope | singleplayer | ACE | partly |
| rope-break | singleplayer | ACE | no |
| rope-count-performance | dedicated | — | no |
| rope-hang-and-rest | singleplayer | — | how the rope hangs |
| rope-mp-sync | dedicated, JIP | — | drift as seen |
| stamina-on-rope | singleplayer | ACE | no |
| throw-mod-hook | singleplayer, dedicated | CBA, ACE, AGT | no |
| vanilla-config-values | singleplayer | CBA, ACE | no |
| weapons-on-rope | singleplayer | ACE | no |

The setups are read from each README's text[^tests]. A **player-hosted** server needs a game client started with `-host`[^startup] that loads the mission without a person in its lobby; no source read here says how `(unconfirmed)`. A **join in progress** is a client started after the server's mission is running, which the harness can do by starting it late `(inference)`.

## What this means for the spec

- **GEN-01**: the acceptance suite runs singleplayer through `-autotest` and dedicated through a local server with `loopback`, `kickDuplicate = 0` and BattlEye off. Hosted is open (see below). A Linux dedicated server needs its own machine or WSL2.
- **CMP-01, CMP-05**: runs load CBA and, separately, CBA with ACE, from Workshop subscriptions; each run records mod versions because the Workshop updates them.
- **CTL-01, CTL-02, and every story whose result is a look or a feel**: these stay in-game checks for the user. A check calls the action's code and asserts its effect, not the key press.
- **`spec/07-tech-stack.md`** (not yet written) should name: HEMTT as the build, the harness folder and its one command per mode, the RPT result-line format as the contract between a test mission and the harness, and the rule that the harness stops every process it started. The harness serves research tests, the backend developer's tests and the acceptance suite, so it belongs outside `acceptance/` and outside the mod's addon folders.
- **`research/tests/`**: each README's Eden setup and console steps become a scripted mission plus a manifest before it can run unattended.

## Open questions

- How is a player-hosted server started and its mission loaded without a person in the lobby? `-host`[^startup] starts it; nothing read here shows the rest.
- On the server, `remoteExecutedOwner` read `0` for a headless client's `remoteExecCall` and the client's own ID for a game client's, in one run[^smoke]. If that holds, an owner check that compares `remoteExecutedOwner` with the sender's unit treats headless clients differently. `mp-remote-owner` settles it.
- Which paths can `loadFile` read with `-filePatching` from outside a mod folder? Decides whether the command-file loop in section 4 works as described. The `loadFile` page could not be read.
- Does the machine keep rendering a game window when nobody is connected to it, and does it shut down when idle? A game client joined and ran while a remote session was connected[^smoke], and a person connected through Shadow PC saw, used and heard a manual run[^msmoke]. On 2026-11-01 the machine switched off twice during manual runs, for a reason not known, and came back with `%TEMP%` empty, so a run folder does not outlive the machine; results worth keeping are copied into the repository.
- Can SteamCMD fetch the dedicated server anonymously? Only community guides were read, and they disagree on ownership[^steamcmd]. Not needed while the Steam client is logged in.
- The live wiki returns HTTP 403 and the Wayback Machine rate-limited part of this reading; the Dedicated Server, Headless Client and `loadFile` pages are still to be read.

[^startup]: https://web.archive.org/web/20250409101407/https://community.bistudio.com/wiki/Arma_3:_Startup_Parameters (oldid 373124)
[^mps]: https://web.archive.org/web/20250416054121/https://community.bistudio.com/wiki/Multiplayer_Scripting (oldid 370893)
[^servercfg]: https://web.archive.org/web/20250409014848/https://community.bistudio.com/wiki/Arma_3:_Server_Config_File (oldid 370737)
[^descext]: https://web.archive.org/web/20250510031952/https://community.bistudio.com/wiki/Description.ext (oldid 373282)
[^servercmd]: https://web.archive.org/web/20250405033726/https://community.bistudio.com/wiki/serverCommand (oldid 370059)
[^endmission]: https://web.archive.org/web/20231215041425/https://community.bistudio.com/wiki/endMission (oldid 338926)
[^hemtt-launch]: https://hemtt.dev/commands/launch
[^hemtt-rel]: https://api.github.com/repos/BrettMayson/HEMTT/releases/latest (tag v1.23.1, published 2026-10-25)
[^steamcmd]: https://www.renode.space/blog/steamcmd-login-and-steam-guard; https://billet.gg/guides/arma-3-dedicated-server-steamcmd
[^machine]: The Windows test machine, inspected with PowerShell, 2026-10-31, before and after Arma 3 was installed
[^tests]: research/tests/
[^plan]: research/00-plan.md
[^r09]: research/09-cba-and-ace.md
[^r10]: research/10-throw-mods-launchers-buildings.md
[^autotest]: research/tests/autotest-smoke/README.md (run 2026-10-31, Arma 3 2.22.154089 Stable)
[^t-owner]: research/tests/mp-remote-owner/README.md (run 2026-10-31)
[^t-dc]: research/tests/mp-disconnect/README.md (run 2026-10-31)
[^t-jip]: research/tests/mp-jip-state/README.md (run 2026-10-31)
[^t-addon]: research/tests/ace-optional-addon-start/README.md (run 2026-10-31)
[^smoke]: research/tests/harness-smoke/README.md (run 2026-10-31, Arma 3 2.22.154089 Stable)
[^msmoke]: research/tests/manual-smoke/README.md (run 2026-11-01, Arma 3 2.22.154089 Stable)
