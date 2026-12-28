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
// The units of work of the laid rope done at a time (agh_fnc_layTick).
#define AGH_LAY_SLICE 4
// What a unit of the laid rope's work takes, ms, on the i5-6300HQ it was measured on, but for the dearest ones
// (agh_fnc_layTick).
#define AGH_LAY_UNIT_MS 0.08
