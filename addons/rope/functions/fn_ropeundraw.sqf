// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor] call agh_fnc_ropeUndraw, on a machine with a player: deletes the rope this machine drew, and
// that of any rope whose anchor is gone, and the bare hook on its lip.
#include "..\script_component.hpp"

params ["_anchor"];
if (!hasInterface) exitWith {};
{
    private _key = _x;
    _y params ["_a", "_hangObjs", "_coilObjs", "", "", "", ["_hook", objNull], ["_restObjs", []]];
    if (_a isEqualTo _anchor || {isNull _a}) then {
        { deleteVehicle _x } forEach (_hangObjs + _coilObjs + (_restObjs - _hangObjs));
        deleteVehicle _hook;
        agh_rope_drawn deleteAt _key;
        if (!isNull _a) then { _a setVariable ["agh_ropeDrawn", nil] };
    };
} forEach +agh_rope_drawn;
