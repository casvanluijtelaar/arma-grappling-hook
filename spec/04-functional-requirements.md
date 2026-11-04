---
type: Specification
title: Functional requirements
description: "Every functional requirement of arma-grappling-hook stated precisely, with the values, defaults, refusals and hints it fixes, keyed by the IDs in client-requirements.md."
status: stable
generated: { by: "claude-code/writer", at: 2026-11-01T21:00:00+01:00 }
verified: [{ by: "human:casvanluijtelaar", at: 2026-11-01T21:52:53+01:00 }]
---

# Functional requirements

`client-requirements.md` gives each requirement's ID and the client's statement. This file states what each one means exactly, so a check can be written from it. States and processes are in `02-domain-model.md` and `03-processes.md`. A value marked **setting** is a CBA server setting (CFG-01), and the value given is its default. A value marked **finder rework** is a starting value that the reworked edge finder's run confirms or replaces before the milestone that ships it closes.

## 1. Values

### Settings

| Setting | Default | Allowed range | Basis |
|---|---|---|---|
| Rope length, short version | 15 m | 2–100 m | Issued military ropes are 45–50 m; a split at a third and two thirds. The engine allows 0.5–100 m. |
| Rope length, long version | 30 m | 2–100 m | As above. |
| Thrown hook reach, horizontal / vertical | 15 m / 8 m | 5–40 m / 2–20 m | No source measures a hook throw; a 0.9 kg grenade reaches 25 m on the flat. Tuned by the user in the first in-game check. |
| Grapple gun maximum range | 40 m | 5–100 m | Real pneumatic launchers with climbing rope reach 30–50 m up. |
| Hand climb-up speed | 0.3 m/s | 0.05–2 m/s | Military rope-climb test: 0.2 m/s passes, 0.6 m/s is full marks. Found right in game. |
| Hand climb-down speed | 0.5 m/s | 0.05–2 m/s | Found right in game. |
| Sideways speed along the face | 0.5 m/s | 0.05–2 m/s | No source; the climb-down speed, the other unhurried move on a rope (CLB-11). Tuned by the user in M02's in-game check. |
| Slide speed | 3 m/s | 0.5–6 m/s | Found right in game; a landing at 3 m/s does no damage. |
| Motor speed | 1.0 m/s | 0.2–5 m/s | Real powered ascenders run 0.4–1.1 m/s; found right in game. |
| Reel-in speed of the grapple gun | 5 m/s | 1–20 m/s | No source; a reel time that grows with distance, 8 s for 40 m. Tuned by the user in game. |
| Load factor floor | 0.3 | 0–1 | Design choice; see CLB-04. |
| Rope limit | 20 | 0–200 | 100 still ropes showed no cost on the test machine; 20 covers a platoon assault with spares. |
| Edge: top normal (z) | 0.8 | 0.5–1 | Research proposal, within about 37° of level; confirmed by SPK-03, where 0.7 decided the same and 0.9 decided 31 more landings wrong (`docs/milestones/m01.md`). |
| Edge: top depth | 0.15 m | 0.05–1 m | Research proposal, room for the hook's prongs; confirmed by SPK-03, where 0.05 m and 0.3 m each decided more landings or more placements wrong. |
| Edge: drop below the lip | 1.5 m | 0.5–5 m | Research proposal, less is a step, not an edge; kept by SPK-03, where 1.0 m decided 15 of 9,777 landings and placements more right and 2.5 m 67 fewer, neither reaching the bar, and less than 1.5 m lets a step count as an edge. |
| Edge: catch height | 1.0 m | 0.3–2 m | How far above a touched face the lip may be, and how high a railing, parapet or sill the hook is dragged over (ROPE-03). Set by SPK-03: 0.5 m and 1.5 m decided about as many landings right, and 1.0 m keeps a hook that hits the face just below a lip or a 1 m parapet. |
| Edge: catch depth | 3.0 m | 0.5–10 m | How far back across a touched top the lip may be (ROPE-03). Set by SPK-03: 1.0 m decided 503 more landings wrong, 5.0 m decided 24 more right at a quarter more cost per decision. |
| Room to climb over: height, depth, width | 1.0 m, 0.8 m, 0.6 m, finder rework | 0.5–2 m, 0.3–2 m, 0.3–1.5 m | Research proposal; sized in the rework to the crouching end pose of the climb-over animation. |
| Item switches: thrown hook, 40mm grapple round, grapple gun, placed hook | on | on, off | CFG-02. |

