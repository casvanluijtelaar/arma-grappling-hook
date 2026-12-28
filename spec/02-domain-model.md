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
| Loose rope | The rope tied to a hook in flight, one that falls or a missed one (ROPE-11), the game's own rope, trailing, falling and lying by the game's physics. | One rope on every machine, made by the thrower's; where its free part lies is each machine's own and may differ. | The machine where the thrower is local makes it and holds its end to the hook in flight; once the hook falls the engine moves it with the hook. | The rope laid from the hook takes its place, or the missed hook is picked up or goes. |
| Anchor | An invisible object of the mod's own class at a hook, on the lip of an edge or where a hook with no edge came to rest, from which one rope runs. It carries the rope's state. | Every machine. | The server only. | The rope is removed. |
| Rope | The state the server keeps for a rope on its anchor, and the rope each machine with a player draws from that state and the holder's hip it sees: local objects (C4) posed from the hook through the corners the server laid (ROPE-10), coiled at the end, and through the holder's hip on the part they climb, with the bare hook at the anchor (ROPE-01, ROPE-05). | The state on every machine; the drawn rope on each machine with a player. | The server only, for the state; each machine draws its own. | Retrieved, removed by Zeus, its anchor deleted by the engine, or the mission ends. |
| Holder | The one player on a rope, hanging from it. | Every machine reads it from the rope's state. | The server only. | The player gets off, falls, or disconnects. |
| Falling hook | A hook that found no edge where it touched, falling and sliding until it lies still, shown as the bare hook with its loose rope. Nobody can take it. | Every machine. | The server. | Its rope goes up from where it lies. |
| Missed hook | A hook that may leave no rope (THR-03): a hook item lying where it fell in a ground holder, shown as the bare hook lying flat with its loose rope. | Every machine, a player who joins later included. | The server. | A player picks it up, or the mission ends. |
| Rope count | How many ropes are up, editor and Zeus ropes and those of hooks that lie with no edge included, and the ropes being laid. Loose ropes are not counted. | The server. | The server. | The mission. |
| Settings | Every tunable value and item switch (CFG-01, CFG-02, CFG-03). | Every machine, with the server's value. | The server admin, through CBA settings. | Changed by the admin. |

Rules that hold for every thing above:

- The server creates and deletes every anchor, falling hook and missed hook, and with the anchor the rope's state. A client never creates one, so nothing a player put up depends on that player's machine (MP-03). A machine with a player draws each rope from its state and deletes what it drew when the rope comes down.
- A player's unit is moved only by that player's own machine, and only within what the server has granted (`06-non-functional-requirements.md`, AUTH-06).
- Every object the mod creates is of the mod's own class, or a local object a machine draws a rope, a loose rope or the hook on the lip with, shows as nothing but a rope or a hook, carries no inventory except a missed hook's own ground holder, and is not a static weapon, vehicle or other class other mods act on (ROPE-08).

## 2. The rope

### State

| Key | Meaning |
|---|---|
| anchor | The anchor object, and its position at the hook. |
| caught | Whether the hook holds on an edge, or lies where it came to rest (THR-03). |
| facing | The direction the rope leaves the hook in: from a lip, out over the drop. |
| corners | The points the rope runs through, straight from one to the next, from the hook to the rope's end (ROPE-10). Worked out once by the server. |
| parts | The parts that can be climbed (CLB-13), each with its top, its bottom and its facing, out from the wall. |
| spare | The length left over, which lies as a coil at the rope's end. |
| length | The rope's fixed length in metres, from the item's version (ROPE-02), or the length set for an editor or Zeus rope. |
| bottom | The rope's end, its last corner: on the ground, or in the air where the rope runs out on its way down. |
| item | The item class a retrieval gives back (RET-01). |
| source | `thrown`, `40mm`, `gun`, `placed`, `editor` or `zeus`. |
| holder | The unit on the rope, or nobody. |
| holderPart | The part the holder is on. |
| holderHeight | The height on that part the holder has reached, kept by the holder's machine and read by the server. |

### States and transitions

