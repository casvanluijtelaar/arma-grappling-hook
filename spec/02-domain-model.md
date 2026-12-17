---
type: Specification
title: Domain model
description: "The things arma-grappling-hook is made of, which machine owns each, and the state machines of the rope, the hook, the player on a rope and the grapple gun."
status: stable
generated: { by: "claude-code/writer", at: 2026-11-01T21:00:00+01:00 }
verified: [{ by: "human:casvanluijtelaar", at: 2026-11-01T21:52:53+01:00 }]
---

# Domain model

The words used here are defined in `01-overview-and-scope.md`. The values (speeds, lengths, distances) are in `04-functional-requirements.md`.

## 1. Things and who owns them

| Thing | What it is | Exists on | Written by | Lives until |
|---|---|---|---|---|
| Item | One of eight carried classes: thrown hook short and long, 40mm grapple round short and long, placed hook short and long, the grapple gun, and the gun's hidden one-hook magazine. | Any inventory, crate or ground holder. | The engine, as for any equipment. | Consumed by a throw, a shot or a placement, or deleted with its container. |
| Hook in flight | The projectile of a thrown hook, a 40mm round or the grapple gun. | Simulated on every machine that sees the shot; only the shooter's copy is trusted for where it lands. | The engine. | It lands, or flies beyond its range (grapple gun). |
| Anchor | An invisible object of the mod's own class on the lip of an edge, from which one rope hangs. It carries the rope's state. | Every machine. | The server only. | The rope is removed. |
| Rope | The state the server keeps for a rope on its anchor, and the rope each machine with a player draws from that state: local simple objects posed from the lip down the face, coiled at the bottom, and through the holder's hip (ROPE-01); from M14 a rope that swings and lies over each lip below its anchor (ROPE-09, ROPE-10). | The state on every machine; the drawn rope on each machine with a player. | The server only, for the state; each machine draws its own. | Retrieved, removed by Zeus, its anchor deleted by the engine, or the mission ends. |
| Line | The grapple gun's cord between its hook on the lip and the player who fired it. | Every machine. | The server only. | The gun reels it in. |
| Holder | The one player on a rope or a line. | Every machine reads it from the rope's or line's state. | The server only. | The player gets off, falls, or disconnects. |
| Missed hook | A hook item lying on the ground in a ground holder, with its rope. | Every machine, a player who joins later included. | The server. | A player picks it up, or the mission ends. |
| Rope count | How many ropes are up, editor and Zeus ropes included. Lines are not counted. | The server. | The server. | The mission. |
| Settings | Every tunable value and item switch (CFG-01, CFG-02, CFG-03). | Every machine, with the server's value. | The server admin, through CBA settings. | Changed by the admin. |

Rules that hold for every thing above:

- The server creates and deletes every anchor, line and missed hook, and with the anchor the rope's state. A client never creates one, so nothing a player put up depends on that player's machine (MP-03). A machine with a player draws each rope from its state and deletes what it drew when the rope comes down.
- A player's unit is moved only by that player's own machine, and only within what the server has granted (`06-non-functional-requirements.md`, AUTH-06).
- Every object the mod creates is of the mod's own class, or a local simple object of the drawn rope, shows as nothing but a rope or a hook, carries no inventory except a missed hook's own ground holder, and is not a static weapon, vehicle or other class other mods act on (ROPE-08).

## 2. The rope

### State

| Key | Meaning |
|---|---|
| anchor | The anchor object, and its position on the lip. |
| facing | The direction out over the drop, in which the rope hangs away from the face. |
| length | The rope's fixed length in metres, from the item's version (ROPE-02), or the length set for an editor or Zeus rope. |
| bottom | The height of the rope's bottom end: the ground under the rope if the rope reaches it, else the anchor height less the length. Computed by the server. |
| item | The item class a retrieval gives back (RET-01). |
| source | `thrown`, `40mm`, `placed`, `editor` or `zeus`. |
| holder | The unit on the rope, or nobody. |
| holderHeight | The height on the rope the holder has reached, kept by the holder's machine and read by the server. |

