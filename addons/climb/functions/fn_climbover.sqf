// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit] call agh_fnc_climbOver: asks the server to climb over (PR-08): at the top (CLB-06, CLB-08), or onto a
// top within the reach to step off of the feet, which this machine looks for again at the press (CLB-15).
// With neither, it does nothing. The server decides and runs the room check itself (AUTH-03, AUTH-06).
// Called where the unit is local, while it is on a rope.
#include "..\script_component.hpp"

params [["_unit", objNull, [objNull]]];
if (isNil "agh_climb_hold" || {(agh_climb_hold get "unit") isNotEqualTo _unit}) exitWith {};
private _m = agh_climb_hold;
// On the grapple gun's line, only at the top (GUN-02).
if !((_m get "state") isEqualTo "AT_TOP" || { !(_m getOrDefault ["line", false]) && { ([_unit] call agh_fnc_findStepTop) select 0 } }) exitWith {};
[_unit] remoteExecCall ["agh_fnc_srvClimbOver", 2];