Every setting has the server's value on every machine, and no client value overrides it (CFG-01).

### Fixed values

| Value | Fixed at | Basis |
|---|---|---|
| 40mm grapple round reach | the rope length of its version | No real 40mm grapple round exists; ROPE-02 is the only limit. |
| Grapple gun line length | the gun's maximum range | The gun leaves no rope (GUN-03). |
| Thrown and placed hook weight, short / long | 1.6 kg / 3.0 kg | 0.8 kg hook plus 15 m of 9 mm rope or 30 m of 11 mm rope. |
| 40mm grapple round weight, short / long | 1.1 kg / 2.5 kg | 0.25 kg round plus the same ropes. |
| Grapple gun weight | 5 kg | Real launchers weigh 4.4–7.2 kg. |
| Distance at which players hear a catch, a miss, a landing and the gun's shot | about 50 m | SIG-01; a silent pneumatic launcher measures 63–67 dB at 50–100 m. |

### Values the spec sets without a source

These are needed for checks. They follow from arm's reach and network lag, not from a source. The user confirms the reaches and timings in the first in-game check (gate G7) and the performance targets of `06-non-functional-requirements.md` in the first performance run.

| Value | Fixed at |
|---|---|
| Reach to get on or retrieve a rope | The player's position within 2.0 m of the nearest point of the rope's line. |
| Reach to get on from the top | The player standing on the top within 1.5 m of the anchor. |
| Reach to place a hook | A lip within 1.5 m horizontally of the player's feet, and within 0.5 m above or below their feet. |
| Report tolerance | A reported throw or shot origin within 5 m of where the server has the player. |
| Wall reach | A face within 1.0 m of the player's feet, measured toward the face the rope hangs down, against the anchor's facing (CLB-11, CLB-12). |
| Sideways reach | The rope from the lip it hangs from to the player's hands at most 30° from straight down: at most 0.58 m sideways for each metre below that lip (CLB-11). |
| Push off | Out to 1.5 m from the face and back onto it in 2 s; each push off drains the stamina of one second of climbing up (CLB-12). |
| Settling of a rope that swings | Still again within 5 s of its holder holding still or leaving it (ROPE-09). |

## 2. General

- **GEN-01** Every requirement here holds in singleplayer, on a player-hosted server and on a dedicated server, on Windows and on Linux. Each process in `03-processes.md` runs the same steps in each. The harness runs every one of these setups by itself (`07-tech-stack.md`, section 6.7).
- **GEN-02** Where a default is chosen, it is the slower, more costly, more realistic one the research supports: the values above.
- **GEN-03** Every release contains: the GPL-2.0 license text; a copyright and no-warranty notice; a README that names the license, says players and units may modify, repack and redistribute the mod under it, credits CBA and ACE3 for the macros the mod includes, and says where the complete source is. The mod's own source files carry a GPL-2.0-or-later notice. `07-tech-stack.md` says how.
- **GEN-04** No class name, file name, setting or text in the mod depends on the release name. The release name, logo and preview pictures use no Bohemia, CBA or ACE3 logo and do not suggest an official release of any of them.

## 3. Items

- **ITM-01** The mod adds: the thrown hook (short, long), the 40mm grapple round (short, long), the placed hook (short, long), and the grapple gun.
- **ITM-02** The long version of each rope-leaving item has the long rope length and the long weight; the short version the short ones.
- **ITM-03** Each item has its weight from section 1, shows in the Arsenal (the thrown hooks among throwables, the rounds among the magazines of every launcher that takes them, the placed hooks among items, the gun among weapons), can be added to an editor crate's equipment storage and to a loadout, and shows in Zeus's equipment. Its display name says what it is and which version ("Grappling hook (15 m)"), and its picture shows a hook, a round or a gun. The gun's one-hook magazine shows in none of these.
- **ITM-04** The grapple gun needs nothing to fire but its own hook. While the hook is out (HOOK_OUT, ON_LINE, REELING), pulling the trigger launches nothing and plays the dry click. No spare hook can be loaded into it, from the inventory or by any reload.

