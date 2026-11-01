---
type: Research
title: Proposed defaults and gaps in the spec
description: "The defaults the research proposes for every tunable value, every hole it found in the client requirements and user stories with a recommendation, and the decisions the spec needs from the user."
status: stable
generated: { by: "claude-code/research", at: 2026-10-31T01:00:00+01:00 }
sources:
  - { id: r01, resource: "research/01-advanced-grappling.md", read: 2026-10-31 }
  - { id: r02, resource: "research/02-competing-mods.md", read: 2026-10-31 }
  - { id: r03, resource: "research/03-player-complaints.md", read: 2026-10-31 }
  - { id: r04, resource: "research/04-engine-ropes.md", read: 2026-11-01 }
  - { id: r05, resource: "research/05-engine-player-on-rope.md", read: 2026-11-01 }
  - { id: r06, resource: "research/06-engine-multiplayer.md", read: 2026-11-01 }
  - { id: r07, resource: "research/07-engine-edge-detection.md", read: 2026-11-01 }
  - { id: r08, resource: "research/08-engine-projectiles-and-sound.md", read: 2026-11-01 }
  - { id: r09, resource: "research/09-cba-and-ace.md", read: 2026-11-01 }
  - { id: r10, resource: "research/10-throw-mods-launchers-buildings.md", read: 2026-11-01 }
  - { id: r11, resource: "research/11-real-equipment.md", read: 2026-10-31 }
  - { id: r12, resource: "research/12-rules-and-licenses.md", read: 2026-10-31 }
  - { id: user, resource: "human:casvanluijtelaar, decisions recorded in research/00-plan.md", read: 2026-10-31 }
---

# Proposed defaults and gaps in the spec

This file draws conclusions from the other research files. Every default here is `(inference)` from the sources it cites; most wait on an engine test in `research/tests/` before they hold. The climbing and motor speeds in section 1 were checked in game by the user, and section 4 includes what the user saw in the in-game checks of 2026-11-01; nothing else here has been checked in game.

## 1. Proposed defaults (CFG-01, CFG-03, ITM-02, ITM-03)

All values are server settings unless marked fixed. Real-world ranges come from topic 11[^r11]; engine limits from topics 4 and 8[^r04][^r08].

| Setting | Default | Basis |
|---|---|---|
| Thrown hook reach, horizontal / vertical | 15 m / 8 m | No source measures a hook throw; a 0.9 kg grenade reaches 25 m on the flat[^r11]. Weakest number here. |
| Rope length, short / long (thrown hook, 40mm round, placed hook) | 15 m / 30 m | Issued military ropes are 45–50 m; a split at about a third and two thirds of that[^r11]. The engine allows 0.5–100 m[^r04]. |
| 40mm round reach | the rope length | No real 40mm grapple round exists, so the rope length is the only limit (ROPE-02)[^r11]. |
| Grapple gun maximum range | 40 m | Real pneumatic launchers with climbing rope reach 30–50 m up, 70–110 m across[^r11]. One range, measured as straight distance to the anchor[^r08]. |
| Grapple gun line length | equal to its maximum range | The gun leaves no rope (GUN-03), so the line only has to reach. |
| Hand climb up | 0.3 m/s | USMC rope-climb test: 0.2 m/s passes, 0.6 m/s is full marks[^r11]. The user found it right in game[^r05]. |
| Hand climb down | 0.5 m/s | No source (inference)[^r11]. The user found it right in game[^r05]. |
| Slide down | 3 m/s | No source (inference)[^r11]; a fall from 2 m, about 6 m/s at landing, does no damage, and from 3 m starts to hurt the legs[^r05], so 3 m/s at the bottom is safe `(inference)`. The user found it right in game[^r05]. |
| Motor speed | 1.0 m/s | Real powered ascenders run 0.4–1.1 m/s[^r11]. 1.0 m/s rather than the 0.66 m/s mid-range, so the motor is "much faster than climbing" (GUN-02) at three times the hand climb. The user found it right in game, and faster[^r05]. |
| Load factor on hand climb | speed × (1 − load share), floor 0.3 | No source quantifies it[^r11]; the engine exposes `load`[^r05]. Design choice. |
| Rope limit per server | 20, editor and Zeus ropes included | No documented cost[^r04]; rope cost grows with length and count[^r03]. 100 still ropes cost nothing visible under the test machine's frame-rate caps[^r04], so 20 is a design choice, not an engine bound. |
| Item weight: thrown hook / placed hook, short / long | 1.6 kg / 3.0 kg | Hook 0.8 kg plus 9 mm rope at 55 g/m or 11 mm rope at 75 g/m[^r11]. |
| Item weight: 40mm grapple round, short / long | 1.1 kg / 2.5 kg | 0.25 kg round plus the same ropes (inference)[^r11]. |
| Item weight: grapple gun | 5 kg | Real launchers weigh 4.4–7.2 kg[^r11]. |
| Edge: top | facing up (normal z ≥ 0.8), at least 0.15 m deep | Proposal[^r07]. The proposed finder found 4 of 13 vanilla edges in test `edge-probe` and must be reworked before these numbers are judged[^r07]. |
| Edge: drop | nothing within 1.5 m below the lip | Proposal[^r07]. |
| Room to climb over | clear box 1.0 m high × 0.8 m deep × 0.6 m wide | Proposal[^r07]; Enhanced Movement Rework uses a 0.5 m ceiling ray and side rays 0.3–1.7 m above the edge[^r02]. Final sizes follow the climb-over animation[^r05]. |
| Launch and landing sound, heard by players | up to about 50 m | A silent pneumatic launcher measures 63–67 dB at 50–100 m[^r11]. |

