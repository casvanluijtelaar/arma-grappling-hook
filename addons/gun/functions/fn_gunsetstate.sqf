// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, state] call agh_fnc_gunSetState, on the server: writes the gun state of the unit that carries the gun,
// agh_gunState, LOADED, HOOK_OUT, ON_LINE or REELING (02-domain-model.md, section 5), as a public variable;
// a "LOADED" also tells the unit's machine to load the hook (agh_fnc_clGunLoad), the server's word that alone
// refills the gun (C9).
#include "..\script_component.hpp"

params ["_unit", "_state"];
if (!isServer || {isNull _unit}) exitWith {};
_unit setVariable ["agh_gunState", _state, true];
if (_state isEqualTo "LOADED") then { [_unit] remoteExecCall ["agh_fnc_clGunLoad", _unit] };
