# The checks of M00

* [US-009-1 Let go by the key drops at once](US-009-1-let-go-key-drops-at-once.sqf) - On a rope at any height, pressing let go drops the player at once, and every machine with a player reads the rope free.
* [US-009-2 No damage at 2 m](US-009-2-no-damage-at-2-m.sqf) - Letting go 2 m above the ground does no damage; from higher, the game's normal fall damage.
* [US-009-3 Let go in the scroll menu](US-009-3-let-go-in-the-scroll-menu.sqf) - On a rope, "Let go of the rope" is in the scroll menu and drops the player as the key does; off a rope it is not offered.
* [US-064-1 Leg damage from 3 m](US-064-1-leg-damage-from-3-m.sqf) - Letting go 3 m or more above the ground deals the game's leg damage for a fall from that height.
* [US-064-2 A fall from 15 m as the game's](US-064-2-fall-from-15-m-as-the-game.sqf) - Letting go 15 m up does what the game's own fall from 15 m does, no more and no less.
* [CLB-02 Let go keeps the velocity](CLB-02-let-go-keeps-the-velocity.sqf) - Let go releases the player at once with the velocity they had.
* [CTL-01 The rope keys](CTL-01-rope-keys.sqf) - Climb up, climb down and let go are CBA keybinds with their defaults, act while held, and act only on a rope.
* [CTL-02 The actions offered when they apply](CTL-02-actions-offered-when-they-apply.sqf) - Place hook, get on, retrieve and let go are scroll-menu actions, offered only when they apply, that do what they say.
* [CTL-02-2 The actions after a respawn](CTL-02-2-actions-after-respawn.sqf) - A player who dies and respawns is offered the actions as before.
* [CTL-02-3 A respawn on the rope](CTL-02-3-respawn-on-the-rope.sqf) - A player who dies on a rope respawns off it, the rope freed on every machine, with get on, retrieve and let go offered and working as before.