## 4. Thrown hook

- **THR-01** The thrown hook is a throwable. It is chosen with the game's own throwable selection and, with ACE, with ACE's; it is thrown with the game's throw, ACE's advanced throw, or Animated Grenade Throwing's throw (CMP-02), aimed as each aims a grenade. Its throw speed gives the thrown hook reach setting.
- **THR-02** A thrown hook catches when PR-04 passes: switched on, its touched point within its rope length of where it left the hand, an edge there, and the rope count below the limit.
- **THR-03** A thrown hook that misses falls from where it touched to the ground and lies there as a hook item of the class thrown, in a ground holder, with its rope shown coiled with it. Any player takes it with the game's "Take" (scroll menu and inventory) or, with ACE, the mod's "Pick up hook" in ACE interaction. No grenade pick-up of ACE or Animated Grenade Throwing offers or takes it, and it never explodes or disappears by itself.

## 5. 40mm grapple round

- **GL-01** The round is a single 40mm magazine in the `CBA_40mm_M203` and `UGL_40x36` magazine wells. It loads in and fires from every launcher that takes either well: every vanilla 40mm underbarrel launcher, the MX 3GL included. It is not offered in multi-shot or GP-25-family wells.
- **GL-02** A round that catches leaves a rope as THR-02 does, its reach the rope length of its version. A round that misses lies on the ground as THR-03 describes, and its pick-up gives the 40mm grapple round of the version fired.

## 6. Grapple gun

- **GUN-01** The grapple gun is one weapon class in the handgun slot: a player who carries it carries no sidearm. It fires its hook with a shot sound and the engine's firing animation and recoil.
- **GUN-02** On a catch the shooter is ON_LINE at the point they fired from. Climb up and climb down move them along the line at the motor speed; releasing the key holds them still. They reach AT_TOP at the anchor and climb over as CLB-06 and CLB-08 say. Slide on the line moves down at the motor speed.
- **GUN-03** The gun reels in its line when the holder climbs over, lets go, reaches the ground, falls unconscious or dies, or disconnects. Nothing of the line or hook stays on the edge or on the ground. The reel-in takes the line's length out divided by the reel-in speed. While the player is on the line they cannot drop the gun or hand it over. A gun dropped or handed over while its hook is out reels in as on a miss, and whoever holds it when the hook is back can fire it.
- **GUN-04** On a miss, the hook reels back into the gun; nothing is left on the ground and the player is not moved. The reel-in takes as GUN-03 says.
- **GUN-05** Only the shooter is ever the holder of the gun's line. No other player is offered "Get on" for it, and the server refuses any request to get on it.
- **GUN-06** The hook is a miss once it is further from the muzzle than the maximum range setting, and a touched point beyond that range is a miss.
- **GUN-07** On the line the player's stamina neither drains nor recovers by the mod's doing, and the motor speed does not depend on load.

## 7. Hook placed by hand

- **PLC-01** "Place hook" is offered to a player with a placed hook in their inventory. The server places it when it finds an edge whose lip is within the placing reach of the player's feet; else it refuses with the "no edge here" hint and the item stays.
- **PLC-02** The placed rope hangs from the lip down the face below, out over the drop. A player standing on the top can get on from the top.

## 8. The rope

