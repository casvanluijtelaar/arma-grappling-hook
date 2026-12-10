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
// The climber swings about this point, this far out over the drop from the anchor on the lip (CLB-14). It is
// a little nearer the face than AGH_KEEP_OUT, so that hanging below a straight face the climber leans toward
// it and the keep-out holds their hands its distance off it: a push off comes back to rest where the
// keep-out stops it, with no swing back out, wherever on the lip the anchor lies to a few centimetres, and
// the feet, which hang AGH_ROPE_HANDS_OUT further out, are clear of the rims and sills of the face when the
// climber lets go.
#define AGH_SWING_OUT 0.2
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
