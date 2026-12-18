---
type: Specification
title: Processes
description: "Every process of arma-grappling-hook end to end, throw, fire, catch and miss, place, get on, climb, climb over, let go, retrieve, pick up, join in progress, disconnect, respawn, editor and Zeus, naming the machine for each step, what the server checks and what each player sees."
status: stable
generated: { by: "claude-code/writer", at: 2026-11-01T21:00:00+01:00 }
verified: [{ by: "human:casvanluijtelaar", at: 2026-11-01T21:52:53+01:00 }]
---

# Processes

Each step names where it runs: **[player]** is what the person does, **[client]** the machine of the player acting, **[server]** the server, **[all]** every machine with a player on it. In singleplayer one machine is client and server; on a player-hosted server the host is both. The steps are the same in every setup (GEN-01).

Every request from a client to the server carries the acting player's unit. The server first runs the request checks of AUTH-02 and AUTH-03 (`06-non-functional-requirements.md`) and drops a request that fails them without an answer. The checks listed in a step below come after those. A refusal answers the client with a reason, and the client shows that reason's hint (FB-03, `04-functional-requirements.md`).

## PR-01 Throw a hook

1. [player] Selects the hook with the game's throwable selection, or ACE's, and throws it, aiming as for a grenade (THR-01). With Animated Grenade Throwing, throws with its keys (CMP-02).
2. [client] The engine, ACE or Animated Grenade Throwing launches the hook. The hook leaves the inventory.
3. [client] The thrower's machine finds its own hook in flight by whichever path the throw raised (`05-integrations.md`, section 4) and records where it left the hand. [server] The server notes the throw it sees: when, where the thrower stood and which item (AUTH-03).
4. [client] When the hook first touches a surface, the thrower's machine sends the server: the item class, the point it left the hand, the point it touched, the surface normal, the object touched (none for terrain), and the hook's velocity as it touched. Continue at PR-04.
5. [all] Every machine draws the bare hook in flight with its loose rope, from the moment the hook leaves the hand (ROPE-11). Only the thrower's report counts. A hook that gets as far from where it left the hand as its rope is long loses its speed there and falls, and is reported when it touches.

## PR-02 Fire a 40mm grapple round

1. [player] Loads the round into a launcher that takes it (GL-01) and fires at an edge.
2. [client] The engine fires the round as any 40mm round, with the launcher's sound.
3. [client] As PR-01 steps 3 to 5, with the muzzle as the origin. Continue at PR-04.

## PR-03 Fire the grapple gun

1. [player] Loads a thrown hook, short or long, into the grapple gun with the game's reload, aims at an edge and pulls the trigger. With no hook in the gun nothing launches and it gives the dry click (ITM-04).
2. [client] The engine fires the hook with the gun's shot sound (SIG-01). The gun is empty.
3. [client] As PR-01 steps 3 to 5, with the muzzle as the origin. Continue at PR-04, with the rope length of the hook's version (GUN-06).
4. [server] On a catch, in the step that puts the rope up: when the shooter is alive, awake, on foot and on no rope, sets them as its holder, on foot, and answers the client (GUN-02). Otherwise the rope goes up free.
5. [client] The player is ON_FOOT: they stand where they stood and move by the game's own movement. The key hint shows (FB-04). [all] Every machine with a player draws the rope straight from the lip to the player's hip, the rest of it at their feet (ROPE-01).
6. [player] Walks to the wall and presses climb up, or climb down where they stand above the rope's foot, or chooses "Get on rope". Continue at PR-06 step 2.
7. [client] The player's own machine holds them back at the length on foot, the rope's full length for the shooter, and catches a fall once the rope is taut, hanging them at that length, HOLDING, or AT_END at the rope's end, and tells the server (GUN-02; `04-functional-requirements.md`, section 1). It watches whether they are in a vehicle and tells the server; the server looks too, twice a second, and frees the rope when it sees it first. Letting go (PR-09), unconsciousness, death and a disconnect free the rope as on any rope. The player goes on as they were, and the rope stays up.
8. On a miss the hook lies on the ground with its loose rope, as PR-04 step 4 says (GUN-04). [player] Picks it up (PR-11), or retrieves the rope that caught (PR-10), and loads the gun with it.

