---
type: Specification
title: Client requirements
description: "The product requirements for arma-grappling-hook: what the mod does, for whom, and the behaviour it must show, with an ID per requirement."
status: stable
generated: { by: "claude-code/writer", at: 2026-10-30T22:30:00+01:00 }
verified: [{ by: "human:casvanluijtelaar", at: 2026-10-30T23:30:00+01:00 }, { by: "human:casvanluijtelaar", at: 2026-11-01T21:52:53+01:00 }]
---

# Client requirements

arma-grappling-hook is an Arma 3 multiplayer mod that lets players get onto and off rooftops, walls and cliffs with a grappling hook and a rope. It is a new build of Advanced Grappling (Steam Workshop item 3123207499), and keeps what that mod did well: a hook you throw, a hook you fire from a 40mm grenade launcher, and a rope you climb.

This file holds the ID of every functional requirement and the client's statement of it. `04-functional-requirements.md` states each one precisely, with its values. The non-functional requirements are in `06-non-functional-requirements.md`, and any decision still open is in `08-open-questions.md`.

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
- Players did not know how to select the hook for a throw (THR-01) and could not find it in the Arsenal (ITM-03).

## General

- **GEN-01** The mod works the same in singleplayer, on a player-hosted server and on a dedicated server, Windows or Linux.
- **GEN-02** The mod is milsim first. Defaults favour realistic, tactical use over speed and spectacle.
- **GEN-03** The mod is released under the GNU General Public License version 2. Its own files are licensed GPL-2.0-or-later. Each release says what the license lets players and units do, repacking included.
- **GEN-04** Nothing in the mod depends on its working name. The release name, logo and pictures do not read as an official product of Bohemia Interactive, CBA or ACE3.

## Items

- **ITM-01** The mod has four ways to get a hook to an edge: a hook thrown by hand, a 40mm grapple round, a dedicated grapple gun, and a hook placed by hand at an edge the player stands on. The hook thrown and the hook placed are one item, so a player has four kinds of hook to carry and no more: a hook of 15 m, a hook of 30 m, the grapple gun's round and the 40mm grapple round. This is the user's decision of 2026-12-29 (human:casvanluijtelaar): "there are too many ammo types right now. - hook to place, and grappling hook should be the same thing. with 15 and 30 meter lengths. - grappling hook gun ammo, there should be one a "100 meter" one. gives us a total of 3 different ammos in your inventory", and with the 40mm round "we total at 4".
- **ITM-02** The hook a player throws or places comes with a rope of 15 m or of 30 m, and the longer one weighs more. The grapple gun's round and the 40mm grapple round each come in one length, 100 m: "100m just like the gun" (human:casvanluijtelaar, 2026-12-29). The 100 m is the length of the rope and no cap on the shot.
- **ITM-03** Every item is ordinary equipment. It shows in the Arsenal, can go in crates and loadouts, and has an inventory weight. Each has a name and a picture a player recognises as a grappling hook, a grapple round or a grapple gun. A hook is what one throws or places, a round what one fires: Grappling Hook (15 m), Grappling Hook (30 m), Grapple Gun Round (100 m) and 40 mm Grapple Round (100 m), the names the user agreed to on 2026-12-29 (human:casvanluijtelaar). They are light and do not weigh what real rope does: "Dont want too realistic weight, i want everyone to be able to carry a couple, without too much impact on the loadout", then "Make it 1, 2 and 3 kilos" (human:casvanluijtelaar, 2026-12-29): 1 kg for 15 m, 2 kg for 30 m and 3 kg for each round of 100 m.
- **ITM-04** The grapple gun takes ammunition of its own, one round: a hook with its rope of 100 m and with its own name and picture, one at a time, loaded as any weapon is loaded. A player can carry spare rounds for it. The hooks thrown or placed by hand do not load into the gun, and its round is not thrown and not placed. Pulling the trigger with no hook in the gun launches nothing and gives the dry click of an empty weapon. The gun's own ammunition is the user's decision of 2026-12-20 (human:casvanluijtelaar), after firing the gun with the thrown hooks played a throw and listed the hook in the gun among the throwables in their look at US-076: "we could just make the gun have its own ammo". The round looks like the thrown hook in the world; a look of its own may come with the gun's reload (GUN-08).

