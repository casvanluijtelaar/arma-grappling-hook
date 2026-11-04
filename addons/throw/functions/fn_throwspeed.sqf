// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [sinElevation] call agh_fnc_throwSpeed: the speed a hook is thrown at, in m/s, from the thrown hook reach
// settings (THR-01). The hook flies with no air friction, so with g = 9.81:
//   - up to 45 degrees, v^2 = g * horizontal: thrown at 45 degrees over flat ground, it lands the horizontal
//     reach away;
//   - straight up, v^2 = 2 * g * vertical: it rises the vertical reach above the hand;
//   - between them, v^2 runs from the one to the other with the square of the elevation's sine, from 1/2 to 1.
#include "..\script_component.hpp"

params ["_s"];
private _w = (((_s * _s) - 0.5) / 0.5) max 0 min 1;
if (_s <= 0) then { _w = 0 };
sqrt (9.81 * agh_throwReachHorizontal * (1 - _w) + 2 * 9.81 * agh_throwReachVertical * _w)