- **ROPE-01** A rope hangs from its anchor on the lip, out over the drop, and runs taut straight down the face to the ground below; a rope shorter than the drop hangs its whole length. Length beyond what reaches the ground lies at its bottom as a coil on the ground out from the face, the only ground at the foot of the face: toward the thrower or shooter for a thrown or fired hook, and out over the drop for a placed hook, whose placer stands on the top. While a player is on the rope, it runs through their hands: taut from the lip to their hands, and from their hands straight down for the rest of its length, along the ground to its coil where it reaches the ground. A player who has moved sideways along the face (CLB-11) or pushed off it (CLB-12) therefore holds a rope that slants from the lip to them. A rope is never attached to a player. Every machine with a player draws the rope itself, posed from the rope's state the server keeps, so it lies in the same place on every machine (MP-01). The rope is posed until the rope that swings of ROPE-09 and ROPE-10 is built in M14: it runs straight down from the lip, through anything that sticks out below the lip on its way down, such as a lower roof, a ledge or a balcony, and it does not sway or swing. No engine rope is drawn alike on every machine, and the swinging rope tried so far costs too much on every machine (SPK-01 and its follow-up, `docs/milestones/m00.md`); SPK-07 looks for one that does not (`plan/implementation-plan.md`, section 4).
- **ROPE-02** A rope's length is the length of its item's version; an editor or Zeus rope has the long length. A hook whose touched point is further from its origin, in a straight line, than that length is a miss.
- **ROPE-03** An edge is where a top surface meets a drop, and a hook catches only on one. All four parts hold:
  1. **Top.** A surface that faces up, at least as level as the top-normal setting, and at least the top-depth setting deep back from the lip; or, where the lip is the top of a railing, parapet or sill no higher than the catch height, the floor behind it that the hook lies on.
  2. **Drop.** On the outer side, nothing within the drop setting below the lip.
  3. **Host.** The surface is terrain, a rock, a building or another static object; not a vehicle, person, animal, tree, bush or fence.
  4. **Reach.** The lip is within the item's reach (ROPE-02, GUN-06).
  A hook's touched point has an edge there (PR-04 step 1.3) when, pulled toward where it came from, it is dragged to a lip: back across a top it touched, up to the catch depth, up and over what rises in its way no higher than the catch height and down any step; or, from a face it touched, over the face's end up to the catch height above. A face that runs on higher than that has no edge there. The setting values are in section 1. The edge check is core to the mod and is held to a bar with no exceptions: on the acceptance targets, every catch target catches and every miss target misses, from every side a hook can arrive, on every LOD the game offers, in singleplayer and on a dedicated server, within the time of PERF-06. The server decides on the geometry LOD, with the view geometry where a model has none: these do not change with a machine's view distance or detail settings, and a dedicated server, which draws nothing, answers them as a player's machine does (`research/tests/edge-probe/`). Every other intersection LOD the game offers is measured beside them. The catch targets are a flat roof, a balcony, a window sill, a wall top, a container, a tower platform and a terrain or rock cliff; the miss targets are a flat wall face, open ground, a slope, a vehicle, a person, a tree, a bush and a wire fence. SPK-03 ran them on these vanilla objects (`docs/milestones/m01.md`): flat roof `Land_i_Shop_01_V1_F`, `Land_Cargo_HQ_V1_F`; balcony and window sill `Land_i_House_Big_01_V1_F`, `Land_i_House_Big_02_V1_F`, window sill `Land_i_Stone_HouseBig_V1_F`; wall top `Land_CncWall4_F`, `Land_Mil_WallBig_4m_F`; container `Land_Cargo20_military_green_F`, `Land_Cargo40_military_green_F`; tower platform `Land_Cargo_Patrol_V1_F`, `Land_Cargo_Tower_V1_F`; rock cliff `Land_StoneSharp_small`, `Land_StoneSharp_wall`, `Land_BluntRock_spike`, `Land_BluntRock_wallH`, `Land_SharpRock_monolith`, `Land_SharpRock_spike`; flat wall face, the faces of every catch target that run on above the catch height; open ground, the terrain; slope `Land_i_House_Small_01_V1_F` (a pitched roof) and `Land_VR_Slope_01_F`; vehicle `B_MRAP_01_F`, `B_Truck_01_transport_F`; person `B_Soldier_F`; tree the models `a3\plants_f\tree\t_ficusb1s_f.p3d` and `t_pinuss2s_f.p3d`; bush `a3\plants_f\bush\b_ficusc1s_f.p3d` and `b_neriumo2s_f.p3d`; wire fence `Land_New_WiredFence_5m_F`, `Land_Wired_Fence_4m_F`. A terrain cliff waits for a run on a map with one, as the harness runs on VR.
