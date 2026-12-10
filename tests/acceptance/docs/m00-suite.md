---
type: Documentation
title: The acceptance suite of M00
description: "How the test developer's checks of M00 build their scene, drive the placed rope as the player, read a let go and a fall's damage, which setups they run in, and what building them learned."
---

# The acceptance suite of M00

The checks in `tests/acceptance/m00/` hold M00's stories US-009 and US-064 and its requirements CLB-02, CTL-01 and CTL-02 (`plan/milestones/m00.md`). They are written from the contract alone: `spec/07-tech-stack.md`, section 6, `docs/placed-rope.md`, `docs/testing.md`, the stories and section 1 of `spec/04-functional-requirements.md`. No check reads the mod's source, and the helpers are the test developer's own library file, `tests/_lib/acceptance_m00.sqf`.

Every check is tagged `acceptance`, `acceptance-m00` and the IDs it holds the mod to, so `shakedown run --tag acceptance-m00` runs the milestone and `--tag US-009` the story with the backend's checks of it.

## The checks

| Check | Holds | Setups |
|---|---|---|
| `acceptance/m00/US-009-1-let-go-key-drops-at-once` | US-009 criterion 1: let go by the key at the rope's top, while climbing down mid-rope, and holding still 4 m up, each "at once" (below); the rope freed on the server and on every machine with a player; `agh_holderChanged` `[anchor, p1]` then `[anchor, objNull]` three times on each | `sp-*`, `dedicated-hc-*`, `dedicated-two-*` (p2 watches) |
| `acceptance/m00/US-009-2-no-damage-at-2-m` | US-009 criterion 2: no damage at all 2 m up; 6 m up, the game's own fall damage | `sp-*`, `dedicated-hc-*` |
| `acceptance/m00/US-009-3-let-go-in-the-scroll-menu` | US-009 criterion 3: "Let go of the rope" not offered with no rope, at a free rope's foot or after letting go; offered at the top and 5 m up; chosen, it drops p1 as the key does, at once and with the game's fall damage | `sp-*`, `dedicated-hc-*` |
| `acceptance/m00/US-064-1-leg-damage-from-3-m` | US-064 criterion 1: leg damage 3 m, 5 m and 9 m up, each the game's own fall's | `sp-*`, `dedicated-hc-*` |
| `acceptance/m00/US-064-2-fall-from-15-m-as-the-game` | US-064 criterion 2: 15 m up, the game's own fall, with ACE's medical where ACE is loaded | `sp-*`, `dedicated-hc-*` |
| `acceptance/m00/CLB-02-let-go-keeps-the-velocity` | CLB-02: let go while climbing down and up at 2 m/s carries that velocity on, not stopped and not flung | `sp-*`, `dedicated-hc-*` |
| `acceptance/m00/CTL-01-rope-keys` | CTL-01 for the keys M00 builds: `agh_climbUp`, `agh_climbDown` and `agh_letGo` registered with CBA under "Grappling hooks" on every machine with a player, on move-forward, move-back and Ctrl+X, none on Shift+V, Alt+V, V or Shift+X; off a rope they change nothing; on a rope climb up and climb down act while held | `sp-*`, `dedicated-hc-*` |
| `acceptance/m00/CTL-02-actions-offered-when-they-apply` | CTL-02 for the actions M00 builds: each on the player's unit, offered only when it applies, and each doing what it says when chosen | `sp-*`, `dedicated-hc-*` |
| `acceptance/m00/CTL-02-2-actions-after-respawn` | CTL-02 for a player who died and respawned: the new unit carries the actions and offers them. Singleplayer has no respawn | `dedicated-hc-*`, `dedicated-two-*` |
| `acceptance/m00/CTL-02-3-respawn-on-the-rope` | CTL-02 for a player who died on a rope 3 m up (PR-14 step 3): the server frees the rope and every machine with a player reads it free; the new unit has climb state `OFF` and `agh_onRope` null on `p1` and the server, carries the five actions, is not offered "Let go of the rope", and at the rope's foot gets on, lets go and retrieves it from the menu | `dedicated-hc-*`, `dedicated-two-*` |

`sp-*` is `sp-cba` and `sp-cba-ace`, and so on. Every check runs with ACE as well as without, since the full round before M00 closes runs the suite with ACE (`spec/07-tech-stack.md`, section 6.7), and US-064-2 is about ACE's medical. A promise about more than one machine runs in the dedicated shape it needs: the hold on a dedicated server, with the headless client present, in `dedicated-hc-*`; a second player watching the let go in `dedicated-two-*`. M00's stories name no late joiner, so no check joins one.

