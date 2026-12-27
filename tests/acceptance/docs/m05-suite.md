---
type: Documentation
title: The acceptance suite of M05
description: "How the test developer's checks of M05 use the climber's rifle and sidearm on the rope as the player, which engine commands stand in for the weapon keys and the mouse, how they read the climb's pace and the items' models, which setups they run in, a second player among them, and what goes to G7."
---

# The acceptance suite of M05

The checks in `tests/acceptance/m05/` hold M05's story US-008 and its requirements CLB-03 and CLB-09 (`plan/milestones/m05.md`), and the exit criteria a script can read: the climb and the wall walk played at their pace (CLB-01), the rope at the climber's hip (ROPE-01), the rope drawn at the game rope's own size (ROPE-05), the scroll menu in every rope state (CTL-02), every machine showing the climber's weapon state (PLAT-04), and the items' own models and pictures (ITM-03). They are written from the contract alone: `spec/07-tech-stack.md`, section 6, `docs/climbing.md`, "Weapons on the rope", `docs/animations.md`, `docs/milestones/m05.md`, `spec/02-domain-model.md`, "Weapons", `spec/04-functional-requirements.md` and US-008. The helpers are the test developer's library file `tests/_lib/acceptance_m05.sqf`, `call skd_lib_acceptance_m05`; the checks also call M00's and M02's helpers (the scene, the cleanup, getting on, climbing to a height, the frame log, the free hang, the settings, the load). The M00 to M04 suites are unchanged.

Every check is tagged `acceptance`, `acceptance-m05` and the IDs it holds the mod to, so `shakedown run --tag acceptance-m05` runs the milestone.

## The scene

M00's face, two VR blocks 18 m high at [100, 130], with the long rope placed from its top (`begin`); p1 is armed with the MX and the P07, each loaded, with three spare rifle magazines and two spare pistol magazines (`arm`), since M00's kit takes the spare rifle magazines away. US-008-2-2 also hangs p1 at M02's free hang, where no face is within the wall reach.

## The states

At rest with the feet on the wall the weapon is up in `agh_rope_rfl` or `agh_rope_pst`; with no wall at the feet, and while a swing carries p1 along the face faster than 0.4 m/s, in `agh_rope_swing_rfl` or `agh_rope_swing_pst`; in a move, in the move's state of that weapon, `agh_rope_<move>_<weapon>` with its pace (`docs/climbing.md`, `docs/animations.md`). `expectUp` takes the state to expect where it is not the one at the wall. US-008-2-3 uses the weapon in every move: `fire` and `sights` return the climb state they happened in, so a round that left after the move ended does not count.

## The weapon keys and the mouse

A script cannot press a key of the game or move its mouse. Each check uses the engine's command that does what the key does, the same on the rope as off it:

| The player's | The check's stand-in | What it does in the game |
|---|---|---|
| primary-weapon and handgun keys | `selectWeapon` | plays the switch through the unit's state's actions: on the rope through the mod's switch states, `agh_rope_rfl_pst` and `agh_rope_pst_rfl` with their `_end` |
| sights key | `switchCamera "GUNNER"` | the view goes to the sights only where the state lets it (`enableOptics`); `cameraView` reads it |
| trigger | `forceWeaponFire` on the weapon's first fire mode, asked again each 0.4 s until the round leaves | a `Fired` event gives the round's velocity, so its heading |
| reload key | the game's `LoadMagazine` action with a spare magazine of the one in the weapon, asked again each second until the reload gesture plays | the game's reload gesture of the weapon in hand. The engine's `reload` is not used: it reloads every weapon that is not full, the rifle while the pistol is in hand |
| mouse, turning | `agh_fnc_ropeTurn [unit, degrees]` (`docs/climbing.md`) | turns the climber by that many degrees about the rope, as a mouse turn does, and returns where the climber ends, from facing the face |

A switch plays on the ground as a gesture of the game's (`gestureState` reads its name, the switch's two states joined). `takeOff` waits until no gesture named for a move (`amov...`) plays, the game's idle gestures (`aidl...`) aside, so p1 never gets on in the middle of a switch the reset between checks left playing. US-008-2-4 gets on in the middle of one on purpose (M05-003), and ends the gesture it leaves with a nod (`GestureNod`) in its cleanup, since `switchGesture ""` leaves it.

"As standing still allows" is read against standing: each weapon is reloaded on the top before p1 gets on, and on the rope the same reload may take at most 1 s longer. A round must leave within 15 degrees of the way p1 faces; the turns are read from `getDir` within 5 degrees.

