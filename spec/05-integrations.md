---
type: Specification
title: Integrations
description: "How arma-grappling-hook uses CBA, which it requires, how it uses ACE3 when present without failing when absent, how it works with Animated Grenade Throwing, and how it stays out of Enhanced Movement Rework's way."
status: stable
generated: { by: "claude-code/writer", at: 2026-11-01T21:00:00+01:00 }
verified: [{ by: "human:casvanluijtelaar", at: 2026-11-01T21:52:53+01:00 }]
---

# Integrations

Versions are those released on 2026-11-01, looked up for `07-tech-stack.md`: CBA_A3 v3.19.0, ACE3 v3.21.2, Animated Grenade Throwing's Workshop update of 2026-02-20, Enhanced Movement Rework's Workshop update of 2024-02-01, Arma 3 2.22.

## 1. CBA (required)

CBA_A3 v3.19.0 or later is a hard dependency (CMP-04). It requires Arma 3 2.20 or later. The mod uses these parts of it, through their public API only:

| CBA part | Used for | Rule |
|---|---|---|
| Settings | Every setting of CFG-01, CFG-02 and CFG-03. | Each setting is global, so the server's value always overrides the client's. Settings are registered at pre-init on every machine so they show in the editor. An admin sets them on the server tab of the settings menu or in a server settings file. A change takes effect for the next action; nothing already up changes. |
| Keybinds | Climb up, climb down, slide, let go, climb over (CTL-01); move left, move right (CLB-11) and push off (CLB-12). | Registered on machines with an interface. Climb up, climb down, slide, move left and move right set a held flag on key down and clear it on key up; the movement runs every frame while the flag is set. A key acts only while the player is on a rope; otherwise it passes through to the game. On a rope the player's own keys for the primary weapon and the sidearm switch to that weapon (CLB-03), which the mod reads in the hold, since the game's own switch waits for a still rope pose to end. |
| Extended event handlers | Pre-init compilation of every function, post-init set-up, the fired handler on soldiers that sees a vanilla or ACE throw (section 4), player events that re-add the player's own actions after a respawn or unit change (CTL-03). | Functions are compiled at pre-init, so the join-in-progress queue, which runs before post-init, finds them. |
| Magazine wells | `CBA_40mm_M203` for the 40mm grapple round (GL-01). | The round is added to the well; no launcher is changed. |
| Macros | The mod's scripts and config include CBA's common macros. | Including them makes those parts GPL-2.0 (GEN-03). |

CBA events carry no sender, so no request the server must authorise by sender travels as a CBA event (`06-non-functional-requirements.md`, AUTH-02).

## 2. ACE3 (optional)

The mod works with and without ACE3 v3.21.2 (CMP-01). Every piece that names an ACE class, function, event or config entry lives in one addon of the mod that requires ACE and is skipped by the game when ACE is missing (`skipWhenMissingDependencies`). No other addon of the mod calls ACE. Config values that only ACE reads, such as throw torque on the hook's ammunition, may sit in the core, because the game ignores them without ACE.

| ACE part | What the mod does | Requirement |
|---|---|---|
| Interaction menu | Adds get on, retrieve, place hook, climb over and "Pick up hook" as ACE actions on the mod's classes (the anchor's class, the ground holder of a missed hook, the player's self actions), defined per class on every client, never on single objects from one machine, so a player who joins in progress has them. | CTL-02, CTL-03 |
| Unconscious state | Reads it through the game's life state, which ACE also sets, so one check covers both. Listens to ACE's unconscious event as a faster trigger when ACE is loaded. Releases the player itself: neither the engine nor ACE takes a held player off a rope. | CLB-05 |
| Advanced throwing | The thrown hook is a magazine of the game's throw weapon, so ACE lists it as a throwable. ACE's throw raises no engine fired event; the mod sees it through CBA's fired handler, which ACE calls. A hook ACE has primed in the hand is not yet thrown (section 4). | THR-01, CMP-02 |
| Grenade pick-up | ACE offers to pick up grenade-class projectiles on the ground. A missed hook is replaced by a hook item in a ground holder, which ACE offers only to drag, so ACE's pick-up never takes it. The mod adds its own "Pick up hook", for a hook the grapple gun fired as for every other. The loose rope beside it offers nothing (ROPE-11). | THR-03, GUN-04 |
| Advanced fatigue | With ACE fatigue on, ACE turns the game's stamina off, so the rope states' stamina values of CLB-04 do nothing and the mod blocks nothing; ACE counts a climber, who touches no ground, at rest, so climbing costs no ACE reserve, by hand or by the grapple gun's motor. Draining ACE's reserves is DEF-02. | CLB-04, GUN-07 |
| Crew-served weapons | No object of the mod is a static weapon, so ACE's crew-served weapon system never acts on one. | ROPE-08 |
| UI group bar | No action is in the commanding menu, which ACE's group bar can hide. | CTL-03 |

