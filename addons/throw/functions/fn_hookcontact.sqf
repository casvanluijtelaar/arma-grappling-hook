// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [projectile, touchedASL, surfaceNormal, touchedObject, velocity, turned] call agh_fnc_hookContact, on the thrower's machine:
// the hook's first contact (PR-01 step 4). Reports it once to the server, [unit, itemClass, originASL, touchedASL,
// surfaceNormal, touchedObject, arrival] to agh_fnc_srvLanding, the arrival being the hook's velocity there, and
// removes the hook in flight, which the server's catch or missed hook replaces. The laid rope is rebuilt from the
// arrival, and the server holds it to the throw (AUTH-03): where the velocity is not the one the hook came in with, turned,
// off a glance or of a hook that is gone, or reads none, it is worked out from the launch and the way flown. So it is for a
// hook that sank through the sea, for the flight to the surface above where it touched (agh_fnc_seaTop).
#include "..\script_component.hpp"

params ["_projectile", "_pos", "_normal", "_object", ["_velocity", []], ["_turned", false]];
private _throw = _projectile getVariable ["agh_throw", []];
if (_throw isEqualTo []) exitWith {};
_projectile setVariable ["agh_throw", []];
_throw params ["_unit", "_item", "_origin", ["_launch", [0, 0, 0]], ["_leftAt", 0]];
private _end = [_pos] call agh_fnc_seaTop;
if (agh_lay_live && { _turned || { _end isNotEqualTo _pos } || { vectorMagnitude _velocity < 0.5 } }) then {
    private _across = vectorMagnitude [_launch select 0, _launch select 1, 0];
    private _t = (if (_across > 2) then { (_end distance2D _origin) / _across } else { time - _leftAt }) max 0.01;
    _velocity = ((_end vectorDiff _origin) vectorMultiply (1 / _t)) vectorAdd [0, 0, -4.9033 * _t];
};
[_unit, _item, _origin, _pos, _normal, _object, _velocity] remoteExecCall ["agh_fnc_srvLanding", 2];
[{ if (!isNull _this) then { deleteVehicle _this } }, _projectile] call CBA_fnc_execNextFrame;
