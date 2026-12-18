---
type: Finding
title: "M05-003 Got on the rope while a weapon switch still plays, the climber cannot fire"
description: "On the mod of main at 61368e4, a player who switches from the pistol to the rifle on the ground and gets on the rope before the switch has played out holds the rifle up on the rope but cannot fire it, holding still, climbing down or after a switch to the pistol and back."
id: M05-003
milestone: M05
raised_by: tester
for: backend
checks: [acceptance/m05/US-008-2-4-get-on-while-a-weapon-switch-plays-and-the-weapon-fires]
stories: [US-008]
addressed:
  - by: claude-code/backend
    at: 2026-12-18T15:05:00Z
    note: "On the rope a weapon switch left over from the ground in the gesture layer is ended each frame, so the weapon in hand fires (CLB-03; docs/climbing.md, Weapons on the rope). backend/climb/US-008-2-get-on-while-a-weapon-switch-plays fails without it (r-20261218-144047-11) and passes with it (r-20261218-144003-9); the check passed in sp-cba (r-20261218-144127-13)."
verified:
  - by: claude-code/tester
    at: 2026-12-18T15:27:00Z
---

# M05-003 Got on the rope while a weapon switch still plays, the climber cannot fire

## The promise

US-008 criterion 2: "On the rope I can switch between my primary weapon and my sidearm, and turn to both sides, aim down the sights, fire and reload the one in hand, while I hold still and while I climb, slide and walk the wall, and I stay on the rope." CLB-03 (`spec/04-functional-requirements.md`): "The rope is at their hip and both hands are free of it, so the weapon in hand stays up and works while they climb, slide, walk the wall and push off as it does while they hold still".

## What the mod does

In `sp-cba`, on the mod of `main` at `61368e4`, p1 stands on M00's roof with the P07 up and switches to the MX as its weapon key does (`selectWeapon`). While the game's switch gesture plays (`gestureState` reads `amovpercmstpsraswpstdnon_amovpercmstpsraswrfldnon`), p1 gets on at the top. It holds 2 m below the top in `agh_rope_rfl` with the MX in hand, loaded (`weaponState` 30 rounds, no reload under way), not lowered. From there the game's gesture reads `amovpercmstpsraswrfldnon` and stays so:

| Moment | Gesture | State | Climb state |
|---|---|---|---|
| switching to the rifle, on the ground | `amovpercmstpsraswpstdnon_amovpercmstpsraswrfldnon` | `amovpercmstpsraswpstdnon` | OFF |
| on at the top | the same | `agh_rope_rfl` | AT_TOP |
| held 3 s 2 m below the top | `amovpercmstpsraswrfldnon` | `agh_rope_rfl` | HOLDING |
| after the rounds below | `amovpercmstpsraswrfldnon` | `agh_rope_rfl` | HOLDING |
| after a switch to the P07 and back on the rope | `amovpercmstpsraswrfldnon` | `agh_rope_rfl` | HOLDING |

Asked to fire as the trigger does (`forceWeaponFire` on the weapon's first mode), ten times 0.4 s apart each time, no round leaves: holding still, climbing down in `agh_rope_down_rfl_050`, and after a switch to the P07 and back on the rope. The magazine stays at 30. Runs `r-20261218-134403-18`, `r-20261218-134605-20`, `r-20261218-135239-23` and `r-20261218-135329-24`, four of four, and a diagnostic of the same steps before the check was written, `r-20261218-134249-16`.

The same climber got on with no switch playing fires at once in every move (`acceptance/m05/US-008-2-3-use-the-weapon-while-climbing-sliding-and-walking-the-wall`, passed; and holding still in `US-008-2`). The suite came on it by chance: after `US-008-2-2`, which ends with the P07 in hand, Shakedown's reset gives p1 the MX back, the game plays the switch on the ground, and `US-008-2-3` got on while it still played (`amovpercmstpsraswpstdnon_amovpercmstpsraswrfldnon_end`) and could not fire climbing down, in `r-20261218-122652-3`, `r-20261218-132722-4` and `r-20261218-133617-13`. On the rope the gesture stayed as long as the check held p1 there, over 20 s; a gesture played over it, the game's nod (`playActionNow "GestureNod"`), ended it.

## What it costs the player

A player who swaps to the rifle as they grab the rope, as one does in a hurry at a roof's edge, hangs on the rope with the rifle up and the trigger dead, through every move and a weapon switch, in the place they most need to shoot back.

## The check

`acceptance/m05/US-008-2-4-get-on-while-a-weapon-switch-plays-and-the-weapon-fires`, tagged `M05-003`, in `sp-cba` and `sp-cba-ace`: it fails with "got on while the switch played, p1 fires its rifle holding still on the rope". Its evidence holds the gesture and state at each moment and the weapon's state at each ask, holding still, climbing down and after a switch on the rope.
