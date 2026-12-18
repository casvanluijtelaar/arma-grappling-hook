---
type: Documentation
title: The grapple gun
description: "How the grapple gun fires its one hook, how the server keeps its state, decides a catch or a miss and puts the shooter on its line, how the line is ridden and drawn, how it reels in, what keeps the gun to its own hook, how loud it is, which state, functions and events show it, and what is not built yet."
---

# The grapple gun

The grapple gun fires its own hook on a line. The shooter's machine follows the hook to its first contact and reports it as a thrown hook's is, and the server alone decides whether it caught (PR-03, `docs/thrown-hook.md`). A catch puts the shooter on the line where they fired from, and a motor takes them up and down it. When they get off it, or the hook misses, the line reels back into the gun and nothing is left behind (GUN-01 to GUN-07).

## The items

| Class | What it is |
|---|---|
| `agh_gun` | The gun, a weapon of the handgun slot, a child of the vanilla P07 pistol whose hand pose, firing animation and recoil it takes, with the mod's own model, `data/gun.p3d`, and picture, `data/ui/gear_gun_x_ca.paa` (`docs/assets.md`). One fire mode, `agh_single`, whose shot plays the sound set `agh_snd_gun`. It takes its own hook `agh_gun_hook` and the thrown hooks `agh_hook_short` and `agh_hook_long` (C9, SPK-10), which the Arsenal lists among its magazines and which `agh_fnc_thrown` fires at the speed of the gun's own hook, 80 m/s; it never reloads by itself (`autoReload` 0), fits no muzzle device, and weighs 5 kg (mass 110). Display name "Grapple gun". |
| `agh_gun_hook` | The gun's one hook, a hidden magazine (scope 1, not in the arsenal) of one round, which stays in the gun when it is empty (`deleteIfEmpty` 0). |
| `agh_ammo_gun` | The hook in flight: the thrown hook's kind of projectile, the 40mm grenade family with no damage, no explosion, no air friction, armed from the muzzle and a life of 10 s, fired at 80 m/s, showing the hook's model, `\z\agh\addons\items\data\hook.p3d`. `audibleFire` 1, `dangerRadiusHit` -1. |
| `agh_line_anchor` | The line's anchor: an invisible object on the lip, made by the server, that carries the line's state. Never a rope: never listed for get on or retrieve and never counted against the rope limit (GUN-05). |
| `agh_snd_gun` | The shot's sound set, a vanilla sample, heard to 50 m (SIG-01). |

## The gun's state

The server keeps each gun's state in the unit's public variable `agh_gunState` (`spec/02-domain-model.md`, section 5): `LOADED`, `HOOK_OUT`, `ON_LINE`, `REELING`. The server's word alone loads the hook: on `LOADED` it calls `agh_fnc_clGunLoad` on the carrier's machine, which puts the hook in the gun with one round (`setAmmo`), and nothing else ever fills it. A gun with no magazine gets `agh_gun_hook` put in at once (`addWeaponItem` with its instant flag), so it fires straight away rather than after the 1.6 s magazine load an item added the game's way plays.

- Twice a second the server looks at who carries the gun (`agh_fnc_gunWatch`). A unit that takes one up whose own hook is not out has it `LOADED`, so a gun from the arsenal, a crate or the editor is loaded within half a second. A unit that goes on carrying a gun the server has `LOADED` but that holds no round, at two looks in a row, took another gun up in place of the loaded one between two looks, from a crate or by a script in one frame, and it is loaded again, within a second of the swap (finding M04-001). A shot makes the gun `HOOK_OUT` as the server hears it, so a gun just fired is never loaded again.
- A shot from a gun the server has `LOADED` is noted for the report that answers it, as a throw is (`agh_fnc_claimShot`, AUTH-03), and the gun is `HOOK_OUT`. A shot from a gun the server has out is none of the mod's: it makes no line and no miss. A hook the server hears nothing of within 10 s is a miss beyond the range, so a lost report never leaves the gun out.
- A catch makes the gun `ON_LINE`; getting off the line or a miss makes it `REELING`; the hook back makes it `LOADED`.

## Firing and the decision

`addons/gun` adds CBA's fired handler to every man. For a shot of `agh_ammo_gun` the shooter's machine records the item `agh_gun_hook` and where the hook left the muzzle on the projectile, and follows it as a thrown hook (`docs/thrown-hook.md`, "Finding the throw"): its first contact goes to `agh_fnc_srvLanding` with the item `agh_gun_hook`. Each frame until then it measures the hook's way from the muzzle: once it is further than the maximum range, `agh_gunRange`, 40 m by default, the hook is gone and the machine reports the miss with `agh_fnc_srvGunMiss` (GUN-06).

The server decides a landing of the gun's hook as a thrown hook's, in the order of PR-04, with the maximum range as the rope's length, and counts it only while it has the gun `HOOK_OUT`. A report of the gun's hook while the gun is not out, or a miss beyond the range with no shot to answer, is dropped with one `AGH|refused|<function>|<sender>` line.

- **A catch** (`agh_fnc_gunDecide`) puts the line up from the lip: the line anchor on the lip, facing out over the drop, with the shooter as `agh_shooter` and holder, `agh_bottomASL` where the shooter's hands were when they fired, and `agh_length` the line between them. The server plays `agh_snd_catch` once at the anchor, sets the gun `ON_LINE`, and tells the shooter's machine, which puts them on the line where they stand. A shooter who is down, dead, already on a rope or line, or no longer has the gun, is not put on: the shot is a miss, `taken`.
- **A miss** plays `agh_snd_miss` once where the hook touched, or at the shooter for a miss beyond the range, and reels the hook back over the way it went out: nothing lies on the ground and the shooter is not moved (GUN-04). `agh_decided` names the reason, `noEdge` or `outOfReach`.

