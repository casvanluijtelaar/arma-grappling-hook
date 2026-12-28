// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor] call agh_fnc_ropeUndraw, on a machine with a player: deletes the rope this machine drew, and
// that of any rope whose anchor is gone, with its bare hook.
#include "..\script_component.hpp"

params ["_anchor"];
if (!hasInterface) exitWith {};
{
    private _a = _y get "anchor";
    if (_a isEqualTo _anchor || {isNull _a}) then {
        deleteVehicle ((_y get "laid") + (_y get "moving") + [_y get "hook"]);
        agh_rope_drawn deleteAt _x;
        if (!isNull _a) then { _a setVariable ["agh_ropeDrawn", nil] };
    };
} forEach +agh_rope_drawn;