- **ROPE-04** Any player of any side can get on a free rope. A rope has at most one holder.
- **ROPE-05** A rope is drawn on every machine with a player from its anchor, for every player of every side, a player who joined in progress included. It is drawn at least as far as that player sees the wall it hangs on: to the machine's object view distance, the distance to which the game draws buildings and walls, and never only as close as the game draws a small object of its size, which for a 0.3 m piece of rope is about 20 m (M00's in-game check, human:casvanluijtelaar, 2026-11-04). Farther than a few tens of metres a rope 2.5 cm thick is under a pixel wide, so it shows faintly or not at all, as a real rope does.
- **ROPE-06** No player action cuts a rope. Gunfire and explosions at a rope leave it up.
- **ROPE-07** When the engine breaks or deletes a rope or its anchor, a holder falls as if they let go, the rope's state is cleared, the rope count drops, and every action on that rope is gone from every machine. The rope stays down, and its hook lies at the anchor's foot as a missed hook of the item it came from.
- **ROPE-08** The anchor and any other object the mod creates is of a class of the mod's own, invisible, with no inventory, and not a static weapon, vehicle, unit or other class ACE or other mods act on. The drawn rope is local simple objects of the game's rope segment model, which have no class to act on. Only the rope and the hook model show.
- **ROPE-09** The rope swings. The part below a holder's hands swings as the holder climbs, slides, moves sideways (CLB-11) or pushes off (CLB-12), and settles back to hanging still within the settling time of section 1 once the holder holds still or leaves the rope. Above the holder's hands the rope stays taut, from the lip, or from the last lip it lies over (ROPE-10), to the hands. A rope nobody is on hangs still as ROPE-01 and ROPE-10 say. The rope swings alike on every machine, a player who joined in progress and one who joins while it swings included, within the bar of MP-01, and at the cost PERF-01 and PERF-02 allow: a rope nobody is on, once settled, costs no per-frame script on any machine. M14 builds it, after SPK-07; until then the rope is posed (ROPE-01).
- **ROPE-10** Where something sticks out below the anchor on the rope's way down, such as a lower roof, a ledge, a balcony or a step in the face, the rope lies over the lip of each top it meets and hangs on down from that lip, instead of running through it. It lies there by its own collision with buildings, rocks, other static objects and terrain, as a rope that hangs as gravity pulls it does, and it collides with nothing else: not with players, vehicles, trees or bushes. It lies over the same lips in the same places on every machine, a player who joined in progress included, within the bar of MP-01. Its coil lies on the ground at the foot of the last face it hangs down, toward the thrower or shooter, or out over the drop for a placed hook. M14 builds it with ROPE-09; until then the rope runs straight down from the lip (ROPE-01).

## 9. Climbing

- **CLB-01** On a rope a player can climb up at the climb-up speed, climb down at the climb-down speed, slide down at the slide speed, or hold still, and change between them at any point.
- **CLB-02** Let go releases the player at once with the velocity they had. The game's own fall damage applies, with ACE's medical where ACE is loaded; the mod adds or removes none and does not define it, so a let go is promised to kill at no height. This is the user's decision (human:casvanluijtelaar, 2026-11-03): the game's own fall decides, and with ACE a 15 m fall can leave a player alive.
- **CLB-03** On a rope a player can switch between their primary weapon and their sidearm, and aim and fire the one in hand. With the mod's own animations they can turn, use the sights and reload as standing still allows; until those animations are in, placeholder states allow less, as `02-domain-model.md` says.
- **CLB-04** Without ACE advanced fatigue:
  - Climbing up drains stamina at the rate sprinting does on the ground. Climbing down drains it at the same rate. Holding still, AT_TOP and AT_END recover it at the rate standing still does. Sliding neither drains nor recovers it.
  - Hand climb speeds are multiplied by (1 − load), never below the load factor floor, where load is the player's inventory weight as a share of the most a soldier can carry. Slide speed is not.
  - At zero stamina climbing up stops and the "out of stamina" hint shows; it stays blocked as sprinting is after running out. Holding, climbing down, sliding and letting go stay allowed.
  With ACE advanced fatigue on, climbing neither drains nor blocks anything by the mod's doing (DEF-02).
