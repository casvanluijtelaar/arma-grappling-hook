// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor] call agh_fnc_ropeLine: the line a rope's climber moves along, [topASL, bottomASL, facing]. It runs
// straight down from AGH_LINE_OUT out over the drop from the anchor on the lip, to the rope's bottom end.
// Works on every machine that has the anchor's state.
#include "..\script_component.hpp"

params ["_anchor"];

private _facing = _anchor getVariable ["agh_facing", 0];
private _top = (getPosASL _anchor) vectorAdd [AGH_LINE_OUT * sin _facing, AGH_LINE_OUT * cos _facing, 0];
[_top, _anchor getVariable ["agh_bottomASL", _top], _facing]
