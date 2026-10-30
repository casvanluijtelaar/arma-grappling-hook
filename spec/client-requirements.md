---
type: Specification
title: Client requirements
description: "The product requirements for arma-grappling-hook: what the mod does, for whom, and the behaviour it must show, with an ID per requirement."
status: draft
generated: { by: "claude-code/writer", at: 2026-10-30T22:30:00+01:00 }
---

# Client requirements

arma-grappling-hook is an Arma 3 multiplayer mod that lets players get onto and off rooftops, walls and cliffs with a grappling hook and a rope. It is a new build of Advanced Grappling (Steam Workshop item 3123207499), and keeps what that mod did well: a hook you throw, a hook you fire from a 40mm grenade launcher, and a rope you climb.

This document says what the mod does and how it behaves. It does not say what the mod is built from or what it depends on. The research decides that, and `spec/07-tech-stack.md` records it.

## Who it is for

- **Players** in milsim units, who use hooks and ropes to take a building from the roof, cross a wall or get off a cliff.
- **Mission makers**, who place ropes and hand out hooks when they build a mission.
- **Zeus**, who places and removes ropes while a mission runs.
- **Server admins**, who decide which items exist on their server and how they behave.

## Lessons from Advanced Grappling

The players of Advanced Grappling reported these failures. Each one is a requirement here.

- The climb action did not appear in multiplayer (CTL-03).
- The optional ACE addon stopped a dedicated server without ACE from starting (CMP-01).
- Hand-held hooks attached to a wall and hung there, and no grappling happened (GUN-02).
- A missing logo file showed an error on every start (CMP-05).
- Nobody knew whether they could modify and repack the mod (GEN-03).
- The hook did not work with a mod that animates the grenade throw (CMP-02).

## General

- **GEN-01** The mod works the same in singleplayer, on a player-hosted server and on a dedicated server.
- **GEN-02** The mod is milsim first. Defaults favour realistic, tactical use over speed and spectacle.
- **GEN-03** The mod is released under the Arma Public License Share Alike (APL-SA).

## Items

- **ITM-01** The mod has four ways to get a hook to an edge: a hook thrown by hand, a 40mm grapple round, a dedicated grapple gun, and a hook placed by hand at an edge the player stands on.
- **ITM-02** Each item that leaves a rope comes in a short and a long version. The long version reaches further and weighs more.
- **ITM-03** Every item is ordinary equipment. It shows in the Arsenal, can go in crates and loadouts, and has an inventory weight.
- **ITM-04** The grapple gun uses no ammunition. It holds one hook on its line, and cannot fire again until that hook is back in the gun.

## Thrown hook

- **THR-01** A player throws a hook the way they throw a grenade, and can aim the throw.
- **THR-02** A thrown hook that lands on an edge it can catch, within its rope's length, catches and leaves a rope.
- **THR-03** A thrown hook that does not catch falls to the ground with its rope. Any player can pick it up, and gets the hook back as the item it was thrown as.

## 40mm grapple round

- **GL-01** The 40mm grapple round fires from any 40mm grenade launcher that takes standard 40mm rounds, underbarrel or standalone.
- **GL-02** A round that catches leaves a rope as a thrown hook does. A round that does not catch drops its hook and rope on the ground. Any player can pick them up, and gets the 40mm grapple round back.

## Grapple gun

- **GUN-01** The grapple gun is a hand-held launcher that fires a hook on a line.
- **GUN-02** When the hook catches, the player who fired it is on the line. They move up and down it as on a rope (CLB-01), but a motor moves them, much faster than climbing. They can stop anywhere along it. At the top they hang at the anchor, as CLB-06 describes.
- **GUN-03** Getting off the line reels it into the gun: climbing over at the top, letting go, or stepping off at the bottom. The grapple gun leaves no rope behind.
- **GUN-04** When the hook does not catch, the line reels it back into the gun.
- **GUN-05** The grapple gun's line is attached to the player who fired it. No other player can use it.
- **GUN-06** There is one grapple gun. It has a maximum range that a server admin sets. A hook aimed at an edge beyond that range does not catch.
- **GUN-07** Moving on the grapple gun's line drains no stamina, and a heavier load does not slow it.

## Hook placed by hand

- **PLC-01** A player standing at an edge can place a hook on it.
- **PLC-02** The rope of a placed hook hangs down the face below the edge. Players use it to descend, to leave a way up for others, and to prepare an escape route.

## The rope