- **CLB-05** A hit that leaves the player alive and awake leaves them on the rope. The moment the player is unconscious (vanilla or ACE) or dead, they are released and fall as a whole body, drawn whole on every machine. A player who wakes is wherever they fell, free to move and look.
- **CLB-06** Climbing up stops at the anchor in AT_TOP. The player stays there until they climb over, climb down, slide or let go.
- **CLB-07** Climbing down or sliding stops at the bottom end of a rope that ends above the ground, in AT_END. Reaching the ground ends the climb and leaves the player standing.
- **CLB-08** Climbing over ends in a crouch on the top. Climb over is refused when the room above the lip, the room-to-climb-over settings, is not clear for a crouching player; the player stays AT_TOP and sees the "no room" hint.
- **CLB-09** Getting on keeps the weapon in hand. Leaving the rope, by climbing over, reaching the ground or letting go, keeps the weapon held last on the rope.
- **CLB-10** While a player is on a rope and alive and awake, only these take them off: let go, climb over, reaching the ground, Zeus removing the rope, the engine breaking it. Touching a surface, frame-rate drops, server load, network delay, a blocked remote call, and changes to any other rope leave them on.
- **CLB-11** Walking the wall. On a rope, with a face within the wall reach of their feet, a player moves left and right along the face, left and right as they see it facing the face, at the sideways speed setting, slowed by load as hand climbing is (CLB-04). They can move sideways while they climb up, climb down or slide, and they stay where they stop. They go no further sideways than the sideways reach allows at their height, measured from straight below the lip their rope hangs from, so the reach narrows as they climb toward the lip and they reach AT_TOP straight below the anchor. The rope runs taut from that lip to their hands (ROPE-01). Moving sideways drains stamina as climbing up does and is blocked at zero stamina as climbing up is (CLB-04). At AT_TOP and CLIMBING_OVER, without a face within the wall reach, and on the grapple gun's line, moving sideways does nothing. Move left and move right are keybinds a player can rebind in the game's addon controls; they act while held, and by default they are the player's own move-left and move-right keys while on a rope. Each is also a scroll-menu action while it can apply, as CTL-02 puts every action there, and one choice of it moves the player 1 m. The server grants the range, the climber's own machine moves them within it, and nothing goes over the network beyond the engine's own sync of the unit (AUTH-06, PERF-03).
- **CLB-12** Pushing off. On a rope, with a face within the wall reach of their feet, in any state but AT_TOP and CLIMBING_OVER, push off swings the player out from the face to the push-off distance and back onto it in the push-off time of section 1, on the rope held taut from the lip they hang from. Holding climb down or slide during a push off moves them down at that speed meanwhile, so a player bounds down the face; holding move left or move right swings them sideways as well, within the sideways reach (CLB-11). A push off never releases the player. A player who lets go during one leaves the rope with the velocity they have (CLB-02), which is how they jump off the wall. Each push off drains the stamina of section 1 and is refused at zero stamina with the "out of stamina" hint. Without a face within the wall reach, and on the grapple gun's line, push off does nothing. Push off is a keybind a player can rebind, whose default is a key with no infantry binding in the game, none of Shift+V, Alt+V, V or Shift+X (CMP-06), chosen by the user in M02's in-game check; it is also a scroll-menu action while it can apply, as CTL-02 puts every action there. The server grants the range as for CLB-11 (AUTH-06).
- **CLB-13** Climbing past a lip the rope lies over (ROPE-10). A top the rope lies across that is at least the room-to-climb-over depth deep is a stop on the rope. A player climbing down or sliding who reaches it stands on it and leaves the rope, as on reaching the ground (CLB-07), and the rope is free. A player climbing up who reaches its lip stops at AT_TOP there and climbs over onto it as at the anchor (CLB-06, CLB-08). A player standing on that top can get on from the top within the reach to get on from the top of the point where the rope goes over its lip, and reach any part of the rope below it. A shallower bend, such as a sill or a step in the face, the player passes on the rope without stopping: they climb, slide and move sideways along the rope as their own machine draws it, within the range the server granted (AUTH-06). M14 builds it with ROPE-10; until then the rope runs straight down and has no such stop (ROPE-01).

## 10. Retrieving a rope

- **RET-01** "Retrieve rope" is offered within the retrieve reach of any point of a free rope. On success the rope comes down and the player gets the item the rope came from, version included. If it does not fit in their inventory it lies at their feet as a missed hook does. An editor or Zeus rope gives the long placed hook. A rope whose item is switched off (CFG-02) can be retrieved and gives nothing.
- **RET-02** Retrieving a held rope is refused with the "someone is on the rope" hint, and the rope stays.

## 11. Signature

- **SIG-01** The catch sound, the miss sound and the grapple gun's shot are heard by players up to about 50 m away and not beyond. AI hear the grapple gun's shot through the game's own hearing, set below a suppressed rifle shot. A hook landing, a catch and a miss alert no AI, and the mod reveals nobody to AI by script.