### States and transitions

```
                 catch / place / editor / Zeus place  (server, count < limit)
   (none) ───────────────────────────────────────────────▶ FREE
                                                          │  ▲
                          get on (server grants) ─────────┘  │ holder leaves:
                                                          ▼  │ let go, climb over, steps off at the ground,
                                                         HELD │ unconscious, dead, disconnects
                                                          │  │
                       retrieve while HELD: refused ──────┘  │
                                                             │
   FREE ── retrieve (server grants) ───────────────▶ REMOVED (retrieved)
   FREE or HELD ── Zeus removes ────────────────────▶ REMOVED (by Zeus; a holder falls)
   FREE or HELD ── the engine breaks or deletes it ─▶ REMOVED (broken; a holder falls; the hook drops)
```

| From | Event | Guard, checked on the server | To | Effect |
|---|---|---|---|---|
| none | A hook is caught, a hook is placed, an editor rope starts, Zeus places one | An edge (ROPE-03); in reach (ROPE-02, GUN-06); the item is switched on (CFG-02); rope count below the limit (CFG-03) | FREE | Anchor and rope created on the lip; count + 1; catch sound (FB-02). |
| FREE | A player asks to get on | The player is alive and awake, not on another rope or line, within reach of the rope (`04`, CLB-01) | HELD | Holder set; the player's machine starts moving the player. |
| FREE | A second player asks in the same moment | Holder already set by the first | FREE→HELD stays with the first | The second is refused with the "rope taken" hint (FB-03). |
| HELD | Anyone asks to get on | Holder set | HELD | Refused, "rope taken". |
| HELD | The holder lets go, climbs over, steps off at the ground | Request from the holder's own machine | FREE | Holder cleared. |
| HELD | The holder is unconscious or dead | Seen on the holder's machine or the server, whichever first | FREE | Holder released at once and falls (CLB-05); holder cleared. |
| HELD | The holder disconnects | Server's disconnect event | FREE | Holder cleared (MP-02). |
| HELD | The holder is null or dead when anyone asks | — | treated as FREE | A missed event never blocks a rope. |
| FREE | A player asks to retrieve | Within reach of any point of the rope | REMOVED | Anchor and rope deleted; count − 1; the item goes to the player (RET-01): an editor or Zeus rope gives the long placed hook, a rope whose item is switched off gives nothing. |
| HELD | A player asks to retrieve | — | HELD | Refused, "someone is on the rope" (RET-02). |
| FREE, HELD | Zeus removes it | Sender is Zeus | REMOVED | A holder falls as if they let go (MSN-02); count − 1. |
| FREE, HELD | The engine breaks or deletes the rope or its anchor | — | REMOVED | A holder falls as if they let go; count − 1; nothing stays blocked; the rope stays down and its hook lies at the anchor's foot as a missed hook (ROPE-07). |

Invariants:

- A rope has at most one holder. A player holds at most one rope or line.
- The holder is written only by the server, in one step that reads and writes it together (US-036).
- Every machine reads the same anchor, length, bottom, holder and source for a rope, and draws it, its coil included, in the same place (MP-01).

## 3. The hook

This machine covers the thrown hook, the 40mm grapple round and the placed hook. The grapple gun's hook is in section 5.

```
 IN_INVENTORY ──throw / fire──▶ IN_FLIGHT ──lands, shooter reports──▶ (server decides)
      ▲                                                                 │        │
      │                                                            catch│        │miss
      │ pick up                                                         ▼        ▼
  ON_GROUND ◀──comes to rest── FALLING ◀────────────────────────── CAUGHT     MISSED
      ▲                                                             (rope FREE)
      │
 IN_INVENTORY ──place (server finds an edge)──▶ CAUGHT
 IN_INVENTORY ──place refused──▶ IN_INVENTORY (hint)
 CAUGHT ──rope retrieved──▶ IN_INVENTORY of the player who retrieved it
```

