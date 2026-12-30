---
type: Documentation
title: The 40mm grapple round
description: "How the 40mm grapple round is loaded and fired from a grenade launcher, how the mod finds and decides its hook, how far it flies, and how the launchers' sights stand to where it lands."
---

# The 40mm grapple round

The round is a hook fired from a 40mm grenade launcher. From its launch on it is a hook as every other: the code of the thrown hook finds it, draws it, follows it and decides it (`docs/thrown-hook.md`), and its rope is a rope as every other (`docs/placed-rope.md`), with source `40mm`. What the round adds is its magazine, its launchers and its speed (GL-01, GL-02).

## The round

`agh_40mm` is a magazine of one round, a child of the game's `1Rnd_HE_Grenade_shell`, in `addons/items`. It weighs 3 kg (mass 66), its rope is `agh_ropeLengthRound` long, 100 m by default, and it gives back itself (`agh_gives`). Display name "40 mm Grapple Round (100 m)", short "40 mm Grapple". Where it lies in the world it shows its own model, `data/round.p3d`, and its picture is `data/ui/gear_40mm_ca.paa` (`docs/assets.md`).

It fires `agh_ammo_40mm`, a child of the thrown hook's `agh_ammo_hook`: the same harmless projectile with no air friction, no explosion and no camera shake (SIG-01). It differs in what AI notice of the shot, the values of the game's own 40mm grenade, as the launcher's shot is as loud as ever.

## The launchers

The round is in two magazine wells, each with an array `agh_rounds` of its own: `CBA_40mm_M203`, CBA's for single 40mm rounds, and `UGL_40x36`, the game's. No launcher is changed. Every launcher of the game takes at least one of the two, the MX 3GL's `GL_3GL_F` among them, in which it is one round where the game's magazines hold three. No well for several rounds and none of the GP-25 family holds it. `backend/gun/GL-01-the-round-fires-from-every-launcher-at-its-own-speed` asks the game which muzzles take it.

The player loads it as any 40mm grenade, by the reload key or by dragging it onto the launcher, and the engine fires it with the launcher's own sound and animation.

## Its flight

`agh_fnc_thrown`, on the shooter's machine, sets the hook out along the way the launcher sent it, from the muzzle, at the launch speed setting `agh_40mmSpeed`, 22.1 m/s by default, whatever the launcher's config says. At the default a round fired at 45° touches flat ground 51.5 m from the muzzle, from the EGLM and the MX 3GL alike, and one fired straight up from the MX 3GL rises 25.1 m above it; at 30 m/s a round fired at 20° touches 63.6 m off.

The bare hook and the loose rope behind it are the thrown hook's (ROPE-11).

## The server's decision

The server notes the shot with the source `40mm` as it sees it, and takes one landing report for it. The hook must have been able to fly from the reported muzzle to where it touched at no more than the launch speed of its source, which `AGH_LAUNCH_SPEED` in `addons/main/script_macros.hpp` names for the hand, the gun and the round alike: so a landing a shot of the gun could reach and one of the round could not is a miss (AUTH-03). After that its hook catches or lies, its rope is laid, and a retrieval or a pick-up gives the round back, by the code of every other hook (GL-02, RET-01).

## The launchers' sights

The sights of the EGLM and the MX 3GL have marks of 50 to 400 m, set for the game's own grenades, which these launchers fire at 75 m/s, and the mod changes nothing of them. A mark tilts the launcher up from the line of sight. The round is some 3.4 times slower than a grenade, so it falls far short of the mark. Standing on flat ground, for the EGLM, with the MX 3GL's in brackets:

| Mark | Launcher over the line of sight | Laid on ground at the mark's distance, the round lands at | It lands on the ground the mark is laid on when that is |
|---|---|---|---|
| 50 m | 2.1° (1.5°) | 12 m (11) | less than 5 m off |
| 75 m | 3.3° (2.7°) | 14 m (13) | less than 5 m off |
| 100 m | 4.4° (3.8°) | 15 m (14) | 5 m off (4) |
| 150 m | 6.8° (6.2°) | 18 m (17) | 10 m off (9) |
| 200 m | 10.3° (9.7°) | 22 m (22) | 17 m off (16) |
| 250 m | 13.6° (12.9°) | 27 m (26) | 22 m off (21) |
| 300 m | 17.0° (16.4°) | 31 m (31) | 28 m off (27) |
| 350 m | 21.8° (21.1°) | 37 m (36) | 34 m off (33) |
| 400 m | 26.5° (25.8°) | 42 m (41) | 40 m off (39) |

The angles are read in the game, between the player's view with the sight up and the launcher (Katiba GL and MX 3GL). The landings are worked out from them with the round's speed and its muzzle's 1.3 m over the ground, by the flight without drag that the shots above keep. The round reaches 50 m only fired at 38° or more above level, which no mark gives.