## Thrown hook

- **THR-01** A player throws a hook the way they throw a grenade, and can aim the throw. The hook is selected the way any throwable is, with the game's own throwable selection and, with ACE loaded, with ACE's. By default it reaches 20 m out and 10 m up: "straight up is definitely not enough, those suggestions look good" (human:casvanluijtelaar, 2026-12-21). Its one setting is its launch speed: "yeah exactly, simplify this way down, just put the m/s in settings and set a default. 14ms sounds good" (human:casvanluijtelaar, 2026-12-21).
- **THR-02** A thrown hook that lands on or near an edge it can catch, also just below it on the wall, catches and leaves a rope from that edge.
- **THR-03** A thrown hook never misses for want of an edge: with none near, it falls or slides until it stops, and its rope lies from there back toward the thrower, a rope like any other, the user's decision of 2026-12-22 (human:casvanluijtelaar). It flies its whole throw: its rope running out does not stop it, and it comes down where its flight takes it. The user's words: "the hook should not stop flying when the rope runs out. it should just keep following the thrown/shot trajectory. so that bit of code we can get rid of." (human:casvanluijtelaar, 2026-12-20). What becomes of a hook thrown into the sea is left to the game: "hook thrown into the sea, lets not write special code for this, let the game engine handle it. if it just follows the sea floor so be it" (human:casvanluijtelaar, 2026-12-28). Else only a hook the server's settings allow no rope, switched off or over the rope limit, falls as a miss and lies with its loose rope tied to it (ROPE-11). Any player can take a hook back, its rope with it, as the item it was thrown as (RET-01), and a missed one by picking it up, as long as it fits in their inventory, as with anything on the ground. On the ground it is a hook item, never a grenade, so no grenade pick-up of another mod takes it.

## 40mm grapple round

- **GL-01** The 40mm grapple round is a single round that fits the single-shot 40x46mm grenade launchers that take the `CBA_40mm_M203` or the `UGL_40x36` magazine well, underbarrel or standalone. Multi-shot launchers, such as the M32, and the GP-25 family, which fire a different round, are out.
- **GL-02** A round leaves a rope as a thrown hook does, from the edge it catches on or from where it stops. Any player can take it back, and gets the 40mm grapple round back. Its rope is as long as the gun's, and it flies less far: "the 40mm grenade should shoot less far as the gun, maybe 50 meters by default, with settings of course? In the same m/s as the default" (human:casvanluijtelaar, 2026-12-29). So its launch speed is a setting, as the gun's is, the same from every launcher.

## Grapple gun

- **GUN-01** The grapple gun is a hand-held launcher that fires a hook with its rope.
- **GUN-02** A shot from the gun is a throw from the gun. The hook flies with its rope behind it as a thrown hook does (ROPE-11), and the rope is tied to nobody. Where it lands is decided as a thrown hook's landing is: its rope hangs from the edge it catches on, or lies from where it stops (GUN-04), as any rope does, and the player who fired it walks to it and gets on as on any rope.
- **GUN-03** The gun's rope is a rope like any other: any player can climb it, one at a time, and it stays up when the player who fired it gets off it, until someone retrieves it. Retrieving it gives back the gun's round, which loads the gun again.
- **GUN-04** A hook the gun fired that finds no edge falls and lies where it stops, its rope laid from there, as a thrown hook's is (THR-03). Taken back, it is the gun's round again, which loads the gun again.
- **GUN-06** There is one grapple gun. It is not too powerful: "the gun is waaay to powerful. I'm think maybe it should have a max range of a 100meters or so? but if I should it at 45 degrees up, it just dissapears across the horizon", "maybe it should also be configurable", and "we dont need complex logic for launch speed calculation, just make the launch speed the configurable option if that is the metric" (human:casvanluijtelaar, 2026-12-21). A hook fired from it catches wherever its shot takes it, and its rope of 100 m (ITM-02) reaches back only as far as it is long, so the rope of a hook fired further than that ends short of the player who fired it (ROPE-02).
- **GUN-07** A player with the grapple gun in hand, loaded or empty, climbs up and down by its motor: faster than by hand, at no cost in stamina, and no slower under a heavier load, in a pose of its own, hauled along the rope, not a faster climb hand over hand, with the legs at the rope: "the animation for sliding down, or going up with the gun, should probably be something with you legs around or near the rope (whatever looks natural do some research) instead of having your legs just fixed against the wall but not moving" (human:casvanluijtelaar, 2026-12-21). It works on every rope, whoever put it up. With another weapon in hand, drawn on the rope as well, they climb by hand as anyone does.
- **GUN-08** Reloading the grapple gun looks like sticking the grappling hook into its barrel, not like a pistol's magazine change. This is the user's wish of 2026-12-19 (human:casvanluijtelaar), from their look at the gun in US-076, where the reload played a pistol's magazine change.

