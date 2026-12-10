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
// The climber swings about this point, this far out over the drop from the anchor on the lip (CLB-14): 1 cm
// beyond AGH_KEEP_OUT, so that hanging below a face flush with the lip the front of the climber's body, the
// hands' line, rests 0.3 m off it as US-072 promises, at the top, on getting on and after a push off alike,
// and a push off comes back to rest against the keep-out with no swing back out. The keep-out does not push
// a body out of the distance it is already in, so a rest point nearer the face would leave the body there.
#define AGH_SWING_OUT 0.31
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
// After running out, climbing up, walking the wall and push off stay blocked until stamina is back to this
// many seconds of sprint (CLB-04).
#define AGH_STAMINA_RESUME 10
// The heights above the feet at which the keep-out looks for surfaces: the feet, the hips and the hands.
#define AGH_BODY_HEIGHTS [0.15, 0.9, 1.6]
// The one body height whose keep-out also casts the rays beside the step (agh_fnc_keepOut).
#define AGH_SIDE_RAYS_AT 0.9
// How far a unit that leaves the rope stands its origin off anything toward the face (agh_fnc_holdEnd): the
// 0.45 m the feet hung off a face in M02's in-game check, clear of its rims and sills (CLB-02).
#define AGH_LEAVE_ROOM 0.45