## The turn at the wall

US-008-2 turns p1 at rest against the face by 60 each way, and by 180 to each side, which with the feet on a wall ends at the limit: between 105 and 120 degrees from facing the face, as `agh_fnc_ropeTurn` takes a turn whole up to 105 and gives less over the last 15 (`docs/climbing.md`, "The turn on the wall"; CLB-03). At the limit a turn on by 30 neither springs back nor passes 120, and a turn back by 60 is taken whole. At every turn the feet stay on the wall, read two ways: p1 stays in the weapon-up state at the wall, `agh_rope_rfl` or `agh_rope_pst`, which the climber plays at every turn there (`docs/animations.md`, "The turn on the wall"), and each foot's drawn joint lies within 0.3 m out from the face and no more than 0.02 m in it (`expectFeetOn`). The check's turn comes in one frame, which no mouse does, so the feet have 0.5 s to come to rest before they are read. The feet on the way are US-008-2-5's: it turns p1 a little in each frame, as the mouse does, at 90, 180 and 360 degrees a second, and holds both feet to the same reading in every frame drawn, by US-008 criterion 2, "On a wall my feet stay on it while I turn". Swung clear of any face, US-008-2-2 turns p1 all the way round.

## The climb's pace

CLB-01 is read from the game: the loops a second of the state played are its `speed` in the game's config, or for a walk, whose animation holds a loop for every turn on the wall (`agh_turns` 2), 33.25 loops in all, its `speed` times 33.25 (`docs/animations.md`, "The pace of the walk"); the pace in the state's name, the loops a second in hundredths, must agree with it. Each loop is 0.6 m of wall up or down and 0.4 m to a side (`docs/animations.md`), and the speed is the unit's origin over the steady part of a 1.5 m climb or 2 s of walking, from 0.4 s after the move starts. The two must agree within a fifth. The soldier's own kit loads him 0.38 and with only his weapons 0.29, so the default climb-up runs at 0.43 m/s and plays the pace 0.71; the fast climb of exactly 0.6 m/s needs a soldier with no weapon, which US-008's checks do not have.

## The rope

US-072-1's check of the boots casts rays just inside the face against p1's own fire geometry, the wall's blocks ignored, because the joints `selectionPosition` gives lie inside the boot. The fire geometry is not the drawn boot to the centimetre, so a boot's tip 1 to 2 cm in the wall may pass it (M05-002).

ROPE-01 reads the points p1's machine draws the rope through (`agh_ropeDrawn`) against p1's drawn hip, each frame. ROPE-05 reads the rope's segments themselves, the simple objects with the game's rope model near the rope's line, and their `getObjectScale`, from three distances.

## Leaving the rope

The game's state a climber is left in is read by its name, `amov` + `perc` or `pknl` + the weapon's `wrfl` or `wpst` (the game's own naming of its standing and crouching states), and a round of that weapon then fires. Each leave starts with the other weapon in hand, so the weapon kept is the one last held, not the one got on with.

## Setups

- `sp-*` and `dedicated-hc-*` for US-008: the climber's own machine, singleplayer and a client of a dedicated server.
- `dedicated-hc-*` and `dedicated-two-cba` for CLB-03's other machines: every machine but p1's, the server and the headless client, or the server and the second player p2 (DEF-07), shows p1 in the state p1's machine has it in. Its promise does not concern ACE, so it names no `dedicated-two-cba-ace`.
- `sp-*` for US-008-2-3, US-008-2-4, US-072-1's boots, ROPE-01, ROPE-05, CLB-01's pace and CTL-02's menu, which are the climber's machine's alone; `sp-cba` for ITM-03, which reads the config.
- A player who joins late is given each climber's last rope state by its join-in-progress entry (`spec/07-tech-stack.md`, section 6.5, `agh_fnc_clAnim`); the backend's `PLAT-04-late-joiner-sees-no-rope-state-of-a-downed-climber` holds it in `dedicated-late-*`, and no M05 check names those setups.

## What goes to G7

ITM-04's hook out of the gun's muzzle while it is out: no script command reads what a hand-held weapon's model hides. How thick the rope looks, and from how near it shows (ROPE-05).

How each state looks from the climber's seat and from a watcher, the climb looking as fast as it moves, transitions that do not snap, the sights' picture, the reload's look, AI near a rope, and whether the hook and gun models and pictures read as what they are (`plan/milestones/m05.md`, G7).