These are the user's decisions of 2026-12-17 (human:casvanluijtelaar): the gun's rope has "more or less the same functionality as a normal rope", the gun "should take ammo, meaning the rope would stay until you pick it up, after which you can reload", and the "speedup should work on any rope, keep it simple". On 2026-12-20 the user decided that the gun has ammunition of its own (ITM-04), and that a retrieved rope or a picked-up hook gives back the item that put it up. From their look at US-076 on 2026-12-20 the user decided that a shot is a throw from the gun (GUN-02, GUN-07): "shooting the gun is exactly the same as throwing, it shoots a rope that is not stuck to you, and when it hits, it places the rope the exact same way as when thrown (same code). the only difference is when you climb the rope, if you are holding the gun, you move faster (also with a special just motor up animation, not just a faster climb) (and if you switch to your main gun whilst climbing you also switch to normal climbing)."

## Hook placed by hand

- **PLC-01** A player standing at an edge can place a hook on it, with the same item they throw (ITM-01), and is offered to only where it can be placed, the user's wish of 2026-12-30 (human:casvanluijtelaar).
- **PLC-02** The rope of a placed hook hangs straight down the face below the edge and ends at the first thing under it that a player can stand on: "rope placed on an edge just goes straight down until it hits something. if we have already 'player can stand here' logic, we can use that to decide if the rope should stop. if not the rope should just stay there. so yeah some grace for like angled rocks etc that you cant stand on, ut nothing too complext" (human:casvanluijtelaar, 2026-12-28). Players use it to descend, to leave a way up for others, and to prepare an escape route.

## The rope