- **ROPE-01** A rope runs from its anchor towards the place it was thrown or fired from, and hangs as gravity pulls it. Length beyond what it needs to reach the ground lies at the bottom, near where it was thrown or fired from. A rope is never attached to the player who threw or fired it.
- **ROPE-02** Each item's rope has the fixed length of its version. A hook that reaches an edge further away than its rope's length does not catch.
- **ROPE-03** A hook catches on building edges such as roofs, balconies, window sills and wall tops, on terrain and rock edges such as cliffs, and on static objects with an edge such as walls, containers and towers.
- **ROPE-04** Any player, of any side, can use a rope. One player is on a rope at a time.
- **ROPE-05** Every player can see a rope, enemies included.
- **ROPE-06** A rope cannot be cut, and gunfire and explosions do not break it.

## Climbing

- **CLB-01** A player on a rope can climb up, stop, climb down, or slide down fast, at any point.
- **CLB-02** A player can let go at any height, and takes normal fall damage.
- **CLB-03** A player on a rope can use a sidearm with one hand.
- **CLB-04** Climbing drains stamina as sprinting does. Holding still on the rope recovers stamina as standing still does. A heavier load makes the climb slower. A player out of stamina cannot climb further, but can hold on, climb down or let go.
- **CLB-05** A player who is hit and stays conscious and able to move stays on the rope. A player who falls unconscious or dies falls off.
- **CLB-06** At the top, the player hangs at the anchor and chooses when to climb over. Until then they can wait there or go back down.
- **CLB-07** A player who reaches the bottom end of a rope that does not reach the ground stops there. They can climb back up or let go.
- **CLB-08** When there is no room above the edge to climb over, such as under a low overhang, climbing over is refused. The player stays hanging at the top, and a hint says there is no room.
- **CLB-09** While a player is on a rope, their primary weapon is put away as when they switch to their sidearm. It is back in hand when they leave the rope.

## Retrieving a rope

- **RET-01** A player can retrieve a rope from any point along it: at the anchor, at the bottom, or anywhere in between. The hook and its rope go into the player's inventory as the item they came from.
- **RET-02** Nobody can retrieve a rope while a player is on it.

## Signature

- **SIG-01** A hook landing, and the grapple gun firing, make a sound that players and AI nearby can hear. It is quieter than a suppressed weapon.

## Feedback

- **FB-01** A hook that catches leaves a taut rope the player can see. A hook that misses visibly falls.
- **FB-02** A catch and a miss each have their own sound.

## Controls

- **CTL-01** The frequent rope actions, climb up, climb down and let go, are on keys the player can rebind.
- **CTL-02** The other actions, such as climb over, retrieve, place and pick up a hook that missed, are in the interaction menu. When ACE is loaded, they are also in ACE interaction.
- **CTL-03** Every action is available to every player in multiplayer exactly when it is available in singleplayer.

## Multiplayer

- **MP-01** Every player sees the same ropes, and who is on each one. A player who joins a mission in progress sees them as they are.
- **MP-02** A rope frees up when the player on it disconnects.
- **MP-03** A rope stays when the player who placed it leaves the mission.
- **MP-04** The server decides who is on a rope and whether an action is allowed. A client cannot force an action these requirements refuse.

## Mission tools

- **MSN-01** A mission maker can place hooked ropes in the editor, on any edge a hook can catch.
- **MSN-02** Zeus can place and remove ropes while a mission runs. Only Zeus can do this. A player on a rope Zeus removes falls, as if they let go.

## Server settings

- **CFG-01** A server admin can tune ranges, rope lengths, the grapple gun's maximum range, and climbing and motor speeds. The research proposes the defaults.
- **CFG-02** A server admin can switch each item on or off. A switched-off item does nothing, however a player got it.
- **CFG-03** A server admin can limit how many ropes are up on the server at once, to keep the server performing. The limit has a default. When it is reached, a new rope does not go up and the player is told why.

## Compatibility

- **CMP-01** The mod works with and without ACE3. With ACE it uses ACE's unconscious state, ACE interaction and ACE's aimed throwing. It never stops a server without ACE from starting.
- **CMP-02** A hook can be thrown with mods that change the grenade throw animation loaded.
- **CMP-03** The 40mm grapple round fires from the 40mm launchers of RHS, CUP and 3CB, and hooks catch on the buildings of those mods.
- **CMP-04** The mod works alongside CBA.
- **CMP-05** The mod loads without errors or missing files, with or without any of the mods this section names.

## Later versions

These are wanted, but not required for the first version.

- A rope falls when its anchor is destroyed, such as a building that collapses, and a player on it falls with it.
- AI that notices hooks and ropes and reacts to them.

## Out of scope

- Hooks on vehicles and ships.
- AI using hooks or ropes, and AI climbing a rope on a player's order.
- Cutting a rope or breaking it with damage (ROPE-06).

