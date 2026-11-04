// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [sinElevation] call agh_fnc_throwSpeed: the speed a hook is thrown at, in m/s, from the thrown hook reach
// settings (THR-01). With g = 9.81 and s the sine of the throw's elevation:
//   v^2 = g * horizontal * (1 - s^2) + 2 * g * vertical * s^2    for a throw upward,
//   v^2 = g * horizontal                                         for a level or downward one.
// The hook flies with no air friction, so straight up it rises the vertical reach above the hand, and at 45
// degrees over flat ground it reaches half the horizontal reach plus the vertical reach, the horizontal reach
// itself with the defaults' ratio of two to one.
#include "..\script_component.hpp"

params ["_s"];
private _s2 = [0, _s * _s] select (_s > 0);
sqrt (9.81 * agh_throwReachHorizontal * (1 - _s2) + 2 * 9.81 * agh_throwReachVertical * _s2)
