// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [line] call agh_fnc_lineRemove, on the server: the grapple gun's line goes, once reeled in or with a shooter
// who left the game (GUN-03, PLAT-09). A rider still on it falls as if they let go. Its join-in-progress entry
// goes, every machine with a player stops drawing it (agh_line_down), and the anchor is deleted once that has
// gone out. Nothing of it stays on the edge.
#include "..\script_component.hpp"

params ["_line"];
if (isNull _line || {_line getVariable ["agh_rope_removed", false]}) exitWith {};
_line setVariable ["agh_rope_removed", true, true];
private _holder = _line getVariable ["agh_holder", objNull];
if (!isNull _holder) then {
    [_line, objNull] call agh_fnc_setHolder;
    [_holder] remoteExecCall ["agh_fnc_clRelease", _holder];
};
remoteExecCall ["", netId _line];
["agh_line_down", [_line]] call CBA_fnc_globalEvent;
[{ deleteVehicle (_this select 0) }, [_line], 2] call CBA_fnc_waitAndExecute;
