# The checks of M02

* [US-005-1 Place a hook at the roof edge](US-005-1-place-a-hook-at-the-roof-edge.sqf) - Placing the long hook at a roof's lip puts the rope up on the lip, facing out, hanging down the face, and the hook leaves the inventory.
* [US-005-2 Get on at the top and descend](US-005-2-get-on-at-the-top-and-descend.sqf) - Getting on a placed rope from the top hangs the player AT_TOP, and they climb down and slide to the ground.
* [US-006-1 Climb at the set speeds](US-006-1-climb-at-the-set-speeds.sqf) - Climb up, climb down and slide move the player at their speed settings, hand climbing slowed by load and sliding not.
* [US-006-2 Hold still and change at any point](US-006-2-hold-still-and-change-at-any-point.sqf) - Letting a key go holds the player still, and they change between climbing up, down and sliding at any point.
* [US-007-1 Climbing up stops at the anchor](US-007-1-climbing-up-stops-at-the-anchor.sqf) - Climbing up stops AT_TOP below the anchor, held still, from where the player climbs down, slides or lets go.
* [US-007-2 Climb over with room](US-007-2-climb-over-with-room.sqf) - At the top with room, climb over ends crouched on the top behind the lip with the weapon held, the rope free.
* [US-020 Hit in the leg stays on](US-020-hit-in-the-leg-stays-on.sqf) - A bullet that leaves the player awake leaves them on the rope at the same height, and they climb, slide and let go.
* [US-022 Out of stamina halfway up](US-022-out-of-stamina-halfway-up.sqf) - Climbing, walking the wall and push off drain stamina; at zero they are refused while holding, climbing down, sliding and letting go work, until 10 s of stamina is back.
* [US-023 No room to climb over](US-023-no-room-to-climb-over.sqf) - At the top under a block, climb over is refused for no room and the player stays AT_TOP.
* [US-024 The rope ends above the ground](US-024-the-rope-ends-above-the-ground.sqf) - On a rope that ends above the ground, climbing down and sliding stop AT_END with the feet at the rope's end.
* [US-027 Placing a hook where there is no edge](US-027-placing-a-hook-where-there-is-no-edge.sqf) - Placing on open ground, 5 m back from a lip or at a 1 m step is refused with no edge, and the hook stays.
* [US-032 Fire at the rope](US-032-fire-at-the-rope.sqf) - Rifle fire and an explosion at a rope leave it up with its climber, and no action cuts it.
* [US-066-1 Walk the wall and swing back](US-066-1-walk-the-wall-and-swing-back.sqf) - Move left and move right walk the player along the wall at the sideways speed until gravity holds them 30 degrees off, and released they swing back to rest.
* [US-066-4 Walk the wall while climbing](US-066-4-walk-the-wall-while-climbing.sqf) - While walking the wall the player climbs down, slides and climbs up, and reaches the top straight below the anchor.
* [US-067-1 Push off straight out and back](US-067-1-push-off-straight-out-and-back.sqf) - A push off with 10 m and with 3 m of rope above the hands goes out and comes back as far and as soon as section 1 says, with no bounce.
* [US-067-2 Push off to the side](US-067-2-push-off-to-the-side.sqf) - Push off with move left or move right held goes off at 45 degrees toward that side.
* [US-067-3 Bound down the wall](US-067-3-bound-down-the-wall.sqf) - Slide or climb down held during a push off brings the player back onto the wall lower down.
* [US-067-5 Let go mid-swing](US-067-5-let-go-mid-swing.sqf) - Letting go mid-swing leaves the rope with the velocity the player has.
* [US-067-7 Push off and walk do nothing without a wall](US-067-7-push-off-and-walk-do-nothing-without-a-wall.sqf) - At the top, hanging free, while swinging away and while climbing over, push off and the move keys do nothing.
* [US-070 Swing in through an opening](US-070-swing-in-through-an-opening.sqf) - A push off and a slide swing the player's drawn body into a gap in the wall, and let go lands inside or outside as the swing goes. Holds M02-006.
* [US-070-4 Climb in at a window too low to stand](US-070-4-climb-in-at-a-window-too-low-to-stand.sqf) - At a window too low to stand in, climb over steps the player in crouched on the sill. Holds M02-008.
* [US-071 Step off onto a ledge beside the rope](US-071-step-off-onto-a-ledge-beside-the-rope.sqf) - A ledge beside or below the rope offers climb over once the feet reach it and steps the player onto it crouched; under an overhang it is refused for no room.
* [US-071-3 Another player gets on after a step off](US-071-3-another-player-gets-on-after-a-step-off.sqf) - After a step off the rope hangs free and a second player gets on it; a step off forged from their machine does nothing. Waits on DEF-07.
* [US-072-1 Swing back into the wall](US-072-1-swing-back-into-the-wall.sqf) - Swinging back after a push off or a walk stops the player 0.3 m off the wall with no drawn part through it and no bounce. Holds M02-002.
* [US-072-3 A column or a vehicle in the way stops me](US-072-3-a-column-or-a-vehicle-in-the-way-stops-me.sqf) - A column standing out of the wall and a vehicle parked against it stop a walk along the wall 0.3 m off them.
* [US-072-5 Climb through a ledge the rope runs through](US-072-5-climb-through-a-ledge-the-rope-runs-through.sqf) - Sliding and climbing through a ledge the rope runs through pass it, not pushed sideways. Holds M02-003.
* [US-073 A modified client swings beyond the rope](US-073-a-modified-client-swings-beyond-the-rope.sqf) - A client that moves its climber beyond the rope changes no state and every machine draws the rope within range; forged climb over and height requests are refused or dropped.
* [US-074 A long frame does not fling me](US-074-a-long-frame-does-not-fling-me.sqf) - A half-second frame moves the player no further than 0.05 s of swing, and a push off at 20 frames a second matches one at the machine's rate.
* [CLB-04 A heavy load climbs at the floor](CLB-04-a-heavy-load-climbs-at-the-floor.sqf) - With a load past the floor, hand climbing and walking the wall run at the floor's speed and sliding is not slowed. Holds M02-004.
* [CLB-05 Knocked unconscious falls off](CLB-05-knocked-unconscious-falls-off.sqf) - Knocked unconscious, the player leaves the rope at once and falls, the rope is freed, and they wake where they fell. Holds M02-001.
* [CTL-01 Slide, climb over and the wall keys](CTL-01-slide-climb-over-and-the-wall-keys.sqf) - Slide, climb over, move left, move right and push off are keybinds with their defaults, none banned, and do nothing off a rope.
* [CTL-02 The rope actions in the scroll menu](CTL-02-the-rope-actions-in-the-scroll-menu.sqf) - On a rope the scroll menu offers each action while it applies, and each does what its key does.
* [MP-06 Another player sees the walk and the push off](MP-06-another-player-sees-the-walk-and-the-push-off.sqf) - A second player, from the start or joining later, sees the walk and push off smoothly and the rope as it is, also against a modified client. Waits on DEF-07.