## 12. Feedback

- **FB-01** A catch shows the rope hanging taut from the lip within one second of the hook touching. A miss shows the hook falling from where it touched to the ground.
- **FB-02** The catch sound and the miss sound are two different sounds, each played once at the anchor or the touched point.
- **FB-03** Each refusal shows the acting player one hint, in their language where the mod is translated:

  | Reason | Hint (English) | Where |
  |---|---|---|
  | rope taken | "Someone is on this rope." | Get on (ROPE-04), retrieve (RET-02) |
  | no edge here | "No edge a hook can catch here." | Place (PLC-01) |
  | no room | "No room to climb over here." | Climb over (CLB-08) |
  | out of stamina | "Too tired to climb." | Climb up (CLB-04) |
  | rope limit | "The server's rope limit is reached." | Any new rope (CFG-03) |
  | switched off | "This item is switched off on this server." | Any use of a switched-off item (CFG-02) |
  | out of reach | "Too far from the rope." | Get on, retrieve |

  Zeus sees the "no edge" and "rope limit" refusals as Zeus feedback messages. A request refused by the request checks of AUTH-02 and AUTH-03 gets no hint.
- **FB-04** Getting on a rope or the line shows a hint naming the keys currently bound to climb up, climb down, slide, let go and climb over, and on a rope also to move left, move right and push off (CLB-11, CLB-12). It shows each time, for 5 seconds.

## 13. Controls

- **CTL-01** Climb up, climb down, slide, let go and climb over are keybinds a player can rebind in the game's addon controls. Climb up, climb down and slide act while held. By default climb up and climb down are the player's own move-forward and move-back keys while on a rope or line, and slide is move-back with the sprint modifier. Let go defaults to Ctrl+X and climb over to Ctrl+C, the keys the user chose in M00's in-game check (human:casvanluijtelaar, 2026-11-04). Neither has an infantry binding in the game's default preset: Ctrl+X is bound only to an aircraft's VTOL vectoring and Ctrl+C only to a vehicle's next countermeasure mode, and a key of the mod acts only while the player is on a rope or line, so in a vehicle both pass through to the game. No default is Shift+V, Alt+V, V or Shift+X (CMP-06).
- **CTL-02** Every action of the mod is in the scroll menu, the game's own action menu, which this spec also calls the interaction menu: get on, retrieve and place hook, and for a player on a rope or line let go, slide, climb up, climb down and climb over, and on a rope move left, move right and push off (CLB-11, CLB-12), the ones on keys beside their keys. This is the user's decision (human:casvanluijtelaar, 2026-11-04). A choice in the menu does what the key does: let go, climb over and push off act at once; climb up, climb down, move left and move right move the player 1 m at the speed of that movement; slide slides the player down until they reach the bottom or press a key of CTL-01, CLB-11 or CLB-12. With ACE, get on, retrieve, place hook and climb over are ACE interaction actions as well, and "Pick up hook" for a missed hook is an ACE interaction action. An action is offered only when it can apply: get on and retrieve near a rope, place hook with the item, the actions of a player on a rope or line while they are on it, climb over at the top.
- **CTL-03** Every action and key works for every player as in singleplayer: from the start, after a respawn, after joining in progress, when the mission has removed all actions from the player, and when the commanding menu is hidden. No action is in the commanding menu.

## 14. Multiplayer

- **MP-01** Every machine shows the same ropes with the same anchor, length, bottom, spare length and holder, a joining player included. A rope is drawn alike on every machine when every point of it lies within 1 m of the server's rope, it hangs the same way (down the face, over the same lips where ROPE-10 lays it over them, with its coil on the ground or none), still and while a climber moves on it, sideways and on a push off included, on a player who joined in progress too, and no point of it is ever at the map origin. A rope that hangs another way on one machine fails. The server's rope is the rope the server's state poses (`07-tech-stack.md`, C4 and section 6.5). The bar is the user's decision of 2026-11-03 (`human:casvanluijtelaar`).
- **MP-02** A rope whose holder disconnects or crashes is free as soon as the server learns of it, and at the latest when the next player asks for it.
- **MP-03** A rope stays when the player who put it up leaves, and anyone can use and retrieve it.
- **MP-04** Every rule in this file is decided on the server; `06-non-functional-requirements.md` (AUTH) says how.
- **MP-05** Every remote call a client makes to the server is a named function of the mod whitelisted in the mod's own remote-execution config for the server only. DOC-01 tells admins how to import it into a mission's whitelist and which BattlEye exclusion is needed. If a call is blocked anyway, the player stays as they are: on the rope if on it, never dropped.
- **MP-06** A watcher sees a climber move along the rope, sideways along the face (CLB-11) and out and back on a push off (CLB-12) smoothly, without jumps back and forth, at any distance at which the climber is drawn.