| From | Event | To | Effect |
|---|---|---|---|
| IN_INVENTORY | The player throws or fires it | IN_FLIGHT | The item leaves the inventory, as any thrown or fired magazine does. |
| IN_FLIGHT | It first touches something, and the shooter's machine reports where, on what and the surface's normal | decided by the server | The server reruns the edge, reach, switch and limit checks itself. |
| decided | All checks pass | CAUGHT | A rope goes up (section 2); catch sound. |
| decided | Any check fails | MISSED | Miss sound; the reason is hinted to the shooter when it is the rope limit or a switched-off item (FB-03). |
| MISSED | — | FALLING | The server puts a ground holder with the item at the landing point; it falls under gravity to the ground (FB-01). |
| FALLING | It comes to rest | ON_GROUND | Any player can pick it up (THR-03, GL-02). |
| ON_GROUND | A player picks it up | IN_INVENTORY | The player gets the item it was thrown or fired as. |
| IN_FLIGHT | The shooter disconnects before it lands | gone | The hook is lost: no machine reports its landing. |
| IN_INVENTORY | A player places it and the server finds an edge in reach of their feet | CAUGHT | Rope hangs down the face (PLC-02). |
| IN_INVENTORY | A placement is refused (no edge, limit, switched off) | IN_INVENTORY | Hint (FB-03); the item stays. |
| CAUGHT | Its rope is retrieved | IN_INVENTORY | The item goes to the player who retrieved it. |

A hook on the ground is a hook item in a ground holder, never a grenade-class projectile (THR-03).

## 4. The player on a rope

The same machine holds for a player on the grapple gun's line, with the differences in section 5.

In every state on a rope but CLIMBING_OVER, the player hangs as CLB-14 says: a weight on the rope, taut from the rope's top to their hip, that gravity swings back under the top and the damping brings to rest. The states say what the keys do to the length of rope above the hip and to the swing; none of them sets a path. The player's machine runs the swing each frame and moves its player with it, within the range the server granted (AUTH-06).

```
OFF ──get on (granted)──▶ ON_ROPE ─────────────────────────────────────────┐
                           │  HOLDING ⇄ CLIMBING_UP ⇄ ... (keys)            │
                           │  CLIMBING_DOWN, SLIDING, MOVING_SIDEWAYS,       │
                           │  PUSHING_OFF, AT_TOP, AT_END                    │
                           ├─ climb over at AT_TOP (room) ─▶ CLIMBING_OVER ─▶ OFF (standing on top)
                           ├─ climb over onto a top in reach (room) ─▶ CLIMBING_OVER ─▶ OFF (on that top)
                           ├─ reaches the ground ───────────────────────────▶ OFF (standing)
                           ├─ let go ───────────────────────▶ FALLING ─────▶ OFF
                           ├─ unconscious or dead ──────────▶ FALLING ─────▶ OFF
                           └─ disconnects ───────────────────────────────────▶ (gone; rope FREE)
```