## PR-04 Decide catch or miss

Runs on the server for every reported landing of a thrown hook, a 40mm round or a hook the grapple gun fired that belongs to a throw or shot the server saw and no report has answered yet (AUTH-03; `04-functional-requirements.md`, section 1). A report that belongs to none is dropped: it makes no rope and no missed hook.

1. [server] Checks, in this order; the first that fails makes it a miss with that reason:
   1. The item is switched on (CFG-02). Reason: switched off.
   2. The reported origin is within the report tolerance of where the server has the player (`04-functional-requirements.md`, section 1), and the touched point is within the item's reach of the origin, its rope length (ROPE-02), fired from the gun as thrown (GUN-06). Reason: out of reach; no hint, the miss itself shows it.
   3. The server's own edge check at the touched point finds an edge (ROPE-03). Reason: no edge; no hint. An edge whose lip lies beyond the item's reach of the origin (ROPE-03, part 4) is the reason out of reach.
   4. The rope count is below the limit (CFG-03). Reason: rope limit.
2. [server] **Catch.** Creates the anchor on the lip found in step 1.3 and the rope, plays the catch sound at the anchor for players within the sound distance (FB-02, SIG-01), and counts the rope.
3. [all] Every machine with a player draws the rope from the server's state, taut from the lip down the face, its spare length coiled on the ground on the thrower's side, with the bare hook on the lip, so every player sees it hang from the lip in the same place (FB-01, ROPE-01, ROPE-05, MP-01). Each machine takes its loose rope away as it draws the rope, so a player never sees both or neither (ROPE-11).
4. [server] **Miss.** Plays the miss sound at the touched point. Creates a ground holder with the item at the touched point; it falls under gravity and comes to rest (FB-01, THR-03, GL-02, GUN-04). [all] The loose rope goes on from the hook in flight to the missed hook, lies with it on what it fell on, and is still once the hook is (ROPE-11). The server lays the hook flat on the surface it came to rest on (THR-03).
5. [client] For the reasons switched off and rope limit, the shooter sees the hint.

## PR-05 Place a hook

1. [player] Stands at an edge with a placed hook and chooses "Place hook" (CTL-02).
2. [client] Sends the server the request with the item class.
3. [server] Checks the item is in the player's inventory and switched on, runs the top-side edge check within reach of the player's feet (PLC-01), and checks the rope count. Refusals: no edge here; switched off; rope limit.
4. [server] Removes the item from the player, creates the anchor on the lip with the rope's state, plays the catch sound. [all] Every machine with a player draws the rope hanging down the face below (PLC-02, ROPE-01).
5. [player] Can get on from the top (PR-06) and climb or slide down.

## PR-06 Get on a rope

1. [player] Near a rope, chooses "Get on rope" in the interaction menu or ACE interaction (CTL-02). Near the anchor on the top, the same action gets them on from the top.
2. [client] Sends the server the request with the rope.
3. [server] In one step that nothing else can interrupt (US-036): checks the player is alive and awake, not on another rope, within reach of the rope, and the rope is free (a null or dead holder counts as free) or held by this player on foot. Refusals: rope taken; out of reach. On success, sets the player as the holder, hanging from the rope.
4. [server] Answers the client. [client] Only then moves the player onto the rope (AUTH-06): HOLDING at the nearest point, or AT_TOP from the top. The weapon in hand stays in hand (CLB-09). The key hint shows (FB-04).
5. [all] Every player sees who is on the rope (MP-01).

## PR-07 Climb

