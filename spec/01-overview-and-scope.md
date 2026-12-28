---
type: Specification
title: Overview and scope
description: "What arma-grappling-hook is, who it serves, what the first version includes and leaves out, how the spec is laid out and which words it uses with a fixed meaning."
status: stable
generated: { by: "claude-code/writer", at: 2026-11-01T21:00:00+01:00 }
verified: [{ by: "human:casvanluijtelaar", at: 2026-11-01T21:52:53+01:00 }]
---

# Overview and scope

## What the mod is

arma-grappling-hook is an Arma 3 multiplayer mod for milsim units. It gives players four ways to get a hook onto an edge (ITM-01): a hook thrown by hand, a 40mm grapple round fired from a grenade launcher, a grapple gun that fires a hook further than a hand throws, and a hook placed by hand at an edge the player stands on. Each leaves a rope that any player can climb, slide down and retrieve. The grapple gun attaches the player who fired it to its rope, and its motor takes a player who holds it up and down any rope faster than by hand.

The mod is milsim first (GEN-02): climbing is slow, costs stamina and depends on load; ropes are visible to the enemy; hooks are quiet but not silent. Every rule is decided by the server (MP-04), and the mod behaves the same in singleplayer, on a player-hosted server and on a dedicated server, Windows or Linux (GEN-01).

"arma-grappling-hook" is a working name. The mod is released as Advanced Grappling, as an update of the Workshop item of that name, 3123207499, the predecessor's (`research/01-advanced-grappling.md`, `research/17-releasing-on-the-workshop.md`), by the user's decision of 2026-12-22 (`human:casvanluijtelaar`). Nothing in the spec or the mod depends on either name (GEN-04).

## Who it serves

| Role | What they do with the mod | Stories |
|---|---|---|
| [Player](roles/player.md) | Throws, fires, places and climbs; retrieves ropes and picks up missed hooks. | `stories/player/` |
| [Mission maker](roles/mission-maker.md) | Places ropes in the editor and hands out hooks in loadouts and crates. | `stories/mission-maker/` |
| [Zeus](roles/zeus.md) | Places and removes ropes while a mission runs. | `stories/zeus/` |
| [Server admin](roles/server-admin.md) | Switches items on and off, tunes values, sets the rope limit, sets the server up. | `stories/server-admin/` |

## In scope for the first version

- The four items, all but the grapple gun in a short and a long version (ITM-01, ITM-02); the gun fires its own gun hooks, short and long (ITM-04).
- Ropes that hang from an edge or lie from where a hook stopped, lie over the roofs, balconies, walls and rocks under them (ROPE-10), and can be climbed, slid down, swung on, walked along sideways, pushed off from, let go of, climbed over at the top, stepped off onto a balcony, ledge or sill beside them, and retrieved (ROPE, CLB, RET).
- Hooks that trail their rope in flight (ROPE-11).
- The grapple gun, its gun hooks as its ammunition, a rope that holds back and catches the player it attaches, and its motor on any rope (GUN).
- Ropes placed in the editor and by Zeus (MSN).
- Server settings for every tunable value, switches per item and a rope limit (CFG).
- Rebindable keys, interaction-menu actions and ACE interaction (CTL).
- Join in progress, disconnects, respawn and server authority (MP, `06-non-functional-requirements.md`).
- Vanilla Arma 3 with CBA, with and without ACE3, with ACE3 Advanced Throwing and with Animated Grenade Throwing, alongside Enhanced Movement Rework (CMP).
- Singleplayer, player-hosted and dedicated servers, Windows and Linux dedicated servers (GEN-01), each run by the checks by themselves, the player-hosted and Linux servers from M16 (`07-tech-stack.md`, section 6.7).
- The mod's own animation states for climbing, holding, sliding, walking the wall, pushing off, swinging, weapons on the rope and climbing over.

## Later versions

- RHS, CUP and 3CB launchers and buildings (CMP-03, DEF-01).
- Climbing that drains ACE's advanced fatigue reserves (DEF-02).
- Ropes with physics of the mod's own: a rope that swings and settles (ROPE-09, DEF-03). Release 0.1.0 ships the posed rope, the user's decision of 2026-12-18 (`human:casvanluijtelaar`) after SPK-10 measured the physics at several times its budget; the swaying stays deferred, the user's decision of 2026-12-22 (`human:casvanluijtelaar`).
- A rope that falls when its anchor is destroyed.
- Climbing over into a standing, crouching or prone end pose, chosen by the room above the edge.
- AI that notices hooks and ropes and reacts to them.