- **ROPE-01** A rope runs from its hook back towards the place it was thrown or fired from, hanging down what is steep and lying on what is flat. Length beyond what it needs to reach the ground lies at the bottom, near where it was thrown or fired from. A hook thrown, fired from a grenade launcher or fired from the grapple gun attaches nobody to its rope (GUN-02).
- **ROPE-02** Each item's rope has the fixed length of that item (ITM-02), and runs from the hook back. One too short to reach the thrower ends where it ends: they walk to it, or cannot reach it. This is the user's decision of 2026-12-22 (human:casvanluijtelaar).
- **ROPE-03** A hook catches on building edges such as roofs, balconies, window sills and wall tops, on terrain and rock edges such as cliffs, and on static objects with an edge such as walls, containers and towers. It does not catch on a flat face, open ground or a slope, where it leaves its rope from where it stops (THR-03), and a vehicle, a person, a tree, a bush or a fence holds neither a hook nor a rope: a hook that hits one falls on to the ground.
- **ROPE-04** Any player, of any side, can use a rope. One player is on a rope at a time.
- **ROPE-05** Every player near a rope can see it, enemies included. It looks as the game's own rope does and is as thick at every distance (the user's decision of 2026-12-17), so from far away it is a line one pixel wide.
- **ROPE-06** A rope cannot be cut, and gunfire and explosions do not break it.
- **ROPE-07** If the game breaks or deletes a rope anyway, a player on it falls as if they let go, and nothing about that rope stays blocked.
- **ROPE-08** No object the mod creates shows up as anything but a rope or a hook. None carries inventory, and none is of a kind other mods act on, such as a static weapon or a vehicle.
- **ROPE-09** A rope swings as the player on it moves and settles when they stop, the same for every player. It is a rope with physics, as the rope prototype showed it, which the user found "really good, both throwing and climbing" and asked to bring into the game now (human:casvanluijtelaar, 2026-12-18). Release 0.1.0 ships without it: in the game the physics cost several times what a frame allows (SPK-10), and the user decided on 2026-12-18 to ship 0.1.0 on the rope as it is and to take the physics up after it, as work of its own that they discuss before it is planned.
- **ROPE-10** A rope lies over the solid things under its hook's flight, as a player expects of a rope: down from a roof, across the balcony under it and down again, or over a wall and down both sides, the same for every player. It passes through no roof, wall, building, rock or ground. It may pass through a thin railing or a fence (human:casvanluijtelaar, 2026-12-18 and 2026-12-24). It is laid once and does not move for it, the user's decision of 2026-12-22 (human:casvanluijtelaar). A placed hook, and one put up in the editor or by Zeus, has no flight: its rope hangs as PLC-02 says.
- **ROPE-11** A hook in flight, thrown or fired, is the empty hook, without the bundle of rope it is carried with, and trails its rope: one end tied to the hook, the other loose where it was thrown or fired from, so it looks as if the player throws a rope. Once the hook holds on an edge or lies still, the rope laid from it takes the loose rope's place. A hook that is a miss (THR-03) keeps its loose rope, and both lie where they fell until someone picks the hook up. The loose rope is the user's decision (human:casvanluijtelaar, 2026-12-17). The empty hook points the way it flies; on an edge it sits on the lip with its prongs over the edge and the rope going down the face; with no edge it lies flat on what it came to rest on (human:casvanluijtelaar, 2026-12-18). The loose rope, in flight, falling with its hook and lying after a miss, is the game's own rope with the game's own physics: "for the inflight rope, just use the pure build in arma physics. this making the rope follow the arc is just too glitchy to ever get right" (human:casvanluijtelaar, 2026-12-20). Each player's machine moves its own loose rope, so how it flies and lies may differ from player to player; the rope laid from the hook is the same for everyone: "for flying through the air, not everyone will see the same thing. but thats fine, as soon as it becomes an actual climbing rope. everyone sees the same" (human:casvanluijtelaar, 2026-12-20). The game's rope meets the ground and not buildings, so a loose rope that falls across a roof may hang through it.

## Climbing