Arma's `mass` unit has no documented conversion to kilograms[^r08]; the spec gives weights in kilograms and the tech stack names the conversion. The game gives reference values (a hand grenade has `mass` 10)[^r08] but no kilogram scale.

## 2. Gaps in the requirements and stories

Each gap names the ID, what the research found, and a recommendation.

### Decided by the user, to write into the spec

- **CMP-04**: says "works alongside CBA". CBA is required[^user], at v3.19.0 or later[^r09]. Rewrite as "requires CBA".
- **GEN-03**: the mod is released under GPL version 2, the only version that fits CBA's GPL-2.0-only macros compiled into the mod[^r12]. The release contents (license text, notices, source availability, vendored CBA and ACE3 headers, credit) go in `spec/07-tech-stack.md`[^r12].
- **Name**: "arma-grappling-hook" is a working name[^user]. The spec must not depend on it, and the release name must not read as an official Bohemia or ACE product[^r12].

### Holes the research found

- **ROPE-03 / US-025**: no definition of an edge. Use the edge numbers in section 1 as server-setting defaults (section 3), and the rejection list (flat face, open ground, slope, vehicle, unit, tree, bush, fence) as acceptance cases[^r07].
- **CLB-08 / US-023**: no definition of "room to climb over". Use the box in section 1[^r07].
- **CLB-01 / CLB-02 / CLB-05**: players' most reported fault in rope mods is falling off or losing the rope while conscious[^r03]. Add: a conscious player who has not let go never leaves the rope, whatever touches their feet and under server load. A player who goes unconscious or dies is released by the mod at once: the engine keeps the unit attached, so the body is drawn broken or stretched, and a player who wakes still attached is stuck at the hold point[^r05].
- **ROPE-06 / US-032**: engine ropes can break by overstretch by the wiki, though a 7.5 t load, a demolition charge and 30 rifle bullets broke none in test `rope-break`[^r04]; mods have handled breaks badly[^r03]. Add: if the engine breaks or deletes a rope anyway, the player on it falls as if they let go, and the rope's state is cleared so nothing stays blocked. Whether the mod puts the rope back up is a spec choice.
- **ROPE-05 / CMP-01**: a helper object in another mod became an anti-air launcher that dropped missiles under ACE[^r02][^r03]. Add: every object the mod creates is its own class, invisible where it is not the rope, carries no inventory, and is not a class other mods act on. The object a rope hangs from is simulated or attached to something: a rope on an anchor with simulation off is drawn on no machine[^r04].
- **CTL-03 / US-046**: the likely cause of Advanced Grappling's missing climb action is an action added once to the player and lost on respawn (confirmed on a dedicated server: the action is gone after respawn, test `mp-action-presence`)[^r06]. Extend CTL-03: actions survive respawn, join in progress, a mission calling `removeAllActions`, and a hidden commanding menu[^r03][^r06].
- **MP-04 / GEN-01**: servers with a `CfgRemoteExec` whitelist or BattlEye filters blocked other rope mods[^r03]. Add: the mod's remote calls are whitelisted in its own config, and the docs tell admins how a mission's own `CfgRemoteExec` imports them and which BattlEye exclusion is needed[^r06]. A blocked call never drops a player.
- **MP-01 / US-030**: players report rubber-banding on ropes[^r03]. Add: the climber's position is agreed between machines without visible jumps. A watcher saw `setPosASL` each frame as jittery, `attachTo` and `setVelocityTransformation` as smooth[^r05]. Each machine runs its own physics for a rope's free end, which lay in three places on a server and two clients[^r04]; the spec either promises less than "the same ropes" for a free end, or the mod pins both ends[^r04].
- **GEN-01**: two failure modes occur only on Linux dedicated servers: file-name case mismatches stopping the server, and custom animation config freezing AI[^r03]. Name the dedicated server, Linux included, as a supported setup (section 3), and require that custom animations do not change the states AI use.
- **CLB-03 / CLB-09**: no vanilla rope or ladder animation allows a weapon[^r05]. The user has decided a player on a rope can use their primary weapon or their sidearm (section 3). Rewrite CLB-03 to say so, and drop CLB-09's putting the primary weapon away. New animations are needed: none of the vanilla ladder states suits a rope, and in the standing pistol and rifle states a held player can only aim up and down, with no turning, sights or reload[^r05]. They are built with Bohemia's tools, which carries the Tools EULA question under the GPL[^r12].
- **CLB-04 / US-012 / US-022**: under ACE advanced fatigue, a player off the ground drains nothing and ACE has no public API to drain its reserve[^r09]. In the first version climbing under ACE costs no ACE reserve; draining it is deferred (section 3). The spec says so. GUN-07 holds under ACE without work[^r09].
- **CMP-02 / US-044**: no throw mod is named. Name ACE3 Advanced Throwing and Animated Grenade Throwing[^r10]. Animated Grenade Throwing launches grenades itself, and its only documented hook is a CBA setting a server admin fills in[^r10]; that admin step is accepted (section 3), and the docs describe it.
- **CMP (new)**: Enhanced Movement and Enhanced Movement Rework conflict with rope mods; the Rework now blacklists ropes[^r02][^r03]. Name Enhanced Movement Rework as a mod the hook works alongside, and keep default keys off its Shift+V and Alt+V, and Advanced Vault System's V and Shift+X[^r02].
- **GL-01 / CMP-03**: "standard 40mm rounds" is not defined. Rewrite as single-shot 40x46mm launchers that take `CBA_40mm_M203` or `UGL_40x36`, which covers vanilla and RHS[^r10]; the M32 and the GP-25 family are out (section 3). Every vanilla 40mm launcher takes both wells[^r10]; CUP and 3CB wells wait on test `gl-40mm-magwells` with those mods installed.
- **CMP-03**: "buildings of those mods" means CUP Terrains buildings in practice; RHS adds almost none[^r10]. The acceptance suite needs named buildings with expected catch results[^r07].
- **THR-01**: players did not know to cycle the throw to the hook[^r01]. The spec says how a player selects the hook for a throw.
- **THR-03 / CMP-01**: a landed hook left as a grenade-class object is offered as a grenade by ACE's and the throw mod's pick-up[^r10]. Add: a missed hook is a hook item on the ground, never a grenade. In game, ACE's pick-up took a landed test throwable, and a hook in a ground holder offered "Take" in the scroll menu and the inventory on every machine, with ACE adding only a drag[^r08][^r09].
- **SIG-01 / US-013**: "nearby" has no distance, and AI reaction is undefined. Scripted sounds do not reach AI, and neither did hook rounds up to `audibleFire` 8 nor a hook landing 5 m from a rifleman (test `ai-hearing`)[^r08]. Define the distance, and say whether AI are alerted only, or learn where the thrower is.
- **GUN-04 / US-017**: no reel-back time. The spec says how long the gun is unusable after a miss.
- **US-028**: the spec says whether firing while the hook is out gives the dry click; the recommended build gives it for free[^r08].
- **GUN-02 / CLB-05**: what happens when the grapple gun's player falls unconscious on the line. Follow CLB-05: they fall, and the line reels in (GUN-03).
- **CFG-02**: what happens to a rope already up when its item is switched off. Recommendation: it stays until retrieved, and retrieving it gives nothing.
- **CFG-03**: whether editor and Zeus ropes count towards the limit. Recommendation: they count, and the editor is told when a mission places more than the default[^r04].
- **MSN-01 / US-037**: an editor rope is created once, by the server, however many machines run the init, and survives a respawn module copying variables[^r03][^r06].
- **MSN-02 / RET-01**: whether players can retrieve a Zeus or editor rope, and what item they get. Recommendation: yes, and they get the long placed hook.
- **ITM-03**: players could not find the predecessor's item[^r01]. Each item needs a clear name and picture in the Arsenal. Test items show in the Arsenal and in an Eden crate's inventory[^r08].
- **CTL-01 / CTL-02**: while a ladder state or a held state plays, the game does not offer the scroll menu[^r05]. The rope actions are on keys and in ACE interaction, not only in the scroll menu, or the held player cannot reach them.
- **MSN-02 / US-040**: Zeus put a placed helper on the ground under the cursor, facing north, even when aimed at a roof[^r06][^r07]. The spec says how Zeus picks a roof edge and the rope's facing.
- **Not covered**: players of the predecessor asked for compatibility with Advanced Zipline and the AUR Rework, permission to repack in modpacks, and attaching stretchers to ropes[^r01]. The GPL answers repacking[^r12]; the spec decides whether the rest are out of scope.