```
            catch / rest / place / editor / Zeus place  (server, count < limit)
   (none) ───────────────────────────────────────────────▶ FREE
                                                          │  ▲
                          get on (server grants) ─────────┘  │ holder leaves:
                                                          ▼  │ let go, climb over, steps off at the ground,
                                                         HELD │ feet on solid ground (CLB-16),
                                                          │  │ unconscious, dead, disconnects,
                                                          │  │ put in a vehicle or moved away (CLB-10)
                                                          │  │
                       retrieve while HELD: refused ──────┘  │
                                                             │
   FREE ── retrieve (server grants) ───────────────▶ REMOVED (retrieved)
   FREE or HELD ── Zeus removes ────────────────────▶ REMOVED (by Zeus; a holder falls)
   FREE or HELD ── the engine breaks or deletes it ─▶ REMOVED (broken; a holder falls; the hook drops)
```

| From | Event | Guard, checked on the server | To | Effect |
|---|---|---|---|---|
| none | A hook catches or comes to rest, a hook is placed, an editor rope starts, Zeus places one | An edge (ROPE-03), but for a hook that came to rest; the item is switched on (CFG-02); rope count below the limit (CFG-03) | FREE | Count + 1; the rope's corners and parts worked out (ROPE-10); anchor and rope created at the hook. A placed hook makes its cling (FB-02). |
| FREE | A player asks to get on | The player is alive and awake, not on another rope, within reach of a part of the rope that can be climbed (`04`, section 1) | HELD | Holder set, and the part: of those in reach the one the player faces, or the nearest where they face none (CLB-13); the player's machine starts moving the player. |
| FREE | A second player asks in the same moment | Holder already set by the first | FREE→HELD stays with the first | The second is refused with the "rope taken" hint (FB-03). |
| HELD | Anyone else asks to get on | Holder set | HELD | Refused, "rope taken". |
| HELD | The holder lets go, climbs over, steps off at the ground, or their feet come down on solid ground anywhere else (CLB-16) | Request from the holder's own machine | FREE | Holder cleared; the rope stays where it was. |
| HELD | The holder is put into a vehicle or moved away by the mission, an admin or another mod (CLB-10) | Seen on the holder's machine; the vehicle on the server too, whichever first | FREE | Holder cleared; the player stays where they were put. |
| HELD | The holder asks to get on a rope, this one or another | The request was sent after the holder's machine had the grant of this one | FREE, then as any request | A player who asks is on no rope: the server never heard them leave (MP-02). |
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
- Every machine reads the same anchor, corners, parts, length, holder and source for a rope, and draws it, its coil included, in the same place (MP-01).

## 3. The hook

This machine covers every hook: the thrown hook, the gun hook fired from the grapple gun, the 40mm grapple round and the placed hook.

```
 IN_INVENTORY ──throw / fire──▶ IN_FLIGHT ──touches, shooter reports──▶ (server decides)
                                                  │              │        │
                                             edge │      no edge │        │ no rope allowed
                                                  ▼              ▼        ▼
                                               CAUGHT ◀─edge─ FALLING   MISSED
                                           (rope FREE)           │        │
                                                      lies still │        │ comes to rest
                                                                 ▼        ▼
                                                              LYING    ON_GROUND
                                                        (rope FREE)
 CAUGHT or LYING ──rope retrieved──▶ IN_INVENTORY of the player who retrieved it
 ON_GROUND ──picked up──▶ IN_INVENTORY of the player who took it
 IN_INVENTORY ──place (server finds an edge)──▶ CAUGHT
 IN_INVENTORY ──place refused──▶ IN_INVENTORY (hint)
```

