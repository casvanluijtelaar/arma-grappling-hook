# The checks of M02

* [US-006-1 Climb at the set speeds](US-006-1-climb-at-the-set-speeds.sqf) - Climb up, climb down and slide move the player at their speed settings, hand climbing slowed by load and sliding not.
* [US-006-2 Hold still and change at any point](US-006-2-hold-still-and-change-at-any-point.sqf) - Letting a key go holds the player still, and they change between climbing up, down and sliding at any point.
* [US-020 Hit in the leg stays on](US-020-hit-in-the-leg-stays-on.sqf) - A bullet that leaves the player awake leaves them on the rope at the same height, and they climb, slide and let go.
* [US-022 Out of stamina halfway up](US-022-out-of-stamina-halfway-up.sqf) - Climbing, walking the wall and push off drain stamina; at zero they are refused while holding, climbing down, sliding and letting go work, until any stamina is back.
* [US-024 The rope ends above the ground](US-024-the-rope-ends-above-the-ground.sqf) - On a rope that ends above the ground, climbing down and sliding stop AT_END with the feet at the rope's end.
* [US-032 Fire at the rope](US-032-fire-at-the-rope.sqf) - Rifle fire and an explosion at a rope leave it up with its climber, and no action cuts it.
* [US-066-1 Walk the wall and swing back](US-066-1-walk-the-wall-and-swing-back.sqf) - Move left and move right walk the player along the wall at the sideways speed until gravity holds them 30 degrees off, and released they swing back to rest.
* [US-066-4 Walk the wall while climbing](US-066-4-walk-the-wall-while-climbing.sqf) - While walking the wall the player climbs down, slides and climbs up, and reaches the top straight below the anchor.
* [US-067-1 Push off straight out and back](US-067-1-push-off-straight-out-and-back.sqf) - A push off with 10 m and with 3 m of rope above the hip goes out and comes back as far and as soon as section 1 says, with no bounce.
* [US-067-2 Push off to the side](US-067-2-push-off-to-the-side.sqf) - Push off with move left or move right held goes off at 45 degrees toward that side.
* [US-067-3 Bound down the wall](US-067-3-bound-down-the-wall.sqf) - Slide or climb down held during a push off brings the player back onto the wall lower down.
* [US-067-5 Let go mid-swing](US-067-5-let-go-mid-swing.sqf) - Letting go mid-swing leaves the rope with the velocity the player has.
* [US-067-7 Push off and walk do nothing without a wall](US-067-7-push-off-and-walk-do-nothing-without-a-wall.sqf) - At the top, hanging free, while swinging away and while climbing over, push off and the move keys do nothing.
* [US-070-1-3 Swing in and let go](US-070-1-3-swing-in-and-let-go.sqf) - A push off and a slide swing the player into a gap in the wall, and let go lands inside or outside as the swing goes. Holds M02-006.
* [US-070 Swing in through an opening](US-070-swing-in-through-an-opening.sqf) - On a dedicated server the server and the headless client draw the swing into a gap, the slide and the let go inside without a jump. Holds M02-011 and M02-012; waits on DEF-08, so it carries DEF-08 and not acceptance-m02.
* [US-074-1-2 A long frame moves me no further](US-074-1-2-a-long-frame-moves-me-no-further.sqf) - A half-second frame moves the player no further than 0.05 s of swing, and a push off at 20 frames a second matches one at the machine's rate.
* [US-074 A long frame does not fling me](US-074-a-long-frame-does-not-fling-me.sqf) - On a dedicated server the server and the headless client draw a swing hitched by a half-second frame without a jump. Waits on DEF-08, so it carries DEF-08 and not acceptance-m02.
* [CLB-04 A heavy load climbs at the floor](CLB-04-a-heavy-load-climbs-at-the-floor.sqf) - With a load past the floor, hand climbing and walking the wall run at the floor's speed and sliding is not slowed. Holds M02-004.
* [CLB-05 Knocked unconscious falls off](CLB-05-knocked-unconscious-falls-off.sqf) - Knocked unconscious, the player leaves the rope at once and falls, the rope is freed, and they wake where they fell. Holds M02-001.
* [CTL-01 Slide, climb over and the wall keys](CTL-01-slide-climb-over-and-the-wall-keys.sqf) - Slide, climb over, move left, move right and push off are keybinds with their defaults, push off on the player's jump key and none other banned, do nothing off a rope, and on a rope push off keeps its key from the game.
* [MP-06 Another player sees the walk and the push off](MP-06-another-player-sees-the-walk-and-the-push-off.sqf) - A second player, from the start or joining later, sees the walk and push off smoothly and the rope as it is, also against a modified client. Waits on DEF-07.