## Riding the line

On the line the shooter's own machine moves them, attached to nothing, as on a rope (`docs/climbing.md`), against the face the line runs up, and the key hint names the line's five keys: climb up, climb down, slide, let go and climb over (FB-04). They do not swing: they move along the straight line from where they fired to the top, where their hands are 0.31 m out from the lip and 0.2 m below it (GUN-02). They hold the gun's line in their hands, 1.6 m above the unit's origin and 0.55 m in front of it, where the climber of a rope hangs from the hip. A rider who lets go, or whose line comes down, is put where the pose drew their body, up to 0.55 m toward the face, as far as leaves the origin 0.45 m off whatever is closer (`agh_fnc_holdEnd`). Each frame (`agh_fnc_lineFrame`):

- Climb up moves them up the line, climb down and slide move them down it, each at the motor speed, `agh_speedMotor`, 1.0 m/s by default, whatever they carry (GUN-07); with no key they hold still. The scroll menu's climb up and climb down move them 1 m.
- `agh_climbState` is `HOLDING`, `MOTOR_UP`, `MOTOR_DOWN`, or `AT_TOP` at the top, where they hang until they climb over, go down or let go.
- Their stamina stays what it was when they got on, neither drained nor recovered, since the line's animation state carries the game's `stamina` value 0 (GUN-07, `docs/climbing.md`, "Stamina and load"); a rider who takes up load on the line is left the less stamina the game gives that load, as on the ground; with ACE's advanced fatigue on, ACE keeps it (DEF-02).
- Walking the wall, push off and stepping off beside the line do nothing (CLB-11, CLB-12). Climb over works only at the top: the server checks it has the rider within 1.5 m of where they hang at the top and runs the room check above the lip (CLB-08, AUTH-06). The rider reports no height on the line: the server reads where it has them.

## Getting off

The line reels in when its rider climbs over, lets go, reaches the ground going down where they fired from, falls unconscious or dies, or leaves the game (GUN-03). The server frees the line as it frees a rope, and a line freed with its shooter still in the game reels in (`agh_fnc_lineFreed`): the gun is `REELING` for the line out, from the hook to the shooter's hands, divided by the reel-in speed, `agh_reelSpeed`, 5 m/s by default, capped at the maximum range. Each machine draws the line shortening from the hook toward the gun meanwhile. When the hook is back (`agh_fnc_gunReelEnd`) the line goes on every machine and the gun is `LOADED`. A shooter who leaves the game takes their line with them at once, and no reel is left (MP-02).

## One hook

The gun fires nothing but its own hook (ITM-04):

- Fired, the gun holds no round until the server loads it, so while the hook is out, on the line or reeling in, the trigger launches nothing and the engine plays the gun's dry click. The model hides the grapnel in its muzzle for as long (`addons/gun/data/model.cfg`, source `isEmpty`). On the line, where the riding pose fires no weapon, the mod plays the dry click itself when the trigger is pulled with the gun in hand.
- A spare of `agh_gun_hook` in the inventory goes within half a second, and a reload while the server does not have the gun `LOADED` leaves it empty.
- On the line the inventory does not open, so the gun cannot be dropped or handed over.
- A gun dropped or handed over off the line while its hook is out is that hook's gun: whoever takes it up has it `REELING` until the hook is back, and then `LOADED` with the server's word, so they can fire it.

## Only its shooter

No machine lists a line for the rope actions, so nobody is offered "Get on rope" or "Retrieve rope" for it, and the server refuses every request to get on a line with `taken` (GUN-05).

## What every player sees

The server tells every machine of a line with the line's one join-in-progress entry, tied to its anchor, as for a rope (`agh_fnc_clRopeAppeared`, PLAT-08), so a player who joins later draws every line that is out, with its rider. Each machine with a player draws the line as a rope is drawn, local simple objects of the game's rope segment model (C4), straight from the hook to the gun in the hands it sees, again once the hands have moved 2 cm and each frame of a reel-in, at most 20 times a second (`agh_fnc_lineDraw`). `[line, hands] call agh_fnc_ropePose` gives the line from its hook through the hands, and `[line] call agh_fnc_ropeHands` the rider's hands, so MP-01 measures a line as a rope.

## Sound

The shot plays `agh_snd_gun`, whose shader carries 50 m, and the catch and the miss play `agh_snd_catch` and `agh_snd_miss` at 50 m by script (SIG-01). AI hear a shot by its ammunition's `audibleFire` scaled by the muzzle device, and scripted sounds not at all (`research/tests/ai-hearing`): the hook's `audibleFire` 1 is below the 6.5 mm round's under the vanilla suppressor, 40 × 0.04 = 1.6, and 4 with ACE's suppressors; the gun fits no muzzle device. The hook does no harm and its landing makes no AI take cover (`dangerRadiusHit` -1).

## State, functions and events

- `agh_gunState` on the unit, public; on the line anchor `agh_holder`, `agh_shooter`, `agh_length`, `agh_bottomASL`, `agh_item` `agh_gun_hook`, `agh_source` `gun` and `agh_facing`, public; `agh_ropeDrawn` on each machine with a player (`spec/07-tech-stack.md`, section 6.4).
- `agh_onRope` on the rider names the line anchor; `agh_climbState` as above.
- `agh_decided` on the server for every catch and miss, with the item `agh_gun_hook`; `agh_soundPlayed` for the catch and miss sounds; `agh_holderChanged` as for a rope.
- The server functions `agh_fnc_srvLanding` and `agh_fnc_srvGunMiss`; the server-to-client `agh_fnc_clGunLoad`.

## Not built yet

- The admin's switch for the gun and the `DISABLED` state with its hint: M08.
