// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor] call agh_fnc_ropeUndraw, on a machine with a player: deletes the rope this machine drew, and
// that of any rope whose anchor is gone.
#include "..\script_component.hpp"

params ["_anchor"];
if (!hasInterface) exitWith {};
// The rope's physics (agh_physLive, SPK-10): stop stepping it and delete what it drew.
{
    if ((_y get "kind") isEqualTo "anchor" && { (_y get "obj") isEqualTo _anchor || { isNull (_y get "obj") } }) then {
        [_x] call agh_fnc_simRemove;
    };
} forEach +agh_sim;
{
    private _key = _x;
    _y params ["_a", "_hangObjs", "_coilObjs"];
    if (_a isEqualTo _anchor || {isNull _a}) then {
        { deleteVehicle _x } forEach (_hangObjs + _coilObjs);
        agh_rope_drawn deleteAt _key;
        if (!isNull _a) then { _a setVariable ["agh_ropeDrawn", nil] };
    };
} forEach +agh_rope_drawn;