1. [player] Holds climb up, climb down or slide (CTL-01), and move left or move right (CLB-11), or presses push off (CLB-12); or chooses one in the scroll menu. Releasing the key holds on.
2. [client] Each frame, runs its own player's swing (CLB-14): climb up, climb down and slide shorten or lengthen the rope above the hip at the speed of that movement (CLB-01, CLB-04), climbing up and down at the motor speed with the grapple gun in hand (GUN-07); gravity, the damping, the wall-walk push while move left or move right is held with a face within the wall reach (CLB-11) and a push off's push (CLB-12) change the velocity of the hip; the rope holds them no further from its top than the length above them; the keep-out stops the body at any surface it moves toward. It moves the player's unit itself there with `setVelocityTransformation`, with half the swing's velocity, attached to nothing, so the player turns, aims and uses the scroll menu by their own input (CLB-03, CTL-02), within the range the server granted: from the rope's bottom to the anchor, and no further from the rope's top than the length of rope above the hip that the server has, plus the range tolerance (AUTH-06). Other players see the swing smoothly (MP-06).
3. [client] Stamina, the game's own through the stamina value of the animation state played (CLB-04): climbing up, climbing down and walking the wall drain at half the sprint rate, a push off drains at that rate while it lasts (CLB-12), holding on recovers as standing, and sliding and climbing by motor neither drain nor recover. At zero stamina, climbing up and walking the wall stop and a push off is refused, with the "out of stamina" hint, until any stamina has come back; climbing up by motor, holding on, swinging, climbing down, sliding and letting go still work.
4. [client] Reaching the anchor stops at AT_TOP, straight below it. Reaching the bottom end above the ground stops at AT_END (CLB-07). Reaching the ground ends the climb: the player stands, and the client tells the server, which frees the rope. Where a swing or a climb puts solid ground under the feet anywhere else, such as a balcony, with room above it, the player goes onto their feet there, still tied, at the length of rope above their hip, and the client tells the server (`agh_fnc_srvOnFoot`); from there it goes on as PR-03 steps 6 and 7 say for a holder on foot (CLB-16). From M14, a top the held rope lies across stops a climber at its lip or on it, and a shallower bend is passed, as CLB-13 says.
5. [client] Keeps the server informed of the player's height on the rope, which gives the length of rope above their hip. [all] Every machine with a player draws the rope running through the player's hip, as that machine sees the player, swinging or not (ROPE-01, MP-01). With the rope's physics after 0.1.0 it swings below the hip as ROPE-09 says (DEF-03).
6. [client] While a face is within the wall reach, looks at most twice a second for a top within the reach to step off of the player's feet, and offers climb over while it finds one (CLB-15, PR-08).
7. Nothing but the player's own let go or climb over, unconsciousness or death, Zeus removing the rope, or the engine breaking it takes the player off (CLB-10).

## PR-08 Climb over

1. [player] At AT_TOP, or with a top within the reach to step off of their feet (CLB-15), presses climb over (CTL-01), or chooses it in the interaction menu where the menu is shown.
2. [client] Sends the server the request.
3. [server] Checks the player is the holder. At the top, runs the room check above the lip (CLB-08). Elsewhere on the rope, finds the top the way a placement does, looking the way the player faces from their feet as the server has them, within the reach to step off, and runs the room check above its lip (CLB-15). Refusal: no room; the player stays where they are and can wait, climb, swing or let go. With no top in reach, the request does nothing.
4. [server] Grants and frees the rope. [client] Plays the climb-over movement over that lip and leaves the player crouched on the top, holding the weapon they held on the rope (CLB-09). The rope stays up for others (MP-03).

## PR-09 Let go, and falling off

1. [player] Presses let go (CTL-01), or chooses it in the scroll menu (CTL-02), at any height (CLB-02).
2. [client] Releases the player at once, with the velocity they had, mid-swing included (CLB-14), and tells the server. The engine's fall and fall damage act; the mod deals no damage of its own.
3. [server] Frees the rope. A player attached on foot stands where they stood.
4. **Unconscious or dead (CLB-05).** [client] The holder's machine checks every frame whether its player is still alive and awake; ACE's unconscious state counts. The moment they are not, it releases them so the body falls whole, and tells the server. [server] Also frees the rope when it sees the holder dead or unconscious first. A player who wakes lies where they fell and is free to move.

## PR-10 Retrieve a rope

