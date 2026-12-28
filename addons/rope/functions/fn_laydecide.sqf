// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, itemClass, originASL, touchedASL, surfaceNormal, arrival, throwPosASL, touchedObject, source, throwSpeed] call
// agh_fnc_layDecide, on the server, for a landing report agh_fnc_srvLanding has tied to a throw or shot (PR-04).
// throwPosASL is where the server had the thrower at that throw; touchedObject is the object the report names, objNull for
// terrain; source is "thrown" or "gun", as the server saw the hook leave (agh_fnc_thrown). A hook never misses for want
// of an edge. Plays the hook's one cling at the touched point (FB-02) and checks whether
// it may leave a rope:
//   1. The item is switched on. Every item is on until M08.
//   2. The origin is within the report tolerance of where the server has the unit now or had it at the throw, and the hook
//      could have flown from it to the touched point (AUTH-03, agh_fnc_flightBack): the flight run back passes within the
//      report tolerance of the origin, no faster there than the launch speed of the item with the speed the server has the
//      thrower moving at, throwSpeed at the throw, and a tenth more. A hook that touched under the sea flew to the surface
//      above there (agh_fnc_seaTop). Reason: outOfReach.
//   3. The rope count is below the limit. There is no limit until M08.
// A hook that may is in the laid rope's queue from here on (agh_fnc_layQueue), which decides whether it holds on an edge
// or lies with none and raises agh_decided then. One that may not is a miss (agh_fnc_missedHook). Returns its landing in the
// queue, or an empty HashMap for a miss.
#include "..\script_component.hpp"

params ["_unit", "_item", "_origin", "_touched", "_normal", "_arrival", "_at", "_object", "_source", ["_moving", 0]];
["agh_snd_cling", _touched] call agh_fnc_playSound;
private _may = call {
    if ((_at distance _origin) > AGH_REPORT_NEAR && { ((getPosASL _unit) distance _origin) > AGH_REPORT_NEAR }) exitWith { false };
    if (_arrival isEqualTo []) exitWith { false };
    _moving = _moving max vectorMagnitude velocity vehicle _unit;
    private _most = AGH_FLIGHT_OVER * (([agh_throwSpeed, agh_gunSpeed] select (_source isEqualTo "gun")) + _moving);
    ([_origin, [_touched] call agh_fnc_seaTop, _arrival, _most] call agh_fnc_flightBack) params ["_gap", "_speed"];
    _gap <= AGH_REPORT_NEAR && { _speed <= _most }
};
if (!_may) exitWith {
    private _holder = [_item, _touched, _normal] call agh_fnc_missedHook;
    _holder setVariable ["agh_origin", _origin, true];
    ["agh_decided", [_unit, _item, "miss", "outOfReach"]] call CBA_fnc_localEvent;
    createHashMap
};
[_unit, _item, _origin, _touched, _normal, _arrival, _object, _source] call agh_fnc_layQueue