| From | Event | To | Effect |
|---|---|---|---|
| IN_INVENTORY | The player throws or fires it | IN_FLIGHT | The item leaves the inventory or the weapon, as any thrown or fired magazine does. The bare hook flies, its loose rope tied to it (ROPE-11). |
| IN_FLIGHT | It first touches something, and the shooter's machine reports where, on what and the surface's normal | decided by the server | The hook makes its cling there (FB-02). The server runs the switch, flight, limit and edge checks itself (PR-04). |
| decided | The hook may leave a rope, and an edge is near where it touched (ROPE-03) | CAUGHT | A rope goes up from the lip (section 2) in the loose rope's place. |
| decided | The hook may leave a rope, and no edge is near | FALLING | It falls and slides, its loose rope with it (FB-01). |
| FALLING | It lies still, and an edge is near there | CAUGHT | As above. |
| FALLING | It lies still, with no edge near | LYING | A rope goes up from where it lies (THR-03), in the loose rope's place. |
| decided | The hook may leave no rope: switched off, over the limit, or a report the server does not accept | MISSED | The server puts a ground holder with the item at the touched point; it falls under gravity, its loose rope with it. The reason is hinted to the shooter when it is the rope limit or a switched-off item (FB-03). |
| MISSED | It comes to rest | ON_GROUND | It lies with its loose rope. Any player can pick it up (THR-03, GL-02, GUN-04). |
| ON_GROUND | A player picks it up | IN_INVENTORY | The player gets the item it was thrown or fired as. |
| IN_FLIGHT | The shooter disconnects before it lands | gone | The hook is lost: no machine reports its landing. |
| IN_INVENTORY | A player places it and the server finds an edge in reach of their feet | CAUGHT | Rope hangs down the face (PLC-02). |
| IN_INVENTORY | A placement is refused (no edge, limit, switched off) | IN_INVENTORY | Hint (FB-03); the item stays. |
| CAUGHT, LYING | Its rope is retrieved | IN_INVENTORY | The item goes to the player who retrieved it. |

A hook on the ground is a rope's anchor (LYING) or a hook item in a ground holder (ON_GROUND), never a grenade-class projectile (THR-03).

## 4. The player on a rope

The same machine holds on every rope. A player with the grapple gun in hand climbs by its motor (section 5), in the same states.

In every state on a rope but CLIMBING_OVER, the player hangs as CLB-14 says: a weight on the rope, taut from the rope's top to their hip, that gravity swings back under the top and the damping brings to rest. The states say what the keys do to the length of rope above the hip and to the swing; none of them sets a path. The player's machine runs the swing each frame and moves its player with it, within the range the server granted (AUTH-06).

```
OFF ──get on (granted)──▶ ON_ROPE ─────────────────────────────────────────┐
                           │  HOLDING ⇄ CLIMBING_UP ⇄ ... (keys)            │
                           │  CLIMBING_DOWN, SLIDING, MOVING_SIDEWAYS,       │
                           │  PUSHING_OFF, AT_TOP, AT_END                    │
                           ├─ climb over at AT_TOP (room) ─▶ CLIMBING_OVER ─▶ OFF (standing on top)
                           ├─ climb over onto a top in reach (room) ─▶ CLIMBING_OVER ─▶ OFF (on that top)
                           ├─ reaches the ground ───────────────────────────▶ OFF (standing)
                           ├─ feet come down on solid ground (room) ───────▶ OFF (standing or crouched, CLB-16)
                           ├─ let go ───────────────────────▶ FALLING ─────▶ OFF
                           ├─ unconscious or dead ──────────▶ FALLING ─────▶ OFF
                           └─ disconnects ───────────────────────────────────▶ (gone; rope FREE)
```

