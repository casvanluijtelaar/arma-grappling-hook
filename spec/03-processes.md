---
type: Specification
title: Processes
description: "Every process of arma-grappling-hook end to end, throw, fire, where a hook holds and how its rope is laid, place, get on, climb, climb over, let go, retrieve, pick up, join in progress, disconnect, respawn, editor and Zeus, naming the machine for each step, what the server checks and what each player sees."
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
5. [all] Every machine draws the bare hook in flight with its loose rope, from the moment the hook leaves the hand (ROPE-11). Only the thrower's report counts. The rope's length does not stop the hook (ROPE-11).

## PR-02 Fire a 40mm grapple round

1. [player] Loads the round into a launcher that takes it (GL-01) and fires at an edge.
2. [client] The engine fires the round as any 40mm round, with the launcher's sound and no throw. The round leaves every launcher where the player aims, at the 40mm round's launch speed setting (GL-01), which every machine sets on the round it has as it leaves.
3. [client] As PR-01 steps 3 to 5, with the muzzle as the origin. Continue at PR-04, with the round's rope length (GL-02).

## PR-03 Fire the grapple gun

1. [player] Loads the gun's round into the grapple gun with the game's reload, aims at an edge and pulls the trigger. With no round in the gun nothing launches and it gives the dry click (ITM-04).
2. [client] The engine fires the hook with the gun's shot sound (SIG-01). The gun is empty.
3. [client] As PR-01 steps 3 to 5, by the same path as a thrown hook, with the hook leaving at the gun's speed where the shooter aims (C9). Continue at PR-04, with the round's rope length (GUN-06).
4. [server] The rope goes up free, as a thrown hook's does, from the edge it catches on or from where it lies still (GUN-04): the shooter is tied to nothing (GUN-02). [player] Walks to it and gets on as on any rope (PR-02, PR-06). With the gun in hand they climb by its motor (GUN-07).
5. [player] Retrieves the rope (PR-10), or picks the hook up if it was a miss (PR-11), and loads the gun with it.

## PR-04 Decide where a hook holds, and lay its rope

Runs on the server for every reported landing of a thrown hook, a 40mm round or a hook the grapple gun fired that belongs to a throw or shot the server saw and no report has answered yet (AUTH-03; `04-functional-requirements.md`, section 1). A report that belongs to none is dropped: it makes no rope and no missed hook.

1. [server] Plays the hook's cling at the touched point for players within the sound distance (FB-02, SIG-01), and checks, in this order, whether the hook may leave a rope; the first that fails makes it a miss with that reason (step 6):
   1. The item is switched on (CFG-02). Reason: switched off.
   2. The reported origin is within the report tolerance of where the server has the player, and the hook could have flown from it to the touched point (`04-functional-requirements.md`, section 1, "Flight a landing report may claim"). Reason: out of reach; no hint.
   3. The rope count is below the limit (CFG-03). Reason: rope limit. A hook that passes is counted from here on.
2. [server] **An edge.** Looks for an edge near the touched point (ROPE-03). With one, the hook holds on its lip: a catch. Go on at step 4.
3. [server] **No edge.** The hook falls and slides from the touched point, its loose rope with it (FB-01, ROPE-11), until it lies still, and past any vehicle, person, animal, tree, bush or fence. The server looks for an edge once more there. With one, it is a catch; with none, the hook lies where it is, flat on the surface (THR-03).
4. [server] **The rope.** Works out the rope's corners and parts from the hook back along the arc (ROPE-10), in its turn after the hooks that were ready before it and a small share of each frame at a time (PERF-06). Then it creates the anchor at the hook with the rope's state.
5. [all] Every machine with a player draws the rope from the server's state, its spare length coiled at its end, with the bare hook at the anchor, so every player sees it lie in the same place (ROPE-01, ROPE-05, MP-01). Each machine shows the laid rope once it has come and the hook that machine draws in flight has come in to where it touched, and takes its loose rope away in that frame, so a player sees one hook fly in and stay and never sees both ropes or neither (ROPE-11).
6. [server] **Miss.** Creates a ground holder with the item at the touched point; it falls under gravity and comes to rest (FB-01, THR-03). [all] The loose rope goes on from the hook in flight to the missed hook, lies with it on what it fell on, and is still once the hook is (ROPE-11). The server lays the hook flat on the surface it came to rest on.
7. [client] For the reasons switched off and rope limit, the shooter sees the hint.

## PR-05 Place a hook

