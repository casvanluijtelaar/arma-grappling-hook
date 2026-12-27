// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, anchor] call agh_fnc_getOn: asks the server to put the unit on the rope (PR-06). The unit moves onto
// it only once the server grants it (AUTH-06). A unit on a rope asks for none: to the server a request says that the
// unit is on no rope (MP-02).
#include "..\script_component.hpp"

params [["_unit", objNull, [objNull]], ["_anchor", objNull, [objNull]]];
if (!hasInterface || {isNull _unit} || {!local _unit} || {(_unit getVariable ["agh_climbState", "OFF"]) isNotEqualTo "OFF"}) exitWith {};

[_unit, _anchor] remoteExecCall ["agh_fnc_srvGetOn", 2];