| State | The player | Stamina (CLB-04, without ACE fatigue) | Allowed inputs |
|---|---|---|---|
| HOLDING | Holds on at the length of rope they have above their hip: hangs still straight below the rope's top, or swings back under it and comes to rest (CLB-14). | Recovers as standing still. | Climb up, climb down, slide, move left or right, push off, climb over onto a top in reach (CLB-15), let go; switch weapon, aim and fire (CLB-03). |
| CLIMBING_UP | Shortens the rope above the hip at the hand climb-up speed, slowed by load, or by motor at the motor speed, and swings on it as it shortens. | Drains at half the sprint rate; by motor neither drains nor recovers. | Release the key (to HOLDING), climb down, slide, move left or right as well, push off, climb over onto a top in reach, let go. |
| CLIMBING_DOWN | Lengthens the rope above the hip at the hand climb-down speed, slowed by load, or by motor at the motor speed. | Drains at half the sprint rate; by motor neither drains nor recovers. | Release (HOLDING), climb up, slide, move left or right as well, push off, climb over onto a top in reach, let go. |
| SLIDING | Lengthens the rope above the hip at the slide speed, not slowed by load. | Neither drains nor recovers. | Release (HOLDING), climb up, move left or right as well, push off, climb over onto a top in reach, let go. |
| MOVING_SIDEWAYS | Walks the wall: only move left or move right held, with a face within the wall reach, pushes them along the face with the wall-walk push while slower than the sideways speed, slowed by load, against gravity's pull back under the top (CLB-11). Held together with climb up, climb down or slide, the state is that one, with the push added. | Drains as climbing up; blocked at zero stamina. | Release (HOLDING, and swings back under the top), climb up, climb down, slide, push off, climb over onto a top in reach, let go. |
| PUSHING_OFF | From the push until they are back within the wall reach of the face, moving toward it: swings out with the push-off speed, straight out or to one side, and back onto the face, where the keep-out stops them; the rope above the hip lengthens meanwhile with climb down or slide held (CLB-12). Back on the face, the state the held keys give. | Drains as climbing up while it lasts; refused at zero stamina. | Climb down, slide, climb over onto a top in reach, let go (leaves with the velocity they have). Move left and move right do nothing until they are back on the face. |
| AT_TOP | Hangs still just below the top of the part they climb: straight below the anchor (CLB-06), or at another edge the rope hangs over (CLB-13). | Recovers as standing still. | Climb over, climb down, slide, let go. |
| AT_END | Holds on at the bottom end of a rope that ends above the ground, and swings there as in HOLDING (CLB-07). | Recovers as standing still. | Climb up, move left or right, push off, climb over onto a top in reach, let go. Climb down and slide do nothing. |
| CLIMBING_OVER | Goes over the lip onto the top, at the anchor, at another edge the rope hangs over (CLB-13) or onto a top beside the rope (CLB-15), and ends crouched; takes the time of the climb-over movement. | Neither drains nor recovers. | None. |

| From | Event | Guard | To |
|---|---|---|---|
| ON_ROPE, not AT_TOP or CLIMBING_OVER | A swing or a climb puts solid ground under the feet, other than the ground at the rope's foot (section 1 of `04`, "Ground under the feet") | Room above it for at least a crouch | OFF, standing or crouched on it, as at the rope's foot; the rope is FREE and stays where it was (CLB-16). Without room: unchanged. |
| OFF | Get on at the bottom, or along the rope | Granted by the server | HOLDING, on the part they face of those in reach, or the nearest where they face none (CLB-13), at its point nearest their hip, at rest, with the length of rope above that point. |
| OFF | Get on from the top, standing at the anchor or at another edge the rope hangs over (CLB-13) | Granted by the server, the part picked as in the row above | AT_TOP of the part below. |
| ON_ROPE | Climb up held | Stamina above zero, or the grapple gun in hand | CLIMBING_UP; refused with the "out of stamina" hint otherwise. |
| ON_ROPE, not AT_TOP or CLIMBING_OVER | Move left or right held | A face within the wall reach (CLB-11); stamina above zero | MOVING_SIDEWAYS, or the vertical state with the wall-walk push added; nothing without a face. |
| ON_ROPE, not AT_TOP or CLIMBING_OVER | Push off | A face within the wall reach, not moving away from it (CLB-12); stamina above zero | PUSHING_OFF; refused with the "out of stamina" hint at zero; nothing without a face. |
| ON_ROPE, not AT_TOP or CLIMBING_OVER | Climb over | A top with an edge within the reach to step off of the feet, and room above its lip for a crouching player (CLB-15, CLB-08) | CLIMBING_OVER onto that top, then OFF, crouched on it; the rope is FREE. Without room: stays where they are, "no room" hint. With no top in reach: nothing. |
| CLIMBING_UP | Reaches the anchor | — | AT_TOP. |
| CLIMBING_UP, CLIMBING_DOWN, SLIDING | Meets a surface over the head, or under the feet that is no ground to stand on (section 1 of `04`, "A surface over the head or under the feet") | — | The length above the hip stops changing there; the state stays while the key is held (CLB-14). |
| CLIMBING_DOWN, SLIDING | Reaches the bottom end above the ground | — | AT_END. |
| CLIMBING_DOWN, SLIDING | Reaches the ground | — | OFF, standing; the rope is FREE. |
| CLIMBING_DOWN, SLIDING | Feet come down on what the rope lies across (CLB-13) | Room above it for at least a crouch (CLB-16) | OFF, on it; the rope is FREE (CLB-16). |
| CLIMBING_UP | Reaches another edge the rope hangs over (CLB-13) | — | AT_TOP there. |
| CLIMBING_UP, CLIMBING_DOWN, SLIDING | Reaches a slight bend within the part (CLB-13) | — | Unchanged: they go on past it. |
| AT_TOP | Climb over | Room above the lip for a crouching player (CLB-08) | CLIMBING_OVER, then OFF, crouched on the top. Without room: stays AT_TOP, "no room" hint. |
| ON_ROPE | Let go | — | FALLING with the velocity they had, mid-swing included; normal fall damage (CLB-02, CLB-14). |
| ON_ROPE | Unconscious or dead | — | Released at once, whole body, falls (CLB-05). |
| ON_ROPE | Put into a vehicle, or moved more than 5 m in one frame, by the mission, an admin or another mod | — | OFF, where they were put; the rope is FREE (CLB-10, MP-02). |
| ON_ROPE | Hit, stays conscious and able to move | — | Unchanged (CLB-05). |
| ON_ROPE | Anything else: feet touch a surface, the body is kept out of a surface (CLB-14), server lag, another rope changes, a remote call is blocked | — | Unchanged (CLB-10, MP-05). |
| ON_ROPE | The rope is removed by Zeus or broken by the engine | — | FALLING (MSN-02, ROPE-07). |