## Out of scope

- Hooks on vehicles and ships.
- AI using hooks or ropes, and AI climbing a rope on a player's order.
- Cutting a rope, or breaking it with damage (ROPE-06).
- Compatibility with other rope, rappelling and zipline mods, and stretchers on ropes.

## How the spec is laid out

| File | What it holds |
|---|---|
| `client-requirements.md` | The ID and the client's statement of every functional requirement. |
| `01-overview-and-scope.md` | This file. |
| `02-domain-model.md` | The things the mod is made of and the state machines of the rope, the hook and the player on a rope, and the grapple gun. |
| `03-processes.md` | Every process end to end: who does what on which machine, what the server checks, and what each player sees. |
| `04-functional-requirements.md` | Every functional requirement stated precisely, with its values. |
| `05-integrations.md` | How the mod uses CBA, ACE3 and Animated Grenade Throwing, and how it stays out of Enhanced Movement Rework's way. |
| `06-non-functional-requirements.md` | Server authority and anti-cheat, multiplayer performance, platforms. |
| `07-tech-stack.md` | Engineering principles, stack, build, gates, source folders and the contract the code and the acceptance suite are held to. |
| `08-open-questions.md` | Every decision still open, with a recommendation and a reason. |
| `roles/`, `stories/` | One Role per role, one User Story per file. `stories/coverage.md` maps every requirement to its stories. |

A requirement is cited by its ID. A decision the spec cannot settle goes into `08-open-questions.md` with a recommendation; once it is answered, the answer is written into the requirement in place and the question is dropped.

## Words with a fixed meaning

- **Item.** One of the four things a player carries: the thrown hook, the 40mm grapple round, the grapple gun with its gun hook, the placed hook. The short and long versions of an item are separate classes of the same item.
- **Hook.** The physical hook of an item, in the inventory, in flight, on an edge or on the ground.
- **Bare hook.** The hook without the bundle of rope it is carried with, as it looks in flight, on an edge and after a miss.
- **Edge.** A line where a top surface meets a drop, as `04-functional-requirements.md` defines it under ROPE-03.
- **Lip.** The point of an edge where a hook holds.
- **Anchor.** The point a rope runs from, at its hook, on a lip or where a hook with no edge came to rest, and the invisible object the mod puts there to carry the rope and its state.
- **Rope.** What runs from an anchor and can be climbed where it hangs: any rope left by a thrown hook, a 40mm round, the grapple gun, a placed hook, the editor or Zeus.
- **Loose rope.** The rope tied to a hook that has no rope of its own laid: it trails from a hook in flight or falling, and lies with a missed hook. It cannot be got on or retrieved, and goes when the rope is laid or with its hook.
- **Part.** A stretch of a rope that hangs or lies steep, high enough to climb, with a top, a bottom and a facing (ROPE-10, CLB-13).
- **Stop.** A top a rope lies across with room to stand on it, where a climb ends (CLB-13).
- **Crest.** Where a rope goes up one side of something and down the other over a top that is no stop, such as a wall's (CLB-13).
- **Holder.** The one player on a rope, hanging from it or standing tied to it on solid ground (CLB-16).
- **On foot.** Attached to a rope while walking on one's own feet, as the grapple gun leaves the player who fired it (GUN-02) and a swing or a climb onto solid ground leaves a climber (CLB-16).
- **By hand, by motor.** How a player climbs: by motor with the grapple gun in hand (GUN-07), by hand otherwise.
- **Catch.** The server's decision that a hook holds on an edge. **Rest.** Its decision that a hook with no edge near lies where it stopped, its rope laid from there. **Miss.** Its decision that a hook may leave no rope (THR-03).
- **Free.** A rope with no holder.
- **Hint.** A short text the mod shows one player, through the game's hint display.
- **Server.** The machine that runs the mission: the dedicated server, the host of a player-hosted server, or the player's own machine in singleplayer.
- **Client.** A machine with a player on it, the host of a player-hosted server included.
- **Setting.** A value a server admin can change, through CBA settings (CFG-01). Its default is the value given in `04-functional-requirements.md`.