### What is not checked here, and why

- **Slide and climb over keys, and the menu actions of slide, climb up, climb down, climb over, move left, move right and push off** (CTL-01, CTL-02): M02 builds them (`docs/placed-rope.md`, `plan/milestones/m02.md`). Their checks come with M02.
- **ACE interaction actions** (CTL-02, CMP-01): from M10.
- **Rebinding in the game's addon controls** (CTL-01): the check holds that each key is a CBA keybind CBA finds under the mod's name, which is what the addon controls list. Opening the controls dialog and rebinding by hand is a look, the user's in G7.
- **Let go mid-swing** (CLB-02): the swing is M02's (CLB-14); the check holds the velocity of climbing up and down.
- **How a let go looks and feels**, "drops at once" as the user sees it: G7 (`plan/milestones/m00.md`, "G7 results": "Let go drops at once").

## The scene

Every check builds the same face: two `Land_VR_Block_04_F` blocks stacked at `[100, 130]` on VR, 18 m high, the south face at y = 124.75 m. p1 is put on the top at `[100, 125.6]`, facing south, and places the long hook from the scroll menu, "Place hook (30 m)"; the rope hangs down the face to the ground with its spare length coiled. p1 gets on from the top ("Get on rope" at the top, `AT_TOP`) or from the foot of the face (`[100, 123.5]`, `HOLDING`), and climbs with the keys, held down and let up with `skd_fnc_pressKey` modes `down` and `up`.

The soldier of Shakedown's mission carries a full vest, so the helper `kit` takes the rifle magazines, the grenades and the smoke grenades out before it hands out a hook: with them in, neither a second hook nor a short hook fits.

Each check registers a cleanup on p1 that lets go and retrieves any rope left, and every passing check retrieves its rope through the scroll menu itself. A check that changes a setting, `CLB-02-let-go-keeps-the-velocity`, registers the cleanup on the server that sets it back. With ACE, the helper `cleanup` sets ACE's fatal injuries for players to never for the check and back after it: under ACE's default a fall from the top of the rope can kill p1, the mission respawns it, and the respawned unit is not the one the check set up. The falls still deal their damage.

A session reset does not undo a respawn: p1 stays the new unit. So `CTL-02-2-actions-after-respawn` and `CTL-02-3-respawn-on-the-rope` each read what they hold and assert only after. Where the respawned unit is not as promised, they first have p1 leave with `skd_fnc_leave`, and the next check's reset brings p1 back as a fresh join; a respawned unit that holds the promise stays, and the checks after it run with it. A leave and a join for nothing cost 40 s, and in `dedicated-two-*` p1's join starved p2 to under 10 frames a second, which ended one execution in three `invalid` (runs `r-20261209-040234-6` and `r-20261209-040838-7`). `CTL-02-3` uses each menu action only once a wait has seen it offered, so a missing action ends as a failed assertion, not as a stopped check with the respawned p1 still in the game. Both delete p1's body once they have read what they hold: it lies where p1 died, and a unit put on it is pushed off the point, as `skd_fnc_place` found once at the rope's foot.

## Reading a let go

**At once.** US-009 says "drops me at once". The suite reads it as `spec/04-functional-requirements.md`, section 1, "Let go at once": within 0.5 s of the press or the menu choice, p1's own machine reads `agh_climbState` `OFF` and `agh_onRope` `objNull` and has p1 at least 0.1 m below where it held, timed by an `EachFrame` handler on p1's own clock from just before the key press is sent, or from when `skd_fnc_useAction` has used the menu action, since it first spends time finding it (timed on the server, one slow round trip to p1 under ACE in a dedicated session once ran the 0.5 s out before p1 answered at all); the server has `agh_holder` `objNull` within 2 s and every machine with a player reads the rope free within 3 s. The look of it, a drop with no pause, is the user's in G7.

**The velocity carried.** The helper `logStart` logs p1 every frame: time, climb state, the engine's velocity and the position. `release` reads the let go from the log: the velocity p1 moved at over its last ten frames on the rope, from positions, and over its first five frames off it, and the time gravity had on it from its last frame on the rope. The check holds the engine's velocity in the first frame off the rope between the velocity on the rope plus 0.3 m/s and that velocity less what gravity takes in the gap between the last frame on the rope and the first off it, less 0.3 m/s. A velocity read from positions in the first frames off the rope is no measure: a long frame of 0.16 s at the let go, as `dedicated-hc-cba` had once, leaves it unclear when in the frame p1 left the rope, and the positions moved 1.35 m/s off what gravity alone gives over that frame, while the engine's velocity was the climb's less one frame of gravity. The log must hold frames on the rope before the press, so the check waits for twelve logged frames before it presses.