| State | The player | Stamina (CLB-04, without ACE fatigue) | Allowed inputs |
|---|---|---|---|
| HOLDING | Holds on at the length of rope they have above their hip: hangs still straight below the rope's top, or swings back under it and comes to rest (CLB-14). | Recovers as standing still. | Climb up, climb down, slide, move left or right, push off, climb over onto a top in reach (CLB-15), let go; switch weapon, aim and fire (CLB-03). |
| CLIMBING_UP | Shortens the rope above the hip at the hand climb-up speed, slowed by load, and swings on it as it shortens. | Drains at half the sprint rate. | Release the key (to HOLDING), climb down, slide, move left or right as well, push off, climb over onto a top in reach, let go. |
| CLIMBING_DOWN | Lengthens the rope above the hip at the hand climb-down speed, slowed by load. | Drains at half the sprint rate. | Release (HOLDING), climb up, slide, move left or right as well, push off, climb over onto a top in reach, let go. |
| SLIDING | Lengthens the rope above the hip at the slide speed, not slowed by load. | Neither drains nor recovers. | Release (HOLDING), climb up, move left or right as well, push off, climb over onto a top in reach, let go. |
| MOVING_SIDEWAYS | Walks the wall: only move left or move right held, with a face within the wall reach, pushes them along the face with the wall-walk push while slower than the sideways speed, slowed by load, against gravity's pull back under the top (CLB-11). Held together with climb up, climb down or slide, the state is that one, with the push added. | Drains as climbing up; blocked at zero stamina. | Release (HOLDING, and swings back under the top), climb up, climb down, slide, push off, climb over onto a top in reach, let go. |
| PUSHING_OFF | From the push until they are back within the wall reach of the face, moving toward it: swings out with the push-off speed, straight out or to one side, and back onto the face, where the keep-out stops them; the rope above the hip lengthens meanwhile with climb down or slide held (CLB-12). Back on the face, the state the held keys give. | Drains as climbing up while it lasts; refused at zero stamina. | Climb down, slide, climb over onto a top in reach, let go (leaves with the velocity they have). Move left and move right do nothing until they are back on the face. |
| AT_TOP | Hangs still just below the lip, straight below the anchor (CLB-06), or, on a rope that swings, at a lip the rope lies over (CLB-13). | Recovers as standing still. | Climb over, climb down, slide, let go. |
| AT_END | Holds on at the bottom end of a rope that ends above the ground, and swings there as in HOLDING (CLB-07). | Recovers as standing still. | Climb up, move left or right, push off, climb over onto a top in reach, let go. Climb down and slide do nothing. |
| CLIMBING_OVER | Goes over the lip onto the top, at the anchor or onto a top beside the rope (CLB-15), and ends crouched; takes the time of the climb-over movement. | Neither drains nor recovers. | None. |

| From | Event | Guard | To |
|---|---|---|---|
| OFF | Get on at the bottom, or along the rope | Granted by the server | HOLDING, at the point of the rope nearest the player's hip, at rest, with the length of rope above that point. |
| OFF | Get on from the top, standing at the anchor | Granted by the server | AT_TOP. |
| ON_ROPE | Climb up held | Stamina above zero | CLIMBING_UP; refused with the "out of stamina" hint otherwise. |
| ON_ROPE, not AT_TOP or CLIMBING_OVER | Move left or right held | A face within the wall reach (CLB-11); stamina above zero | MOVING_SIDEWAYS, or the vertical state with the wall-walk push added; nothing without a face. |
| ON_ROPE, not AT_TOP or CLIMBING_OVER | Push off | A face within the wall reach, not moving away from it (CLB-12); stamina above zero | PUSHING_OFF; refused with the "out of stamina" hint at zero; nothing without a face. |
| ON_ROPE, not AT_TOP or CLIMBING_OVER | Climb over | A top with an edge within the reach to step off of the feet, and room above its lip for a crouching player (CLB-15, CLB-08) | CLIMBING_OVER onto that top, then OFF, crouched on it; the rope is FREE. Without room: stays where they are, "no room" hint. With no top in reach: nothing. |
| CLIMBING_UP | Reaches the anchor | — | AT_TOP. |
| CLIMBING_DOWN, SLIDING | Reaches the bottom end above the ground | — | AT_END. |
| CLIMBING_DOWN, SLIDING | Reaches the ground | — | OFF, standing; the rope is FREE. |
| CLIMBING_DOWN, SLIDING | Reaches a top the rope lies across, at least the room-to-climb-over depth deep (rope that swings, CLB-13) | — | OFF, standing on it; the rope is FREE. |
| CLIMBING_UP | Reaches the lip of such a top (CLB-13) | — | AT_TOP at that lip. |
| AT_TOP | Climb over | Room above the lip for a crouching player (CLB-08) | CLIMBING_OVER, then OFF, crouched on the top. Without room: stays AT_TOP, "no room" hint. |
| ON_ROPE | Let go | — | FALLING with the velocity they had, mid-swing included; normal fall damage (CLB-02, CLB-14). |
| ON_ROPE | Unconscious or dead | — | Released at once, whole body, falls (CLB-05). |
| ON_ROPE | Hit, stays conscious and able to move | — | Unchanged (CLB-05). |
| ON_ROPE | Anything else: feet touch a surface, the body is kept out of a surface (CLB-14), server lag, another rope changes, a remote call is blocked | — | Unchanged (CLB-10, MP-05). |
| ON_ROPE | The rope is removed by Zeus or broken by the engine | — | FALLING (MSN-02, ROPE-07). |