1. [client] While the player carries a grappling hook on foot, looks for an edge as they move and offers "Place hook" where it finds one (PLC-01, PERF-08). [player] Stands at an edge with the hook, chosen for a throw or not, and chooses "Place hook" with the length they want: each length they carry is a choice of its own (PLC-01, CTL-02).
2. [client] Sends the server the request with the item class.
3. [server] Checks the item is in the player's inventory and switched on, runs the top-side edge check within reach of the player's feet (PLC-01), and checks the rope count. Refusals: no edge here; switched off; rope limit.
4. [server] Removes the item from the player, plays the hook's cling at the lip (FB-02), works out the rope's corners and parts from the lip down the drop to the first thing a player can stand on (ROPE-10), and creates the anchor on the lip with the rope's state. [all] Every machine with a player draws the rope hanging down the face below (PLC-02, ROPE-01).
5. [player] Can get on from the top (PR-06) and climb or slide down.

## PR-06 Get on a rope

1. [player] Near a part of a rope that can be climbed, chooses "Get on rope" in the interaction menu or ACE interaction (CTL-02). On the top near the anchor, or near another edge the rope hangs over (CLB-13), the same action gets them on from the top. With more than one part in reach they get on the one they face, and facing none of them the nearest (CLB-13).
2. [client] Sends the server the request with the rope.
3. [server] In one step that nothing else can interrupt (US-036): checks the player is alive and awake; frees a rope it still has them on, since a player who asks is on none (MP-02); and checks they are within reach of such a part, and the rope is free (a null or dead holder counts as free). Refusals: rope taken; out of reach. On success, picks the part of those in reach by where it has the player and the way they face (CLB-13), and sets the player as the holder, hanging from that part.
4. [server] Answers the client. [client] Only then moves the player onto the rope (AUTH-06): HOLDING at the nearest point of the part, or AT_TOP from the top. The weapon in hand stays in hand (CLB-09). The key hint shows (FB-04).
5. [all] Every player sees who is on the rope (MP-01).

## PR-07 Climb

1. [player] Holds climb up, climb down or slide (CTL-01), and move left or move right (CLB-11), or presses push off (CLB-12); or chooses one in the scroll menu. Releasing the key holds on.
2. [client] Each frame, runs its own player's swing (CLB-14): climb up, climb down and slide shorten or lengthen the rope above the hip at the speed of that movement (CLB-01, CLB-04), climbing up and down at the motor speed with the grapple gun in hand (GUN-07); gravity, the damping, the wall-walk push while move left or move right is held with a face within the wall reach (CLB-11) and a push off's push (CLB-12) change the velocity of the hip; the rope holds them no further from its top than the length above them; the keep-out stops the body at any surface it moves toward. It moves the player's unit itself there with `setVelocityTransformation`, with half the swing's velocity, attached to nothing, so the player turns, aims and uses the scroll menu by their own input (CLB-03, CTL-02), within the range the server granted: from the bottom of the part they are on to its top, and no further from that top than the length of rope above the hip that the server has, plus the range tolerance (AUTH-06). Other players see the swing smoothly (MP-06).
3. [client] Stamina, the game's own through the stamina value of the animation state played (CLB-04): climbing up, climbing down and walking the wall drain at half the sprint rate, a push off drains at that rate while it lasts (CLB-12), holding on recovers as standing, and sliding and climbing by motor neither drain nor recover. At zero stamina, climbing up and walking the wall stop and a push off is refused, with the "out of stamina" hint, until any stamina has come back; climbing up by motor, holding on, swinging, climbing down, sliding and letting go still work.
4. [client] Reaching the anchor stops at AT_TOP, straight below it, and so does reaching any other edge the rope hangs over (CLB-13). A slight bend within a part is climbed past without stopping. Reaching the bottom end above the ground stops at AT_END (CLB-07). Reaching the ground ends the climb: the player stands, and the client tells the server, which frees the rope. Where a swing or a climb puts solid ground under the feet anywhere else, such as a balcony, with room above it, the player goes onto their feet there and off the rope, as at the ground, and the client tells the server, which frees the rope where it is (CLB-16). A climb up or down stops at a surface over the head or under the feet (CLB-14).
5. [client] Keeps the server informed of the player's height on the rope, which gives the length of rope above their hip. [all] Every machine with a player draws the rope running through the player's hip, as that machine sees the player, swinging or not (ROPE-01, MP-01), and the parts above and below as they were laid.
6. [client] While a face is within the wall reach, looks at most twice a second for a top within the reach to step off of the player's feet, and offers climb over while it finds one (CLB-15, PR-08).
7. Nothing but the player's own let go or climb over, unconsciousness or death, Zeus removing the rope, the engine breaking it, or the mission, an admin or another mod putting them elsewhere takes the player off (CLB-10).

