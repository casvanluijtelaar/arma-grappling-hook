// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
#define COMPONENT rope
#include "\z\agh\addons\main\script_mod.hpp"
#include "\z\agh\addons\main\script_macros.hpp"
// A second request to get on within this, s, of the grant of the first, and before the holder's machine reported a height,
// was sent before that grant arrived (agh_fnc_srvGetOn).
#define AGH_ASK_TWICE 5
// The server waits at most this, s, to see a placed hook gone from the unit's inventory before the unit places another
// (agh_fnc_srvPlace): longer than any connection that holds.
#define AGH_PLACE_WAIT 60
// The look for an edge "Place hook" is offered by (agh_fnc_placeLook, PERF-08): this often at most, s, and only once the
// player has moved this far, m, or turned this far, degrees, since the last.
#define AGH_PLACE_LOOK 0.5
#define AGH_PLACE_MOVED 0.1
#define AGH_PLACE_TURNED 10
// What a frame does of a look, in the units of agh_fnc_edgeWalk.
#define AGH_PLACE_UNITS 5
// Where a look reads the height of the ground first, m from the feet: two rings, the outer as far off as the foot of a face
// that leans out below a lip can be. And how much lower the ground between them is taken to lie at most, m.
#define AGH_PLACE_AROUND [[0, 3.6, 0], [2.55, 2.55, 0], [3.6, 0, 0], [2.55, -2.55, 0], [0, -3.6, 0], [-2.55, -2.55, 0], [-3.6, 0, 0], [-2.55, 2.55, 0], [0, 1.8, 0], [1.27, 1.27, 0], [1.8, 0, 0], [1.27, -1.27, 0], [0, -1.8, 0], [-1.27, -1.27, 0], [-1.8, 0, 0], [-1.27, 1.27, 0]]
#define AGH_PLACE_ROUGH 0.1
// A reported origin counts within this, m, of where the server has the player, and a claimed flight within it of that origin
// (AUTH-03, agh_fnc_layDecide); and the hook's speed at the origin may be this many times its most.
#define AGH_REPORT_NEAR 5
#define AGH_FLIGHT_OVER 1.1
// A hook that falls for the laid rope and has not come to lie still within this, s, is taken to lie where it is then.
#define AGH_LAY_FALL_MAX 10
// A hook that fell for the laid rope lies still once it has not moved 1 cm for this long, s (SPK-07, agh_fnc_layTick).
#define AGH_LAY_STILL 0.15
// Its trace begins this long, s, into that.
#define AGH_LAY_SETTLE 0.03
// The hook that fell for a laid rope stays this long, s, after the rope is up, so that every machine takes it from sight in
// the frame it shows the rope (agh_fnc_layPlace).
#define AGH_LAY_FELL_GONE 1
// A laid rope is drawn this far, m, off what it lies on (agh_fnc_layPose).
#define AGH_LAY_OFF 0.02
// Within this, m, of a rope a player gets on or retrieves it (spec/04-functional-requirements.md, section 1).
#define AGH_REACH 2
// To get on from the top (CLB-13): the edge may lie this far, m, behind the feet, as they stand on the front of a top
// narrower than they are; and the way out passes at least this far over it.
#define AGH_REACH_PAST 0.3
#define AGH_REACH_OVER 0.7
// The height over the feet a standing head is at: over what is lower than it, a railing or a low wall, a player gets on
// a rope (agh_fnc_ropeWayOn, CLB-13). The same for every stance, as eyePos can read a head lower than it is.
#define AGH_HEAD_UP 1.7
// For each metre a part goes out as it goes down, its climber's hip hangs this much further out, m: the soles of the feet on
// the wall are about that far below the hip. And a part that goes out by more than AGH_LEANS, m, from its top leans.
#define AGH_LEAN_OUT 0.4
#define AGH_LEANS 0.03
// The least rope above a climber's hip, at the top of the lowest parts.
#define AGH_TOP_LEAST 0.2
// The units of work of the laid rope done at a time (agh_fnc_layTick).
#define AGH_LAY_SLICE 4
// What a unit of the laid rope's work takes, ms, on the i5-6300HQ it was measured on, but for the dearest ones
// (agh_fnc_layTick).
#define AGH_LAY_UNIT_MS 0.08