Weapons (CLB-03, CLB-09): the player keeps the weapon held when getting on. On the rope they can switch between their primary weapon and their sidearm, aim and fire. The mod's own animation states let them turn, use the sights and reload as standing still does: the rope is tied to them at the hip, as to a harness, so both hands are free and the weapon in hand stays up and usable while they move as well as while they hold still, swinging included: the user's decision of 2026-12-17 (`human:casvanluijtelaar`), as Advanced Grappling's climber does. Climbing over takes both hands: the rifle is slung and the sidearm holstered for it. They look up and down with their own mouse in every rope state they can act in, climbing and sliding included. They aim and turn with their own mouse, switch weapons with their own weapon keys and open the scroll menu as they do standing still. They turn about the rope at their hip: with their feet on a wall as far to each side as a body turns over feet that stay where they are, and off the wall all the way round; the rope hangs far enough off the face for their body to have room at every turn (CLB-03, CLB-14). A player attached to an object does not turn, aim the weapon, use the sights or reload by their own mouse and keys, and their scroll menu does not open (`research/05-engine-player-on-rope.md`), so the climber hangs from nothing, moved by their own machine, as Advanced Urban Rappelling's rappelling player is: the user's decision of 2026-12-16 (`human:casvanluijtelaar`) bases how a player uses their weapons, looks around and uses the scroll menu on a rope on that mod (`research/01-advanced-grappling.md`, section 8.10). On leaving the rope they hold the weapon they last held on it.

## 5. The grapple gun

The gun's state belongs to the gun in the player's hands and is kept by the server for that player.

```
LOADED ──fire──▶ HOOK_OUT ──server: catch──▶ ON_LINE ──player leaves the line──▶ REELING ──hook back──▶ LOADED
                    │                                                              ▲
                    └──server: miss, or beyond maximum range───────────────────────┘
any state but LOADED ──trigger──▶ dry click, nothing launches (ITM-04)
DISABLED (item switched off) ──trigger──▶ dry click, "switched off" hint
```

| State | Meaning | Ends when |
|---|---|---|
| LOADED | The hook is in the gun. | The player fires. |
| HOOK_OUT | The hook is in flight on its line. | The server decides catch or miss. A hook that passes the maximum range is a miss (GUN-06). |
| ON_LINE | The player is the holder of the line; they move as on a rope (section 4) but at the motor speed, with no stamina change and no load factor (GUN-02, GUN-07). Substates HOLDING, MOTOR_UP, MOTOR_DOWN, AT_TOP; they do not swing, and walking the wall and pushing off do nothing on the line (CLB-11, CLB-12, CLB-14). No other player can get on (GUN-05). | The player climbs over, lets go, reaches the ground, falls unconscious or dies, or disconnects (GUN-03). |
| REELING | The line reels the hook back into the gun. Nothing remains on the edge (GUN-03). It takes the line's length out divided by the reel-in speed. | The hook is back. |
| DISABLED | The server has the grapple gun switched off (CFG-02). | The admin switches it on. |

The line is not counted against the rope limit and is never a rope: it cannot be got on by another player, retrieved or left behind. The gun takes the handgun slot. A player on the line cannot drop the gun or hand it over. A gun dropped or handed over while its hook is out, off the line, goes to REELING as on a miss, and whoever holds it when the hook is back can fire it.
