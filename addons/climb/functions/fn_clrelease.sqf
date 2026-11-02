// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit] remoteExecCall ["agh_fnc_clRelease", unit], from the server: the rope the unit holds has come down;
// the unit falls as if it let go (ROPE-07, MSN-02).
#include "..\script_component.hpp"

if !(call agh_fnc_fromServer) exitWith {};
params [["_unit", objNull, [objNull]]];
if (isNull _unit || {!local _unit}) exitWith {};

[_unit, "removed"] call agh_fnc_holdEnd;