- **CLB-01** A player on a rope can climb up, stop, climb down, or slide down fast, at any point. A slide has the legs around or near the rope, as GUN-07's motor does (human:casvanluijtelaar, 2026-12-21).
- **CLB-02** A player can let go at any height, and takes normal fall damage.
- **CLB-03** A player on a rope can use their primary weapon or their sidearm.
- **CLB-04** Climbing by hand drains stamina as sprinting does, at half its rate, through the game's own stamina (the user's decision of 2026-12-16). Holding still on the rope recovers stamina as standing still does. A heavier load makes the climb slower, by a server setting: "seems like it is a bit excessive. maybe we can define a configurable variable "weight climbing slowdown multiplier" or something like that, and default to maybe half of what it is now?" (human:casvanluijtelaar, 2026-12-21). A player out of stamina cannot climb further, but can hold on, climb down or let go. With ACE advanced fatigue on, climbing costs no ACE reserve (see Later versions).
- **CLB-05** A player who is hit and stays conscious and able to move stays on the rope. A player who falls unconscious or dies falls off at once, as a whole body, and wakes up free on the ground.
- **CLB-06** At the top, the player hangs at the anchor, or at any other edge the rope hangs over (CLB-13), and chooses when to climb over. Until then they can wait there or go back down.
- **CLB-07** A player who reaches the bottom end of a rope that does not reach the ground stops there. They can climb back up or let go.
- **CLB-08** A player climbs over into a crouch. When there is no room above the edge for a crouching player, such as under a low overhang, climbing over is refused. The player stays hanging at the top, and a hint says there is no room.
- **CLB-09** A player keeps the weapon they held when they got on the rope, and can switch between their primary weapon and their sidearm on the rope. They hold the same weapon when they leave the rope.
- **CLB-10** A conscious player who has not let go never leaves the rope: not when something touches their feet, not under server load, and not when another player gets on or off another rope.
- **CLB-11** A player on a rope with their feet against the wall can walk left and right along it, as players could in Advanced Grappling, which handed its climbing to Advanced Urban Rappelling. When they stop walking, gravity swings them back under the top of the rope, and the swing stops soon: "if I move all the way to the side, and then let go of my keyboard, I just end up in the side to side occilation that does not seem to end ... A little swingback might be realistic but it should stop relatively quick" (human:casvanluijtelaar, 2026-12-21). The walk is quick and loose, not stiff: "the left to right walking motion is way to stiff, we need to give us some speedier faster movement" (human:casvanluijtelaar, 2026-12-20).
- **CLB-12** A player on a rope with their feet against the wall can push off it, straight out or to one side, swing out and come back, bound down the wall that way, and jump off the wall by letting go mid-swing.
- **CLB-13** A rope that lies over things is climbed one hanging part at a time, on both sides of a wall too. Wherever it hangs over an edge, that counts as an edge like the one at the anchor: "if a cable hangs over an edge, that is counted as an edge, and you need to use the climb over", by its key or in the scroll menu, and "that will drop you ontop of the edge. just like how it works today" (human:casvanluijtelaar, 2026-12-28). A wall too thin to stand on is no exception. From the top they get on again where the rope goes on, and where more than one part is in reach they get on the one they face (human:casvanluijtelaar, 2026-12-28). A slight kink they climb straight past (human:casvanluijtelaar, 2026-12-18).
- **CLB-14** A player on a rope hangs from it as a weight hangs from a rope fixed at the top: the rope is taut from the top to the player and slack from the player down, the player can move around, and gravity keeps pulling them back to hang straight below the top. They swing, and the swing dies away. They never pass through a wall. This is the user's decision (human:casvanluijtelaar, 2026-11-04). Nor do they climb through a balcony, a floor or a roof: "if I then climb that rope, I can climb right through the balcony. of course I should not be able to climb through solid objects" (human:casvanluijtelaar, 2026-12-20).
- **CLB-15** A player on a rope who swings or climbs to a balcony, a ledge, a lower roof or a window sill beside or below them can step off the rope onto it, when there is room for them there, as the user asked for: "swinging through a window, reaching a balcony to the side mid climb" (human:casvanluijtelaar, 2026-11-04).
- **CLB-16** A player on a rope whose swing or climb puts solid ground under their feet, such as a balcony they swing onto, stands up on it and is off the rope, as at the rope's foot. The rope stays where it was, free for anyone to get on. Every rope does this. The user's words: "when solid ground, I should switch to normal standing" (human:casvanluijtelaar, 2026-12-18), and, after standing on a balcony still tied felt sketchy: "when landing on a flat surface, even when not at the bottom of the rope, I should get off the rope just like the normal bottom of the rope behavior. the rope should of course stay where it was. there should be no ore code for staying attached to a rkpe when not climbing." (human:casvanluijtelaar, 2026-12-20).

## Retrieving a rope

- **RET-01** A player can retrieve a rope from any point along it: at the hook, at its end, or anywhere in between, hanging or lying flat, whether the hook caught on an edge or not. The hook and its rope go into the player's inventory as the item they came from.
- **RET-02** Nobody can retrieve a rope while a player is on it.

## Signature

- **SIG-01** A hook landing, and the grapple gun firing, make a sound that players and AI nearby can hear. It is quieter than a suppressed weapon. Players hear it up to about 50 m away. AI hear the grapple gun's shot; a hook landing alerts no AI.

## Feedback

- **FB-01** A hook that catches leaves a taut rope the player can see. A hook that finds no edge visibly falls, its rope with it, and leaves its rope from where it stops.
- **FB-02** A hook makes one metal cling when it hits, wherever it lands, the user's decision of 2026-12-22 (human:casvanluijtelaar).
- **FB-03** Every refused action tells the player why with a short hint.
- **FB-04** When a player gets on a rope, a hint names the keys they have bound for it.

## Controls

- **CTL-01** The rope actions a player needs while on a rope, climb up, climb down, slide down, let go and climb over, are on keys the player can rebind.
- **CTL-02** Every action is in the interaction menu, the game's scroll menu: the other actions, such as get on, retrieve, place and pick up a hook that missed, and the rope actions of CTL-01 too, beside their keys. When ACE is loaded, they are also in ACE interaction.
- **CTL-03** Every action is available to every player in multiplayer exactly when it is available in singleplayer. That holds after a respawn, for a player who joins in progress, in a mission that removes all player actions, and in a mission that hides the commanding menu.

