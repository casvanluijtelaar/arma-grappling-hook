// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [anchor, reason] call agh_fnc_ropeRemove, on the server: takes a rope down (reason "retrieved", "zeus" or
// "broken"). A holder is released as if they let go. The count drops, the join-in-progress entry goes,
// agh_ropeDown is raised on every machine with a player, and the anchor is deleted once that has gone out.
#include "..\script_component.hpp"

params ["_anchor", "_reason"];
if (_anchor getVariable ["agh_rope_removed", false]) exitWith {};
_anchor setVariable ["agh_rope_removed", true, true];

private _holder = _anchor getVariable ["agh_holder", objNull];
if (!isNull _holder) then {
    [_anchor, objNull] call agh_fnc_setHolder;
    [_holder] remoteExecCall ["agh_fnc_clRelease", _holder];
};

agh_ropeCount = agh_ropeCount - 1;
publicVariable "agh_ropeCount";

remoteExecCall ["", netId _anchor];
["agh_rope_down", [_anchor, _reason]] call CBA_fnc_globalEvent;
[{ deleteVehicle (_this select 0) }, [_anchor], 2] call CBA_fnc_waitAndExecute;
