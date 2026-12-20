---
type: Specification
title: Domain model
description: "The things arma-grappling-hook is made of, which machine owns each, the state machines of the rope, the hook and the player on a rope, and the grapple gun."
status: stable
generated: { by: "claude-code/writer", at: 2026-11-01T21:00:00+01:00 }
verified: [{ by: "human:casvanluijtelaar", at: 2026-11-01T21:52:53+01:00 }]
---

# Domain model

The words used here are defined in `01-overview-and-scope.md`. The values (speeds, lengths, distances) are in `04-functional-requirements.md`.

## 1. Things and who owns them

| Thing | What it is | Exists on | Written by | Lives until |
|---|---|---|---|---|
| Item | One of nine carried classes: thrown hook short and long, 40mm grapple round short and long, placed hook short and long, the grapple gun, and the gun hook short and long, which the gun alone fires. | Any inventory, crate, weapon or ground holder. | The engine, as for any equipment. | Consumed by a throw, a shot or a placement, or deleted with its container. |
| Hook in flight | The projectile of a thrown hook, a 40mm round or a hook the grapple gun fired, shown as the bare hook pointing along its travel. | Simulated on every machine that sees the shot; only the shooter's copy is trusted for where it lands. | The engine. | It lands. |
| Loose rope | The rope tied to a hook in flight or to a missed hook (ROPE-11), posed along the path its hook flew and falling until it lies on what is below. | Each machine with a player has its own; nothing about it is shared but the hook it is tied to and its length. | Each machine, for itself. | The hook catches, or the missed hook is picked up. |
| Anchor | An invisible object of the mod's own class on the lip of an edge, from which one rope hangs. It carries the rope's state. | Every machine. | The server only. | The rope is removed. |
| Rope | The state the server keeps for a rope on its anchor, and the rope each machine with a player draws from that state and the holder's hip it sees: local simple objects posed from the lip down the face, coiled at the bottom, and through the holder's hip, with the bare hook on the lip (ROPE-01, ROPE-05); with the rope's physics after 0.1.0, a rope that swings and lies over each lip below its anchor (ROPE-09, ROPE-10, DEF-03). | The state on every machine; the drawn rope on each machine with a player. | The server only, for the state; each machine draws its own. | Retrieved, removed by Zeus, its anchor deleted by the engine, or the mission ends. |
| Holder | The one player on a rope, hanging from it or attached to it on foot. | Every machine reads it from the rope's state. | The server only. | The player gets off, falls, or disconnects. |
| Missed hook | A hook item lying where it fell in a ground holder, shown as the bare hook lying flat with its loose rope. | Every machine, a player who joins later included. | The server. | A player picks it up, or the mission ends. |
| Rope count | How many ropes are up, editor and Zeus ropes included. Loose ropes are not counted. | The server. | The server. | The mission. |
| Settings | Every tunable value and item switch (CFG-01, CFG-02, CFG-03). | Every machine, with the server's value. | The server admin, through CBA settings. | Changed by the admin. |

Rules that hold for every thing above:

- The server creates and deletes every anchor and missed hook, and with the anchor the rope's state. A client never creates one, so nothing a player put up depends on that player's machine (MP-03). A machine with a player draws each rope from its state and deletes what it drew when the rope comes down.
- A player's unit is moved only by that player's own machine, and only within what the server has granted (`06-non-functional-requirements.md`, AUTH-06).
- Every object the mod creates is of the mod's own class, or a local object a machine draws a rope, a loose rope or the hook on the lip with, shows as nothing but a rope or a hook, carries no inventory except a missed hook's own ground holder, and is not a static weapon, vehicle or other class other mods act on (ROPE-08).

## 2. The rope

### State

| Key | Meaning |
|---|---|
| anchor | The anchor object, and its position on the lip. |
| facing | The direction out over the drop, in which the rope hangs away from the face. |
| length | The rope's fixed length in metres, from the item's version (ROPE-02), or the length set for an editor or Zeus rope. |
| bottom | The height of the rope's bottom end: the ground under the rope if the rope reaches it, else the anchor height less the length. Computed by the server. |
| item | The item class a retrieval gives back (RET-01). |
| source | `thrown`, `40mm`, `gun`, `placed`, `editor` or `zeus`. |
| holder | The unit on the rope, or nobody. |
| onFoot | Whether the holder is attached on foot (GUN-02) or hangs from the rope. |
| holderHeight | The height on the rope the holder has reached, kept by the holder's machine and read by the server. |