Weapons (CLB-03, CLB-09): the player keeps the weapon held when getting on. On the rope they can switch between their primary weapon and their sidearm, aim and fire. The mod's own animation states let them turn, use the sights and reload as standing still does: the rope is tied to them at the hip, as to a harness, so both hands are free and the weapon in hand stays up and usable while they move as well as while they hold still, swinging included: the user's decision of 2026-12-17 (`human:casvanluijtelaar`), as Advanced Grappling's climber does. Climbing over takes both hands: the rifle is slung and the sidearm holstered for it. They look up and down with their own mouse in every rope state they can act in, climbing and sliding included. They aim and turn with their own mouse, switch weapons with their own weapon keys and open the scroll menu as they do standing still. They turn about the rope at their hip: with their feet on a wall as far to each side as a body turns over feet that stay where they are, and off the wall all the way round; the rope hangs far enough off the face for their body to have room at every turn (CLB-03, CLB-14). A player attached to an object does not turn, aim the weapon, use the sights or reload by their own mouse and keys, and their scroll menu does not open (`research/05-engine-player-on-rope.md`), so the climber hangs from nothing, moved by their own machine, as Advanced Urban Rappelling's rappelling player is: the user's decision of 2026-12-16 (`human:casvanluijtelaar`) bases how a player uses their weapons, looks around and uses the scroll menu on a rope on that mod (`research/01-advanced-grappling.md`, section 8.10). On leaving the rope they hold the weapon they last held on it.

## 5. The grapple gun

The gun is a weapon of the handgun slot whose magazines are its own gun hooks, short and long, one at a time, and has no state of its own: it is loaded or empty, as the engine keeps any weapon (ITM-04). Firing empties it. A player loads it again by the game's own reload, with a gun hook they carry, one they retrieved with its rope or a missed one they picked up. What becomes of the hook is section 3, and of its rope section 2: the gun's rope is a rope, counted against the rope limit, and goes on without the gun and without the player who fired it.

| The gun | What it does |
|---|---|
| Loaded, trigger pulled | Fires the hook with its loose rope. |
| Empty, trigger pulled | Dry click, nothing launches. |
| In hand, loaded or empty, its player climbing up or down a rope | Its motor moves them: the motor speed, no load factor, no stamina drained or recovered (GUN-07). |
| In the holster, or switched off by the server (CFG-02) | Moves nobody; its player climbs by hand. A hook fired from a switched-off gun falls as a miss. |

The motor follows the weapon in hand from frame to frame, so a player who draws the gun halfway up goes on by motor and one who puts it away goes on by hand. It drives climbing up and climbing down alone: sliding, walking the wall and pushing off are the same with and without it.
