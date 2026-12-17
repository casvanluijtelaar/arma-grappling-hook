// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, degrees] call agh_fnc_ropeTurn, on the climber's machine: turns the climber on the rope by degrees,
// clockwise seen from above, as far as the whole circle (CLB-03). The climber hangs from the rope by the hip and
// turns round it there, where they hang. The keep-out holds that line as far off every surface as the body reaches
// to any side, and the keep-out beyond it (agh_fnc_keepOut, CLB-14), so every turn has the room it needs, at rest
// against the face as well as swung out from it, and none is refused. Not on the grapple gun's line. Returns the
// turn now, in degrees from facing the face.
#include "..\script_component.hpp"

params ["_unit", "_deg"];
if (isNil "agh_climb_hold" || { (agh_climb_hold get "unit") isNotEqualTo _unit } || { agh_climb_hold getOrDefault ["line", false] }) exitWith { 0 };
// Kept between -180 and 180 degrees from facing the face.
private _turn = (((agh_climb_hold getOrDefault ["turn", 0]) + _deg + 540) mod 360) - 180;
agh_climb_hold set ["turn", _turn];
_turn