### States and transitions

```
                 catch / place / editor / Zeus place  (server, count < limit)
   (none) ───────────────────────────────────────────────▶ FREE
                                                          │  ▲
                          get on (server grants) ─────────┘  │ holder leaves:
                                                          ▼  │ let go, climb over, steps off at the ground,
                                                         HELD │ a vehicle on foot,
                                                          │  │ unconscious, dead, disconnects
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
| none | A hook the grapple gun fired is caught | As above, and the shooter alive and awake, on foot and on no rope | HELD | As above, with the shooter as holder, on foot (GUN-02). A shooter who is not all of these is not attached, and the rope is FREE. |
| HELD | The holder on foot asks to get on | Within reach of the rope (`04`, CLB-01) | HELD | The holder hangs from the rope; the player's machine starts moving the player. |
| FREE | A player asks to get on | The player is alive and awake, not on another rope, within reach of the rope (`04`, CLB-01) | HELD | Holder set; the player's machine starts moving the player. |
| FREE | A second player asks in the same moment | Holder already set by the first | FREE→HELD stays with the first | The second is refused with the "rope taken" hint (FB-03). |
| HELD | Anyone else asks to get on | Holder set | HELD | Refused, "rope taken". |
| HELD | The holder lets go, climbs over, steps off at the ground | Request from the holder's own machine | FREE | Holder cleared. |
| HELD | The holder on foot falls, and the rope from the anchor to their hip goes taut | Seen on the holder's machine (section 1 of `04`, "A fall caught on foot") | HELD | The holder hangs from the rope at its end, AT_END, and is on foot no more (GUN-02). |
| HELD | The holder's feet come down on solid ground (CLB-16) | Request from the holder's own machine | HELD | The holder is on foot, at the length of rope above their hip. |
| HELD | The holder on foot gets into a vehicle | Seen on the holder's machine or the server, whichever first | FREE | Holder cleared; the player goes on as they were (GUN-02). |
| HELD | The holder is unconscious or dead | Seen on the holder's machine or the server, whichever first | FREE | Holder released at once and falls (CLB-05); holder cleared. |
| HELD | The holder disconnects | Server's disconnect event | FREE | Holder cleared (MP-02). |
| HELD | The holder is null or dead when anyone asks | — | treated as FREE | A missed event never blocks a rope. |
| FREE | A player asks to retrieve | Within reach of any point of the rope | REMOVED | Anchor and rope deleted; count − 1; the item goes to the player (RET-01): an editor or Zeus rope gives the long placed hook, a rope whose item is switched off gives nothing. |
| HELD | A player asks to retrieve | — | HELD | Refused, "someone is on the rope" (RET-02). |
| FREE, HELD | Zeus removes it | Sender is Zeus | REMOVED | A holder falls as if they let go (MSN-02); count − 1. |
| FREE, HELD | The engine breaks or deletes the rope or its anchor | — | REMOVED | A holder falls as if they let go; count − 1; nothing stays blocked; the rope stays down and its hook lies at the anchor's foot as a missed hook (ROPE-07). |

Invariants:

- A rope has at most one holder. A player holds at most one rope.
- The holder is written only by the server, in one step that reads and writes it together (US-036).
- Every machine reads the same anchor, length, bottom, holder and source for a rope, and draws it, its coil included, in the same place (MP-01).

## 3. The hook

This machine covers every hook: the thrown hook, the gun hook fired from the grapple gun, the 40mm grapple round and the placed hook.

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
| IN_INVENTORY | The player throws or fires it | IN_FLIGHT | The item leaves the inventory or the weapon, as any thrown or fired magazine does. The bare hook flies, its loose rope tied to it (ROPE-11). |
| IN_FLIGHT | It is its rope's length from where it left the hand or the muzzle | IN_FLIGHT | The rope has run out: the hook loses its speed there and falls (ROPE-11). |
| IN_FLIGHT | It first touches something, and the shooter's machine reports where, on what and the surface's normal | decided by the server | The server reruns the edge, reach, switch and limit checks itself. |
| decided | All checks pass | CAUGHT | A rope goes up (section 2) in the loose rope's place; catch sound. |
| decided | Any check fails | MISSED | Miss sound; the reason is hinted to the shooter when it is the rope limit or a switched-off item (FB-03). |
| MISSED | — | FALLING | The server puts a ground holder with the item at the landing point; it falls under gravity to the ground (FB-01), its loose rope with it. |
| FALLING | It comes to rest | ON_GROUND | It lies with its loose rope. Any player can pick it up (THR-03, GL-02, GUN-04). |
| ON_GROUND | A player picks it up | IN_INVENTORY | The player gets the item it was thrown or fired as. |
| IN_FLIGHT | The shooter disconnects before it lands | gone | The hook is lost: no machine reports its landing. |
| IN_INVENTORY | A player places it and the server finds an edge in reach of their feet | CAUGHT | Rope hangs down the face (PLC-02). |
| IN_INVENTORY | A placement is refused (no edge, limit, switched off) | IN_INVENTORY | Hint (FB-03); the item stays. |
| CAUGHT | Its rope is retrieved | IN_INVENTORY | The item goes to the player who retrieved it. |

A hook on the ground is a hook item in a ground holder, never a grenade-class projectile (THR-03).

## 4. The player on a rope

The same machine holds on every rope. A player with the grapple gun in hand climbs by its motor (section 5), in the same states.

In every state on a rope but ON_FOOT and CLIMBING_OVER, the player hangs as CLB-14 says: a weight on the rope, taut from the rope's top to their hip, that gravity swings back under the top and the damping brings to rest. The states say what the keys do to the length of rope above the hip and to the swing; none of them sets a path. The player's machine runs the swing each frame and moves its player with it, within the range the server granted (AUTH-06).

```
OFF ──the gun's hook catches (granted)──▶ ON_FOOT ──climb up at the wall, or get on (granted)──▶ ON_ROPE
                                           ├─ falls and the rope goes taut ──▶ ON_ROPE, HOLDING or AT_END
                                           └─ let go, a vehicle, unconscious or dead,
                                              disconnects ──▶ OFF
