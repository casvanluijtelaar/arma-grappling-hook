// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
#define COMPONENT climb
#include "\z\agh\addons\main\script_mod.hpp"
#include "\z\agh\addons\main\script_macros.hpp"

// The climber's swing (CLB-14) and the values of spec/04-functional-requirements.md, section 1.
#define AGH_GRAVITY 9.81
#define AGH_DAMPING 0.6
// A keep-out ray from the front of the body starts this far along itself, clear of the held rope that
// hangs through the hands' line (agh_fnc_keepOut).
#define AGH_ROPE_CLEAR 0.05
// A frame longer than this counts as this long (US-074).
#define AGH_MAX_STEP 0.05
#define AGH_KEEP_OUT 0.3
#define AGH_WALL_REACH 1.0
#define AGH_WALL_PUSH 4.9
#define AGH_PUSH_OFF 3.0
// A climber is at rest once their speed has stayed under AGH_REST_SPEED for AGH_REST_TIME.
#define AGH_REST_SPEED 0.05
#define AGH_REST_TIME 1
// The climber's machine looks for a top to step off onto at most this often (CLB-15), in seconds.
#define AGH_LOOK_EVERY 0.5
// The heights above the feet at which the keep-out looks for surfaces: the feet, the hips and the hands.
#define AGH_BODY_HEIGHTS [0.15, 0.9, 1.6]
// The one body height whose keep-out also casts the rays beside the step (agh_fnc_keepOut).
#define AGH_SIDE_RAYS_AT 0.9
// How far a unit that leaves the rope stands its origin off anything toward the face (agh_fnc_holdEnd): the
// 0.45 m the feet hung off a face in M02's in-game check, clear of its rims and sills (CLB-02).
#define AGH_LEAVE_ROOM 0.45
// A rope animation state the game has not reached this many seconds after the hold asked for it is put at once
// (agh_fnc_holdAnim).
#define AGH_ANIM_SETTLE 0.6
// One loop of the climbing animation, two pulls of the hands, takes this much rope; the climbing states play
// it at these paces, in hundredths of a loop a second, each the last times the square root of two
// (addons/anims, agh_fnc_holdAnim).
#define AGH_ANIM_LOOP 0.6
#define AGH_ANIM_PACES ["013", "018", "025", "035", "050", "071", "100", "141", "200", "283"]
// Degrees the climber turns on the rope for one unit of the game's mouse aim input, as a standing player turns
// (agh_fnc_ropeTurn, CLB-03).
#define AGH_TURN_GAIN 1.0
// How long after a shot the game's turn of the unit is taken as the shot's kick, not the player's turn, in seconds (CLB-03).
#define AGH_KICK_TIME 0.5
// The share of the swing's velocity the unit carries for other machines to draw it on by (agh_fnc_holdMove, MP-06).
#define AGH_DRAW_VEL 0.5
// The game's own states a climber leaves the rope in (agh_fnc_weaponMove), which the mod shows on other
// machines with its rope states (agh_fnc_animOk).
#define AGH_LEAVE_MOVES ["amovpercmstpsraswrfldnon", "amovpercmstpsraswpstdnon", "amovpercmstpsraswlnrdnon", "amovpercmstpsnonwnondnon", "amovpknlmstpsraswrfldnon", "amovpknlmstpsraswpstdnon", "amovpknlmstpsraswlnrdnon", "amovpknlmstpsnonwnondnon"]