## 3. Decisions from the user

1. The mod's own files are GPL-2.0-or-later; the release as a whole is GPL-2.0[^user][^r12].
2. GL-01 covers single-shot 40x46mm launchers in `CBA_40mm_M203` and `UGL_40x36`; the M32 and the GP-25 family are out[^user][^r10].
3. Under ACE advanced fatigue, climbing costs no ACE reserve in the first version. Draining it is a later ACE compatibility feature, deferred as `plan/deferred/02-ace-fatigue-on-the-rope.md`[^user][^r09].
4. CLB-03 and CLB-09 change: on a rope, a player can use their primary weapon or their sidearm, as Advanced Grappling allowed[^user][^r01]. No vanilla ladder state allows a weapon[^r05], and in the user's in-game check a held player in the standing pistol or rifle state could fire and aim up and down, but not turn, use the sights or reload[^r05]. New animations are needed (section 2).
5. Animated Grenade Throwing is supported through its "External scripts for grenades" setting, which the docs tell server admins to fill in[^user][^r10].
6. Dedicated servers are a supported target, the Linux dedicated server included. Enhanced Movement Rework is a compatibility target where it can be met[^user][^r03].
7. The edge and room numbers in section 1 are defaults a server admin can override (CFG-01)[^user][^r07].
8. CMP-03 is not in the first version. RHS, CUP and 3CB support is later work, in a compatibility addon if it needs one, deferred as `plan/deferred/01-rhs-cup-3cb-compatibility.md`[^user][^r10].

