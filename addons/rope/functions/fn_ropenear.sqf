// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [posASL, anchor] call agh_fnc_ropeNear: whether the position is in a ball round the whole rope, its coil and the reach,
// worked out once for each rope: most ropes a player is not near are told apart here.
#include "..\script_component.hpp"

params ["_pos", "_anchor"];
private _ball = _anchor getVariable "agh_rope_ball";
if (isNil "_ball") then {
    private _corners = _anchor getVariable ["agh_corners", [getPosASL _anchor]];
    private _mid = (_corners select 0) vectorAdd (((_corners select -1) vectorDiff (_corners select 0)) vectorMultiply 0.5);
    _ball = [_mid, 4 + selectMax (_corners apply { _x distance _mid })];
    _anchor setVariable ["agh_rope_ball", _ball];
};
_pos distance (_ball select 0) <= (_ball select 1)
