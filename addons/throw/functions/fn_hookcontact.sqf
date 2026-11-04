// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [projectile, touchedASL, surfaceNormal, touchedObject, velocity] call agh_fnc_hookContact, on the thrower's machine:
// the hook's first contact (PR-01 step 4). Reports it once to the server, [unit, itemClass, originASL, touchedASL,
// surfaceNormal, touchedObject, arrival] to agh_fnc_srvLanding, the arrival being the hook's velocity there, and
// removes the hook in flight, which the server's catch or missed hook replaces.
#include "..\script_component.hpp"

params ["_projectile", "_pos", "_normal", "_object", ["_velocity", []]];
private _throw = _projectile getVariable ["agh_throw", []];
if (_throw isEqualTo []) exitWith {};
_projectile setVariable ["agh_throw", []];
_throw params ["_unit", "_item", "_origin"];
[_unit, _item, _origin, _pos, _normal, _object, _velocity] remoteExecCall ["agh_fnc_srvLanding", 2];
[{ if (!isNull _this) then { deleteVehicle _this } }, _projectile] call CBA_fnc_execNextFrame;