## 4. Tests that most change the spec

Every test in `research/tests/` has run unattended on the Windows machine, and the user did the in-game checks on 2026-11-01; each topic file cites the results. What they decided, and what is still open:

- `rope-break`: nothing tried broke a vanilla engine rope, so ROPE-06 can rest on engine ropes; a bullet known to strike a rope, and multiplayer, are untested[^r04].
- `player-hold-methods`: all three hold methods keep the player steady and feel smooth to the climber; to a watcher `setPosASL` looks jittery, so CLB-01 uses `setVelocityTransformation` or `attachTo`. No ladder state suits a rope (CLB-03, CLB-06)[^r05].
- `weapons-on-rope` and `player-leaves-rope`: a held player can fire but not turn, aim down the sights or reload; a unit that goes down stays attached and looks broken, so the mod releases it (CLB-03, CLB-05)[^r05].
- `rope-count-performance`: no measurable cost up to 100 still ropes, so the rope limit is a design choice[^r04].
- `edge-probe`: the proposed edge finder misses most vanilla edges and must be reworked before ROPE-03 and CLB-08's numbers are set; RHS, CUP and 3CB are not yet installed for the modded runs[^r07].
- `rope-mp-sync` and `rope-hang-and-rest`: a rope on an anchor with simulation off is drawn on no machine; with a simulated or attached anchor every machine draws it, but each places the free end itself. Ropes pass through roofs, walls and players (ROPE-01, ROPE-05, MP-01)[^r04].
- `mp-claim-race` and `mp-action-presence`: the unscheduled claim held (US-036), and an action added once to the player is lost on respawn (CTL-03)[^r06].
- `ace-optional-addon-start` and `throw-mod-hook`: an optional ACE addon must set `skipWhenMissingDependencies`, or a server without ACE freezes at start (CMP-01); a vanilla throw raises the same events under ACE and AGT, ACE's own throw raises no engine `Fired`, and AGT's own throw raises no fired event at all, so the mod finds a thrown hook by scanning or through AGT's setting (CMP-02)[^r09][^r10]. A client with an ACE addon that does not skip stops at a warning box (CMP-01)[^r09].
- `grapple-gun-no-ammo` and `hook-ground-item`: the fire key reaches a gun with no magazine, a gun's one-round magazine is hidden in the inventory, and a hook on the ground is taken through the scroll menu or the inventory on every machine (ITM-04, GUN-01, THR-03, GL-02)[^r08].
- `eden-edge-warning` and `mp-zeus-identity`: in Eden the helper snaps to a container's edge, warns on open ground, and is removed at mission start without an edge; `CuratorObjectPlaced` fires only on the Zeus client (MSN-01, MSN-02)[^r06][^r07].