## PR-08 Climb over

1. [player] At AT_TOP, or with a top within the reach to step off of their feet (CLB-15), presses climb over (CTL-01), or chooses it in the interaction menu where the menu is shown.
2. [client] Sends the server the request.
3. [server] Checks the player is the holder. At the top, runs the room check above the lip (CLB-08). Elsewhere on the rope, finds the top the way a placement does, looking the way the player faces from their feet as the server has them, within the reach to step off, and runs the room check above its lip (CLB-15). Refusal: no room; the player stays where they are and can wait, climb, swing or let go. With no top in reach, the request does nothing.
4. [server] Grants and frees the rope. [client] Plays the climb-over movement over that lip and leaves the player crouched on the top, holding the weapon they held on the rope (CLB-09). The rope stays up for others (MP-03).

## PR-09 Let go, and falling off

1. [player] Presses let go (CTL-01), or chooses it in the scroll menu (CTL-02), at any height (CLB-02).
2. [client] Releases the player at once, with the velocity they had, mid-swing included (CLB-14), and tells the server. The engine's fall and fall damage act; the mod deals no damage of its own.
3. [server] Frees the rope.
4. **Unconscious or dead (CLB-05).** [client] The holder's machine checks every frame whether its player is still alive and awake; ACE's unconscious state counts. The moment they are not, it releases them so the body falls whole, and tells the server. [server] Also frees the rope when it sees the holder dead or unconscious first. A player who wakes lies where they fell and is free to move.
5. **Moved off the rope (CLB-10).** [client] The holder's machine checks every frame whether its player is in a vehicle or more than 5 m from where it put them the frame before. Then it ends the hold, leaves them where they are and tells the server. [server] Also frees the rope when it sees the holder in a vehicle first.
6. A let go, or any other end of the hold, that never reaches the server is made good when that player next asks to get on a rope (PR-06 step 3, MP-02).

## PR-10 Retrieve a rope

1. [player] Standing within reach of any point of a rope, at its hook, at its end or along it, hanging or lying flat, chooses "Retrieve rope" (CTL-02).
2. [client] Sends the server the request.
3. [server] Checks the rope is free (RET-02) and the player is within reach. Refusals: someone is on the rope; out of reach.
4. [server] Deletes the anchor and rope, lowers the rope count, and puts the item the rope came from into the player's inventory (RET-01): the 30 m hook for an editor or Zeus rope, the hook for a rope it was thrown or placed for, the round for one a round put up, nothing for a rope whose item is switched off. If it does not fit, the item goes on the ground at the player's feet as a missed hook does.

## PR-11 Pick up a missed hook

1. [player] Takes the hook from the ground with the game's "Take", in the scroll menu or the inventory, or with the mod's "Pick up hook" in ACE interaction (CTL-02).
2. [client, server] The engine moves the item into the player's inventory; the empty ground holder disappears. Every machine takes its loose rope away. The player has the item it was thrown or fired as (THR-03, GL-02, GUN-04).

## PR-12 Join in progress

1. [client] A player joins a running mission.
2. [server] Before the player's own scripts run, the joining machine receives every rope that is up, with its current state (anchor, corners, parts, length, item, source, holder), one entry per rope; a removed rope sends nothing.
3. [client] For each rope it receives, the joining machine lists the rope, so the player's get on and retrieve actions, menu and ACE, offer it in reach (`07-tech-stack.md`, C6), and draws the rope from its state, as the others did (PR-04 step 5), through the holder's hip where it has one.
4. [client] Every missed hook on the ground is there with its item, as for any ground item, and the engine gives the joining machine its loose rope, tied to the hook (ROPE-11). A hook still falling, or whose rope is still being laid, is there with its loose rope too, and its rope comes as for everyone.
5. [player] Sees every rope where it is and who is on each, and can use every action as a player who was there from the start (MP-01, CTL-03, US-030).

## PR-13 Disconnect

1. A player's game leaves the mission, or crashes.
2. [server] When the server learns the player is gone, it frees any rope they held (MP-02). The ropes they put up stay (MP-03).
3. [server] A rope whose holder turns out to be gone or dead when another player asks for it counts as free, so a missed disconnect event never blocks it.
4. A hook in flight from the player who left is lost (`02-domain-model.md`, section 3). One that has touched and been reported leaves its rope as if they were there (MP-03).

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
