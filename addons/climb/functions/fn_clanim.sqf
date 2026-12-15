// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, move] remoteExecCall ["agh_fnc_clAnim", targets], from the server (agh_fnc_srvAnim): shows a climber
// whose machine is another in the move, at once (AUTH-07). A unit that is dead or down is left to the game's
// own body, which a move would take it out of (CLB-05).
#include "..\script_component.hpp"

if !(call agh_fnc_fromServer) exitWith {};
params [["_unit", objNull, [objNull]], ["_move", "", [""]]];
if (isNull _unit || { local _unit } || { !(_unit isKindOf "CAManBase") } || { !([_move] call agh_fnc_animOk) }) exitWith {};
if (!alive _unit || { !(lifeState _unit in ["HEALTHY", "INJURED"]) }) exitWith {};
_unit switchMove [_move];