OFF ──get on (granted)──▶ ON_ROPE ─────────────────────────────────────────┐
                           │  HOLDING ⇄ CLIMBING_UP ⇄ ... (keys)            │
                           │  CLIMBING_DOWN, SLIDING, MOVING_SIDEWAYS,       │
                           │  PUSHING_OFF, AT_TOP, AT_END                    │
                           ├─ climb over at AT_TOP (room) ─▶ CLIMBING_OVER ─▶ OFF (standing on top)
                           ├─ climb over onto a top in reach (room) ─▶ CLIMBING_OVER ─▶ OFF (on that top)
                           ├─ reaches the ground ───────────────────────────▶ OFF (standing)
                           ├─ feet come down on solid ground (room) ───────▶ ON_FOOT, still tied (CLB-16)
                           ├─ let go ───────────────────────▶ FALLING ─────▶ OFF
                           ├─ unconscious or dead ──────────▶ FALLING ─────▶ OFF
                           └─ disconnects ───────────────────────────────────▶ (gone; rope FREE)
```

| State | The player | Stamina (CLB-04, without ACE fatigue) | Allowed inputs |
|---|---|---|---|
| ON_FOOT | Walks, runs, crouches, swims and fights by the game's own movement, tied to the rope at the hip: a shooter at the rope's loose end, the rest of it at their feet (GUN-02), a climber who went onto their feet at the length of rope they had above their hip, the rest hanging on below (CLB-16). Within the length on foot the mod moves nothing; at it, the player's machine takes away the movement that would take them further, and a fall is caught once the rope is taut. | The game's own, as on foot. | Everything the game allows on foot; climb up or climb down at the wall; get on; let go. |
| HOLDING | Holds on at the length of rope they have above their hip: hangs still straight below the rope's top, or swings back under it and comes to rest (CLB-14). | Recovers as standing still. | Climb up, climb down, slide, move left or right, push off, climb over onto a top in reach (CLB-15), let go; switch weapon, aim and fire (CLB-03). |
| CLIMBING_UP | Shortens the rope above the hip at the hand climb-up speed, slowed by load, or by motor at the motor speed, and swings on it as it shortens. | Drains at half the sprint rate; by motor neither drains nor recovers. | Release the key (to HOLDING), climb down, slide, move left or right as well, push off, climb over onto a top in reach, let go. |
| CLIMBING_DOWN | Lengthens the rope above the hip at the hand climb-down speed, slowed by load, or by motor at the motor speed. | Drains at half the sprint rate; by motor neither drains nor recovers. | Release (HOLDING), climb up, slide, move left or right as well, push off, climb over onto a top in reach, let go. |
| SLIDING | Lengthens the rope above the hip at the slide speed, not slowed by load. | Neither drains nor recovers. | Release (HOLDING), climb up, move left or right as well, push off, climb over onto a top in reach, let go. |
| MOVING_SIDEWAYS | Walks the wall: only move left or move right held, with a face within the wall reach, pushes them along the face with the wall-walk push while slower than the sideways speed, slowed by load, against gravity's pull back under the top (CLB-11). Held together with climb up, climb down or slide, the state is that one, with the push added. | Drains as climbing up; blocked at zero stamina. | Release (HOLDING, and swings back under the top), climb up, climb down, slide, push off, climb over onto a top in reach, let go. |
| PUSHING_OFF | From the push until they are back within the wall reach of the face, moving toward it: swings out with the push-off speed, straight out or to one side, and back onto the face, where the keep-out stops them; the rope above the hip lengthens meanwhile with climb down or slide held (CLB-12). Back on the face, the state the held keys give. | Drains as climbing up while it lasts; refused at zero stamina. | Climb down, slide, climb over onto a top in reach, let go (leaves with the velocity they have). Move left and move right do nothing until they are back on the face. |
| AT_TOP | Hangs still just below the lip, straight below the anchor (CLB-06), or at a lip below the anchor that a held rope lies over (CLB-13). | Recovers as standing still. | Climb over, climb down, slide, let go. |
| AT_END | Holds on at the bottom end of a rope that ends above the ground, and swings there as in HOLDING (CLB-07). | Recovers as standing still. | Climb up, move left or right, push off, climb over onto a top in reach, let go. Climb down and slide do nothing. |
| CLIMBING_OVER | Goes over the lip onto the top, at the anchor or onto a top beside the rope (CLB-15), and ends crouched; takes the time of the climb-over movement. | Neither drains nor recovers. | None. |

| From | Event | Guard | To |
|---|---|---|---|
| OFF | The player's grapple gun hook catches | Granted by the server | ON_FOOT, where they stand. |
| ON_FOOT | Climb up or climb down pressed at the wall: within the reach to get on, with a face within the wall reach | Granted by the server | HOLDING as on getting on, then CLIMBING_UP or CLIMBING_DOWN while the key is held. |
| ON_FOOT | Falls, and the rope from the anchor to the hip goes taut (section 1 of `04`) | — | HOLDING at the length on foot, or AT_END where that is the rope's end, with the speed they fell at, swinging as CLB-14 says; no damage. |
| ON_ROPE, not AT_TOP or CLIMBING_OVER | A swing or a climb puts solid ground under the feet, other than the ground at the rope's foot (section 1 of `04`, "Ground under the feet") | Room above it for at least a crouch | ON_FOOT on it, standing or crouched, tied at the length of rope above the hip; the server is told (CLB-16). Without room: unchanged. |
| ON_FOOT | Let go; into a vehicle; unconscious or dead | — | OFF, where they are; the rope is FREE and stays up. |
| OFF, ON_FOOT | Get on at the bottom, or along the rope | Granted by the server | HOLDING, at the point of the rope nearest the player's hip, at rest, with the length of rope above that point. |
| OFF, ON_FOOT | Get on from the top, standing at the anchor | Granted by the server | AT_TOP. |
| ON_ROPE | Climb up held | Stamina above zero, or the grapple gun in hand | CLIMBING_UP; refused with the "out of stamina" hint otherwise. |
| ON_ROPE, not AT_TOP or CLIMBING_OVER | Move left or right held | A face within the wall reach (CLB-11); stamina above zero | MOVING_SIDEWAYS, or the vertical state with the wall-walk push added; nothing without a face. |
| ON_ROPE, not AT_TOP or CLIMBING_OVER | Push off | A face within the wall reach, not moving away from it (CLB-12); stamina above zero | PUSHING_OFF; refused with the "out of stamina" hint at zero; nothing without a face. |
| ON_ROPE, not AT_TOP or CLIMBING_OVER | Climb over | A top with an edge within the reach to step off of the feet, and room above its lip for a crouching player (CLB-15, CLB-08) | CLIMBING_OVER onto that top, then OFF, crouched on it; the rope is FREE. Without room: stays where they are, "no room" hint. With no top in reach: nothing. |
| CLIMBING_UP | Reaches the anchor | — | AT_TOP. |
| CLIMBING_DOWN, SLIDING | Reaches the bottom end above the ground | — | AT_END. |
| CLIMBING_DOWN, SLIDING | Reaches the ground | — | OFF, standing; the rope is FREE. |
| CLIMBING_DOWN, SLIDING | Reaches a top the rope lies across, at least the room-to-climb-over depth deep (CLB-13) | — | ON_FOOT on it, still tied (CLB-16). |
| CLIMBING_UP | Reaches the lip of such a top (CLB-13) | — | AT_TOP at that lip. |
| AT_TOP | Climb over | Room above the lip for a crouching player (CLB-08) | CLIMBING_OVER, then OFF, crouched on the top. Without room: stays AT_TOP, "no room" hint. |
| ON_ROPE | Let go | — | FALLING with the velocity they had, mid-swing included; normal fall damage (CLB-02, CLB-14). |
| ON_ROPE | Unconscious or dead | — | Released at once, whole body, falls (CLB-05). |
| ON_ROPE | Hit, stays conscious and able to move | — | Unchanged (CLB-05). |
| ON_ROPE | Anything else: feet touch a surface, the body is kept out of a surface (CLB-14), server lag, another rope changes, a remote call is blocked | — | Unchanged (CLB-10, MP-05). |
| ON_ROPE | The rope is removed by Zeus or broken by the engine | — | FALLING (MSN-02, ROPE-07). |

Weapons (CLB-03, CLB-09): the player keeps the weapon held when getting on. On the rope they can switch between their primary weapon and their sidearm, aim and fire. The mod's own animation states let them turn, use the sights and reload as standing still does: the rope is tied to them at the hip, as to a harness, so both hands are free and the weapon in hand stays up and usable while they move as well as while they hold still, swinging included: the user's decision of 2026-12-17 (`human:casvanluijtelaar`), as Advanced Grappling's climber does. Climbing over takes both hands: the rifle is slung and the sidearm holstered for it. They look up and down with their own mouse in every rope state they can act in, climbing and sliding included. They aim and turn with their own mouse, switch weapons with their own weapon keys and open the scroll menu as they do standing still. They turn about the rope at their hip: with their feet on a wall as far to each side as a body turns over feet that stay where they are, and off the wall all the way round; the rope hangs far enough off the face for their body to have room at every turn (CLB-03, CLB-14). A player attached to an object does not turn, aim the weapon, use the sights or reload by their own mouse and keys, and their scroll menu does not open (`research/05-engine-player-on-rope.md`), so the climber hangs from nothing, moved by their own machine, as Advanced Urban Rappelling's rappelling player is: the user's decision of 2026-12-16 (`human:casvanluijtelaar`) bases how a player uses their weapons, looks around and uses the scroll menu on a rope on that mod (`research/01-advanced-grappling.md`, section 8.10). On leaving the rope they hold the weapon they last held on it.

## 5. The grapple gun

The gun is a weapon of the handgun slot whose magazines are its own gun hooks, short and long, one at a time, and has no state of its own: it is loaded or empty, as the engine keeps any weapon (ITM-04). Firing empties it. A player loads it again by the game's own reload, with a gun hook they carry, one they retrieved with its rope or one they picked up after a miss. What becomes of the hook is section 3, and of its rope section 2: the gun's rope is a rope, counted against the rope limit, and goes on without the gun and without the player who fired it.

| The gun | What it does |
|---|---|
| Loaded, trigger pulled | Fires the hook with its loose rope. |
| Empty, trigger pulled | Dry click, nothing launches. |
| In hand, loaded or empty, its player climbing up or down a rope | Its motor moves them: the motor speed, no load factor, no stamina drained or recovered (GUN-07). |
| In the holster, or switched off by the server (CFG-02) | Moves nobody; its player climbs by hand. A hook fired from a switched-off gun falls as a miss. |

The motor follows the weapon in hand from frame to frame, so a player who draws the gun halfway up goes on by motor and one who puts it away goes on by hand. It drives climbing up and climbing down alone: sliding, walking the wall and pushing off are the same with and without it.