## Multiplayer

- **MP-01** Every player sees the same ropes, and who is on each one. A player who joins a mission in progress sees them as they are.
- **MP-02** A rope frees up when the player on it disconnects.
- **MP-03** A rope stays when the player who placed it leaves the mission.
- **MP-04** The server decides who is on a rope and whether an action is allowed. A client cannot force an action these requirements refuse.
- **MP-05** The mod runs on servers that whitelist remote execution or filter it with BattlEye, once the admin follows the mod's documentation. A blocked call never drops a player.
- **MP-06** Other players see a climber move smoothly along the rope, without jumps.

## Mission tools

- **MSN-01** A mission maker can place hooked ropes in the editor, on any edge a hook can catch. Each editor rope is created once, by the server, however many machines run the mission, and is unaffected by respawn modules.
- **MSN-02** Zeus can place and remove ropes while a mission runs. Only Zeus can do this. A player on a rope Zeus removes falls, as if they let go. A placement Zeus is refused is explained to Zeus.
- **MSN-03** The editor tells a mission maker when a placed rope has no edge a hook can catch, once when the rope is placed or moved and again when the mission is saved, without repeating the warning while the rope is dragged.

## Server settings

- **CFG-01** A server admin can tune ranges, rope lengths, launch speeds, climbing and motor speeds, and the numbers that define an edge and the room to climb over. The research proposes the defaults.
- **CFG-02** A server admin can switch each item on or off. The hook a player throws or places is one item, with one switch. A switched-off item does nothing, however a player got it.
- **CFG-03** A server admin can limit how many ropes are up on the server at once, to keep the server performing. The limit has a default. Every rope a hook leaves counts, one lying with no edge too (human:casvanluijtelaar, 2026-12-28). When it is reached, a new rope does not go up and the player is told why.

## Compatibility

- **CMP-01** The mod works with and without ACE3. With ACE it uses ACE's unconscious state, ACE interaction and ACE's aimed throwing. It never stops a server or a client without ACE from starting.
- **CMP-02** A hook can be thrown with ACE3 Advanced Throwing and with Animated Grenade Throwing loaded. For Animated Grenade Throwing the documented way is for the server admin to add the hook to its "External scripts for grenades" setting; without that entry the mod still finds the thrown hook.
- **CMP-04** The mod requires CBA.
- **CMP-05** The mod loads without errors or missing files, with or without any of the optional mods this section names.
- **CMP-06** The mod works alongside Enhanced Movement Rework where it can: a rope is never a surface that mod walks or climbs on, and the mod's default keys do not take that mod's keys.

## Documentation

- **DOC-01** The documentation tells a server admin how to set the mod up: its settings, the remote-execution whitelist entries and BattlEye exclusion it needs, and the Animated Grenade Throwing setting.
- **DOC-02** The documentation tells a player how to select and throw a hook, which keys the rope uses, and what the license lets them do.

## Later versions

These are wanted, but not required for the first version.

- **CMP-03** The 40mm grapple round fires from the 40mm launchers of RHS, CUP and 3CB, and hooks catch on the buildings of those mods. Deferred as DEF-01, `plan/deferred/01-rhs-cup-3cb-compatibility.md`.
- Climbing drains ACE's advanced fatigue reserves when ACE fatigue is on, as climbing drains vanilla stamina (CLB-04). Deferred as DEF-02, `plan/deferred/02-ace-fatigue-on-the-rope.md`.
- A rope falls when its anchor is destroyed, such as a building that collapses, and a player on it falls with it.
- AI that notices hooks and ropes and reacts to them.
- Climbing over into a standing, crouching or prone end pose, chosen by the room above the edge.

## Out of scope

- Hooks on vehicles and ships.
- AI using hooks or ropes, and AI climbing a rope on a player's order.
- Cutting a rope or breaking it with damage (ROPE-06).
- Compatibility with other rope, rappelling and zipline mods, and stretchers on ropes.
