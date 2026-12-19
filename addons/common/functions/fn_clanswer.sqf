// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, kind, data] remoteExecCall ["agh_fnc_clAnswer", unit], from the server: the server's answer to a
// request, acted on where the unit is local (agh_fnc_answer lists the kinds). A refusal raises agh_refused
// and shows the reason's hint (FB-03).
#include "..\script_component.hpp"

if !(call agh_fnc_fromServer) exitWith {};
params [["_unit", objNull, [objNull]], ["_kind", "", [""]], ["_data", ""]];
if (isNull _unit || {!local _unit}) exitWith {};

switch (_kind) do {
    case "refused": {
        ["agh_refused", [_unit, _data]] call CBA_fnc_localEvent;
        if (_unit isEqualTo player) then { [_data] call agh_fnc_hint };
    };
    case "granted": {
        _data params [["_anchor", objNull, [objNull]], ["_fromTop", false, [false]]];
        // A holder on foot who pressed climb up or climb down at the wall goes that way once on (GUN-02, CLB-16).
        private _want = if (isNil "agh_foot_hold") then { "" } else { agh_foot_hold get "want" };
        [_unit, _anchor, _fromTop] call agh_fnc_holdStart;
        if (_want isNotEqualTo "") then { [_unit, _want] call agh_fnc_setClimbInput };
    };
    case "onFoot": {
        _data params [["_anchor", objNull, [objNull]], ["_length", 0, [0]]];
        [_unit, _anchor, _length] call agh_fnc_footStart;
    };
    case "climbOver": {
        _data params [["_lip", [], [[]]], ["_end", [], [[]]], ["_inward", 0, [0]]];
        [_unit, _lip, _end, _inward] call agh_fnc_climbOverMove;
    };
    case "placed": {
        _unit removeItem _data;
    };
    case "retrieved": {
        // A thrown hook is a magazine, a placed hook an item (US-078, RET-01).
        if (isClass (configFile >> "CfgMagazines" >> _data)) then { _unit addMagazine _data } else { _unit addItem _data };
    };
};
