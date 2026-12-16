---
type: Documentation
title: The acceptance suite of M05
description: "How the test developer's checks of M05 use the climber's rifle and sidearm on the rope as the player, which engine commands stand in for the weapon keys and the mouse, how they read the climb's pace and the items' models, which setups they run in, and what goes to G7 and to DEF-07."
---

# The acceptance suite of M05

The checks in `tests/acceptance/m05/` hold M05's story US-008 and its requirements CLB-03 and CLB-09 (`plan/milestones/m05.md`), and the exit criteria a script can read: the climb played at its pace (CLB-01), the scroll menu in every rope state (CTL-02), every machine showing the climber's weapon state (PLAT-04), and the items' own models and pictures (ITM-03). They are written from the contract alone: `spec/07-tech-stack.md`, section 6, `docs/climbing.md`, "Weapons on the rope", `docs/animations.md`, `docs/milestones/m05.md`, `spec/02-domain-model.md`, "Weapons", `spec/04-functional-requirements.md` and US-008. The helpers are the test developer's library file `tests/_lib/acceptance_m05.sqf`, `call skd_lib_acceptance_m05`; the checks also call M00's and M02's helpers (the scene, the cleanup, getting on, climbing to a height, the frame log, the free hang, the settings, the load). The M00 to M04 suites are unchanged.

Every check is tagged `acceptance`, `acceptance-m05` and the IDs it holds the mod to, so `shakedown run --tag acceptance-m05` runs the milestone.

## The scene

M00's face, two VR blocks 18 m high at [100, 130], with the long rope placed from its top (`begin`); p1 is armed with the MX and the P07, each loaded, with three spare rifle magazines and two spare pistol magazines (`arm`), since M00's kit takes the spare rifle magazines away. US-008-2-2 also hangs p1 at M02's free hang, where no face is within the wall reach.

## The weapon keys and the mouse

A script cannot press a key of the game or move its mouse. Each check uses the engine's command that does what the key does, the same on the rope as off it:

| The player's | The check's stand-in | What it does in the game |
|---|---|---|
| primary-weapon and handgun keys | `selectWeapon` | plays the switch through the unit's state's actions: on the rope through the mod's switch states, `agh_rope_rfl_pst` and `agh_rope_pst_rfl` with their `_end` |
| sights key | `switchCamera "GUNNER"` | the view goes to the sights only where the state lets it (`enableOptics`); `cameraView` reads it |
| trigger | `forceWeaponFire` on the weapon's first fire mode, asked again each 0.4 s until the round leaves | a `Fired` event gives the round's velocity, so its heading |
| reload key | the game's `LoadMagazine` action with a spare magazine of the one in the weapon, asked again each second until the reload gesture plays | the game's reload gesture of the weapon in hand. The engine's `reload` is not used: it reloads every weapon that is not full, the rifle while the pistol is in hand |
| mouse, turning | `agh_fnc_ropeTurn [unit, degrees]` (`docs/climbing.md`) | turns the climber by that many degrees about the rope, as a mouse turn does, and returns where the climber ends, from facing the face |

"As standing still allows" is read against standing: each weapon is reloaded on the top before p1 gets on, and on the rope the same reload may take at most 1 s longer. A round must leave within 15 degrees of the way p1 faces; the turns are read from `getDir` within 5 degrees.

## The climb's pace

CLB-01 is read from the game, not from the state's name: the loops a second of the state played are its `speed` in the game's config, each loop is 0.6 m of rope (`docs/animations.md`), and the climb's speed is p1's feet over the steady part of a 1.5 m climb, from 0.4 s after the climb starts. The two must agree within a fifth. The soldier's own kit loads him 0.38 and with only his weapons 0.29, so the default climb-up runs at 0.43 m/s and plays the pace 0.71; the fast climb of exactly 0.6 m/s needs a soldier with no weapon, which US-008's checks do not have.

## Leaving the rope

The game's state a climber is left in is read by its name, `amov` + `perc` or `pknl` + the weapon's `wrfl` or `wpst` (the game's own naming of its standing and crouching states), and a round of that weapon then fires. Each leave starts with the other weapon in hand, so the weapon kept is the one last held, not the one got on with.

## Setups

- `sp-*` and `dedicated-hc-*` for US-008: the climber's own machine, singleplayer and a client of a dedicated server.
- `dedicated-hc-*` alone for CLB-03's other machines: the server and the headless client show p1 in the state p1's machine has it in.
- `sp-*` for CLB-01's pace and CTL-02's menu, which are the climber's machine's alone; `sp-cba` for ITM-03, which reads the config.
- Another player's game client watching, and a player who joins late, wait on DEF-07.

## What goes to G7

How each state looks from the climber's seat and from a watcher, the climb looking as fast as it moves, transitions that do not snap, the sights' picture, the reload's look, AI near a rope, and whether the hook and gun models and pictures read as what they are (`plan/milestones/m05.md`, G7).