1. [player] Standing within reach of any point of a rope, at the anchor, at the bottom or along it, chooses "Retrieve rope" (CTL-02).
2. [client] Sends the server the request.
3. [server] Checks the rope is free (RET-02) and the player is within reach. Refusals: someone is on the rope; out of reach.
4. [server] Deletes the anchor and rope, lowers the rope count, and puts the item the rope came from into the player's inventory (RET-01): the long placed hook for an editor or Zeus rope, the thrown hook of the version fired for a rope the grapple gun put up, nothing for a rope whose item is switched off. If it does not fit, the item goes on the ground at the player's feet as a missed hook does.

## PR-11 Pick up a missed hook

1. [player] Takes the hook from the ground with the game's "Take", in the scroll menu or the inventory, or with the mod's "Pick up hook" in ACE interaction (CTL-02).
2. [client, server] The engine moves the item into the player's inventory; the empty ground holder disappears. Every machine takes its loose rope away. The player has the item it was thrown or fired as (THR-03, GL-02, GUN-04).

## PR-12 Join in progress

1. [client] A player joins a running mission.
2. [server] Before the player's own scripts run, the joining machine receives every rope that is up, with its current state (anchor, length, bottom, item, source, holder), one entry per rope; a removed rope sends nothing.
3. [client] For each rope it receives, the joining machine lists the rope, so the player's get on and retrieve actions, menu and ACE, offer it in reach (`07-tech-stack.md`, C6), and draws the rope from its state, as a catch does (PR-04 step 3), through the holder's hip where it has one.
4. [client] Every missed hook on the ground is there with its item, as for any ground item, and the joining machine lays its loose rope from the hook toward where it was thrown from, on what is below it (ROPE-11).
5. [player] Sees every rope where it is and who is on each, and can use every action as a player who was there from the start (MP-01, CTL-03, US-030).

## PR-13 Disconnect

1. A player's game leaves the mission, or crashes.
2. [server] When the server learns the player is gone, it frees any rope they held, hanging or on foot (MP-02). The ropes they put up stay (MP-03).
3. [server] A rope whose holder turns out to be gone or dead when another player asks for it counts as free, so a missed disconnect event never blocks it.
4. A hook in flight from the player who left is lost (`02-domain-model.md`, section 3).

## PR-14 Respawn

1. [client] A player respawns.
2. [client] The player's actions (place hook, get on, retrieve) and keys are there for the new unit at once, and the ropes the machine lists are offered as before (CTL-03).
3. [server] If the player died on a rope, the rope was freed at the death (PR-09 step 4).

## PR-15 Place a rope in the editor

1. [player] The mission maker places the mod's "Hooked rope" in the editor near an edge.
2. [editor] The rope snaps to the nearest edge within reach of where it was placed and faces out over the drop. If there is no edge, the editor shows a warning once, when the placement settles, not while dragging (MSN-03).
3. [editor] Saving the mission checks every placed rope again and warns for each one without an edge.
4. [server] At mission start, the server alone checks each placed rope's edge again. With an edge it creates the rope, once, whatever runs on the other machines (MSN-01). Without an edge the placed rope is removed and no rope appears (US-039).
5. Editor ropes count toward the rope limit. Every editor rope goes up at mission start, even beyond the limit, and no new rope goes up until the count is below it. On save, the editor warns when the mission places more ropes than its rope limit setting.

## PR-16 Zeus places a rope

1. [player] Zeus aims at an edge and places the mod's "Hooked rope" from the Zeus interface.
2. [client] The Zeus machine finds where the line from Zeus's camera through the cursor first touches a surface, and the lip within 1 m of it; the rope faces out over the drop at that lip.
3. [client] The Zeus machine sends the server the place request with the point and the direction.
4. [server] Checks the sender is a Zeus at the moment of the request (MSN-02, AUTH-05), runs the edge check and the rope limit. Refusals: no edge; rope limit; each shown to Zeus as a Zeus feedback message. A non-Zeus sender gets no answer.
5. [server] Creates the rope. [all] Every player sees it at once and can use it.

## PR-17 Zeus removes a rope

1. [player] Zeus deletes a rope in the Zeus interface. Every rope, whatever made it, is editable for Zeus.
2. [server] Checks the sender is a Zeus, deletes the anchor and rope, and lowers the count.
3. [client] A player on it falls as if they let go (MSN-02).