## 15. Mission tools

- **MSN-01** The mod adds an editor object "Hooked rope". Placed near an edge it snaps to the nearest lip within 1 m and faces out over the drop, whatever way it was placed. At mission start the server checks it again and, with an edge, creates one long-length rope there, once, however many machines run the init and whatever respawn modules do. Without an edge it is removed and no rope appears.
- **MSN-02** Only a player who is Zeus at that moment can place a rope through Zeus or remove any rope. Zeus places a "Hooked rope" by aiming at an edge: the lip is found along the line from Zeus's camera through the cursor to the first surface, within 1 m of where that line touches, and the rope faces out over the drop at that lip. A removed rope's holder falls as if they let go. A refused placement shows Zeus a feedback message.
- **MSN-03** In the editor, a "Hooked rope" without an edge shows a red editor warning, "No edge a hook can catch here. This rope will not appear in the mission.", once when it is placed or let go after a move, and for each such rope when the mission is saved. Dragging it does not repeat the warning.

## 16. Server settings

- **CFG-01** Every setting in section 1 is a CBA server setting with its default and range, applied on every machine with the server's value.
- **CFG-02** A switched-off item cannot leave a rope or a line: a thrown hook or round falls as a miss with the "switched off" hint, the gun gives the dry click and the hint, and "Place hook" refuses with the hint. A player keeps the item. A rope already up when its item is switched off stays up and works until it is retrieved, and retrieving it gives nothing.
- **CFG-03** The server counts every rope that is up, editor and Zeus ropes included, lines not. A new rope that would go above the limit does not go up: a thrown hook or round falls as a miss, a placement or Zeus placement is refused, each with the "rope limit" hint or message. When a rope comes down, a new one can go up. Every editor rope goes up at mission start, even beyond the limit; editor ropes count, so no new rope goes up until the count is below the limit. On save, the editor warns when the mission places more ropes than the rope limit setting it has.

## 17. Compatibility

- **CMP-01** With ACE3 loaded, ACE's unconscious state counts as unconscious (CLB-05), the CTL-02 actions are in ACE interaction, and the hook throws with ACE's advanced throw (THR-01). Without ACE, a server and a client start, show no warning, and every item works.
- **CMP-02** With ACE3 Advanced Throwing, a hook thrown by ACE's throw catches and misses as a vanilla throw does. With Animated Grenade Throwing and the admin's entry for the hook in its "External scripts for grenades" setting, a hook thrown by its throw catches and misses as a vanilla throw does. Without that entry, the mod finds the hook by looking for its own hooks near the thrower and following one once it leaves the hand, and it catches and misses the same way.
- **CMP-03** Later versions (DEF-01).
- **CMP-04** The mod requires CBA_A3 v3.19.0 or later.
- **CMP-05** On every supported setup and mod set, the game's log shows no error, missing file or missing addon from the mod, at start and in play.
- **CMP-06** With Enhanced Movement Rework loaded, a player on a rope stays on it (CLB-10), the rope is not a surface that mod lets a player walk or climb on, and the mod's default keys are none of Shift+V, Alt+V, V and Shift+X.

## 18. Documentation

- **DOC-01** The server admin documentation covers: every setting with its default and range; how to force them; the mod's remote-execution whitelist entries and how a mission imports them; the BattlEye remote-execution exclusion; the Animated Grenade Throwing "External scripts for grenades" entry for each hook class; and that ACE fatigue does not apply to climbing (DEF-02).
- **DOC-02** The player documentation covers: how to select and throw a hook with the game, ACE and Animated Grenade Throwing; the keys and their defaults; every action; and what GPL-2.0 lets them do with the mod.