Player-hosted setups were not run: the runner cannot yet start a hosted server unattended.

## What this means for the spec

- **All IDs above**: section 2 is the work list for the spec stage; section 1 fills CFG-01 and CFG-03.

## Open questions

- The edge and room numbers in section 1 wait on a reworked edge finder and on RHS, CUP and 3CB runs of `edge-probe`[^r07]. The other defaults are design choices the tests did not contradict.
- The Bohemia wiki could only be read through Wayback snapshots from 2020 to 2025; pages edited since need a re-read when the wiki is reachable[^r04][^r06][^r08].
- The thrown hook reach has no source at all[^r11].

[^r01]: research/01-advanced-grappling.md
[^r02]: research/02-competing-mods.md
[^r03]: research/03-player-complaints.md
[^r04]: research/04-engine-ropes.md
[^r05]: research/05-engine-player-on-rope.md
[^r06]: research/06-engine-multiplayer.md
[^r07]: research/07-engine-edge-detection.md
[^r08]: research/08-engine-projectiles-and-sound.md
[^r09]: research/09-cba-and-ace.md
[^r10]: research/10-throw-mods-launchers-buildings.md
[^r11]: research/11-real-equipment.md
[^r12]: research/12-rules-and-licenses.md
[^user]: The user's decisions, recorded in research/00-plan.md.