A server without ACE that loads the mod starts and loads its mission; a client without ACE starts without a warning box. Both log one "skipped" line for the ACE addon (CMP-01).

## 3. Animated Grenade Throwing (optional)

Animated Grenade Throwing replaces the throw with its own animations and launches the grenade by script. It raises no fired event of any kind, not the engine's and not CBA's, and creates the projectile at the hand when the throw is initiated. Its only documented way in for a modded grenade is its CBA setting "External scripts for grenades", a list of magazine classes, each with a script to run after the throw. The mod cannot fill that list from its own config.

So, by the user's decision:

1. The hook is a magazine of the game's throw weapon with a grenade-family ammunition, so Animated Grenade Throwing can select and throw it.
2. The mod ships the script that list needs, one entry per thrown-hook class, and DOC-01 gives the admin the exact text to paste into the setting.
3. With the entry, a hook thrown with Animated Grenade Throwing is found by that script, followed until it touches, and decided as PR-04 says (CMP-02).
4. Without the entry, the mod looks for its own hooks near the thrower, waits until one leaves the hand, detached and moving, and follows it from there, so no hook is lost (CMP-02).

Animated Grenade Throwing's own grenade pick-up does not offer a missed hook, which is a hook item in a ground holder (THR-03).

## 4. How the mod finds its own thrown hook

A thrown hook must be found however it was thrown. The paths, in the order the mod uses them:

| Throw | What the game raises | How the mod finds the hook |
|---|---|---|
| Vanilla throw, with or without ACE or Animated Grenade Throwing loaded | Engine fired events, CBA's fired handler | CBA's fired handler on the thrower's machine. |
| ACE advanced throw | CBA's fired handler, ACE's own events; no engine event | CBA's fired handler. |
| Animated Grenade Throwing's throw, with the admin's entry | Nothing but the entry's script | The entry's script. |
| Animated Grenade Throwing's throw, without the entry | Nothing | Looking for its own hooks near the thrower. |

A path that sees a hook still held at the hand (ACE's primed throw, Animated Grenade Throwing's initiate) waits until the hook leaves the hand, detached and moving, before following it and before tying its loose rope to it (ROPE-11). Only the thrower's machine follows the hook and reports its landing.

## 5. Enhanced Movement Rework (alongside)

Enhanced Movement Rework lets players walk on and climb over objects. It blacklists ropes by default. The mod works alongside it where it can (CMP-06):

- The mod's ropes and anchor objects are never surfaces it walks or climbs on: the drawn rope is local objects of the mod's rope pieces, which have no solid (C4), which a check with that mod loaded proves it leaves alone, and the anchor has no geometry to stand on.
- A player held on a rope stays on it whatever that mod does with their feet (CLB-10).
- The mod's default keys avoid Shift+V and Alt+V, which Enhanced Movement Rework takes, and V and Shift+X, which a vault mod widely run beside it takes, but for push off, whose default is the player's own jump key, V in the game's default preset (CLB-12). It acts only on a rope, where the press pushes off and does not vault.

Where a conflict cannot be met, the documentation names it.

## 6. What the mod does not integrate with

RHS, CUP and 3CB are later work (CMP-03, DEF-01). Other rope, rappelling and zipline mods are out of scope.
