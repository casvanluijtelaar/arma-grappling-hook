# The checks of M03

* [US-011-1-3 Any side sees, gets on and retrieves](US-011-1-3-any-side-sees-gets-on-and-retrieves.sqf) - A rope a west player puts up is drawn for, got on from the top and the foot, climbed over and retrieved by an east player, and got on by an independent soldier.
* [US-019 Someone is already on the rope](US-019-someone-is-already-on-the-rope.sqf) - Get on at a rope another holds is refused with taken and the player is never moved; once the other is off, they get on.
* [FB-03 Too far from the rope](FB-03-too-far-from-the-rope.sqf) - 4.9 m from the rope neither action is offered, and get on and retrieve asked for are refused with outOfReach.
* [PLAT-09 A holder who leaves frees the rope](PLAT-09-a-holder-who-leaves-frees-the-rope.sqf) - A player who leaves while on a rope frees it within 2 s, the rest of its state unchanged, and another gets on.
* [US-034-1-2 Forged retrieve and get on](US-034-1-2-forged-retrieve-and-get-on.sqf) - A modified client's retrieve of a held rope, get on to an occupied rope and requests naming another's unit are refused, and every player sees the rope as the server holds it.
* [US-034-3 Malformed requests are dropped](US-034-3-malformed-requests-are-dropped.sqf) - Requests with wrong or missing arguments or naming no rope are dropped with no script error, no change and no hint.
* [AUTH-02 A headless client's requests are dropped](AUTH-02-a-headless-client-s-requests-are-dropped.sqf) - Get on, retrieve, place and leave requests from a headless client are dropped, and it draws no rope and carries no action.
* [AUTH-03 A height outside the rope is dropped](AUTH-03-a-height-outside-the-rope-is-dropped.sqf) - A holder's report of a height outside the rope or not finite leaves the server's length above the hip where it was.
* [US-036-1 Two asks in one frame](US-036-1-two-asks-in-one-frame.sqf) - Two get-on requests sent in one frame give the rope to exactly one; the other is refused with taken and never moved.
* [US-036-2 Two players ask at once](US-036-2-two-players-ask-at-once.sqf) - Two players on two machines who ask at the same server time: exactly one gets on (DEF-07).
* [US-046-1-2 Actions and keys on a dedicated server](US-046-1-2-actions-and-keys-on-a-dedicated-server.sqf) - Every action and key at and on the rope works on a dedicated server as in singleplayer, and the server and the headless client draw nothing.
* [US-052-1 Actions after the mission removes them](US-052-1-actions-after-the-mission-removes-them.sqf) - After removeAllActions or removeAction, get on, retrieve, place hook and let go are offered again within 3 s, once each, and work.
* [US-053 Rope actions after I respawn](US-053-rope-actions-after-i-respawn.sqf) - A player who dies on a rope frees it within 1 s, and after respawning is offered the actions and climbs with the keys.
* [US-057-1-2 Watchers see a smooth climb and stop](US-057-1-2-watchers-see-a-smooth-climb-and-stop.sqf) - The server, the headless client or a second player draw a climb without jumps or going back, stopping where the climber stops.
* [US-057-3 A late joiner sees a smooth climb](US-057-3-a-late-joiner-sees-a-smooth-climb.sqf) - The same for a player who joined in progress (DEF-07).
* [PERF-03 The height is shared at most 10 times a second](PERF-03-the-height-is-shared-at-most-10-times-a-second.sqf) - The server shares the length above the hip only when it moves, no more than 10 times a second, and where the climber stops.