## Reading a fall's damage

US-009-2, US-064 and CLB-02 hold the let go's damage to the game's own fall from that height. The suite reads it as `spec/04-functional-requirements.md`, section 1, "The game's own fall damage":

1. The helper `recStart` adds a `HandleDamage` handler to p1 that records, for each hit point, the damage the engine's call adds to what p1 had there, and returns what p1 had. The fall's damage is read and not dealt, so p1 lives through a 15 m fall and the session goes on. With ACE, ACE's medical still takes each call and wounds p1 by its own rules, and can leave it unconscious, so `recStart`, `recStop` and `heal` heal p1 fully with `ace_medical_treatment_fnc_fullHealLocal`.
2. p1 lets go, and lands: on the ground and slower than 0.05 m/s.
3. Three times: p1 is healed and waits until it is awake and on its feet, then is put back at the very point it let go from, at rest and on no rope, and falls the game's own way. The reference is the first of the three the let go matches, or else the middle of the three, hit point by hit point, against which a failure is reported. A let go that matches any one of the game's own falls from its point deals what the game's fall deals there: on 2026-12-10, in `sp-cba`, three of the game's own falls from 3.03 m struck the legs with 0.059, 0.092 and 0.092, a third apart.
4. `compareHits` holds the let go to the reference on the whole body (`""`), `hitlegs`, `hitpelvis`, `hitbody` and `incapacitated`, within 15 % or 0.02, and `fallPair` holds that the let go lands as fast as the middle of the three, within 0.4 m/s, from the frame log.

What the game does, measured in `sp-cba` and `sp-cba-ace` on 2026-12-09 with this handler: a fall from rest of 2 m or 2.5 m hands over no damage; from 3 m on, the legs take damage, 0.075 at 3 m, 0.21 at 4 m, 0.35 at 5 m, 0.65 at 8 m and 1.19 at 15 m. The whole body, `hitlegs`, `hitpelvis`, `hitbody` and `incapacitated` mostly repeat within 1 % fall after fall, and now and then one fall lands harder or softer, whether it is a let go or the game's own fall with no rope in it: in the full runs of 2026-12-09, a let go 3 m up struck the legs with 0.093 against 0.075, and once the game's own fall from 3.02 m struck them with 0.086 against the let go's 0.076, while the frame log showed the let go falling freely from rest all the way down. Hence the middle of three and the bar of 15 % or 0.02. The other hit points decide nothing, and the check keeps them as evidence only:

- `hitarms`, `hithands`, `hitabdomen`, `hitdiaphragm`, `hitchest` and the head's spread by up to 40 % between three of the game's own falls from one point, with no rope in the game.
- With ACE, a fall that comes after one that left p1 unconscious strikes every hit point as hard as the legs, though ACE's full heal ran and p1 stood up again: two of the game's own falls from 15 m in a row, the rope nowhere, gave `hitarms` 0.29 and then 1.19. Every fall of a check after the first can come after such a fall.

The checks also keep, as evidence, the fastest p1 fell in each fall, from the engine's velocity: a let go and the game's own fall from the same point reach the same speed (16.84 m/s from 15 m), which shows the let go adds no push of its own.

## What building the suite learned

- The checks run in a kept session and the library reloads with `shakedown reload <absolute path>`: Shakedown 0.2.1 takes a library file's path from the folder the command runs in, so from a worktree the path must be absolute.
- `shakedown exec --file` compiles the file as it is, so a probe file holds no `//` comment; a check and a library file may.
- An event's arguments that name an object are read in the check, with `skd_fnc_events`, while the object stands: the result file encodes evidence at the check's end, when a retrieved rope's anchor is gone and reads as a null object.
- The scroll menu works out the rope in reach a few times a second, so a check waits for an action to be offered with a ceiling, as `skd_fnc_expectOn` does, rather than reading it once.
- A velocity read from two frames on the rope is noisy; ten frames on the rope give the velocity the climb holds.
- A damage comparison held to a single reference fall fails now and then on the game's own spread, not the mod's: the reference is the middle of three.
- A failing step stops a check, so a check that leaves the session in a state the next check cannot use (a respawned p1) reads first, puts the session right, and asserts last.
