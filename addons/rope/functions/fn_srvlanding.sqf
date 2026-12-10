// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, itemClass, originASL, touchedASL, surfaceNormal, touchedObject, arrival] remoteExecCall ["agh_fnc_srvLanding", 2]:
// the server takes a thrown hook's landing report (PR-04). The report is evidence the server checks (AUTH-03):
// a malformed one is dropped and logged once, with no decision. A well-formed one counts only for a throw the
// server saw: the oldest throw of that item by that unit in the last 60 s that no report has answered yet
// (spec/04-functional-requirements.md, section 1). The report answers that throw, so it is decided once
// (agh_fnc_landingDecide). A report for which the server has no such throw waits up to 2 s for it, in case the
// throw's own message is still on its way, and is then dropped and logged once: a forged or repeated report
// leaves neither a rope nor a missed hook. The arrival, the hook's velocity at contact, may be left out.
#include "..\script_component.hpp"

if (!isServer) exitWith {};
private _req = +_this;
if (_req isEqualType [] && { count _req == 6 }) then { _req pushBack [] };
if !(["agh_fnc_srvLanding", _req, [objNull, "", [], [], [], objNull, []]] call agh_fnc_requestOk) exitWith {};
_req params ["_unit", "_item", "_origin", "_touched", "_normal", "_object", "_arrival"];

private _isVec = { _this isEqualTypeArray [0, 0, 0] && { (_this findIf { !finite _x }) == -1 } };
private _sender = [remoteExecutedOwner, "local"] select !isRemoteExecuted;
if (!(_item in ["agh_hook_short", "agh_hook_long"]) || { !(_origin call _isVec) } || { !(_touched call _isVec) } || { !(_normal call _isVec) }) exitWith {
    diag_log text format ["AGH|refused|agh_fnc_srvLanding|%1", _sender];
};
if !(_arrival call _isVec && { vectorMagnitude _arrival > 0.1 }) then { _arrival = [] };

// [unit, item] call _claim: takes the oldest unanswered throw of the item by the unit in the last 60 s off the
// unit's list, and returns where the server had the thrower then, or [] when there is none.
private _claim = {
    params ["_unit", "_item"];
    private _seen = (_unit getVariable ["agh_throw_seen", []]) select { time - (_x select 0) < 60 };
    private _i = _seen findIf { (_x select 2) == _item };
    private _pos = [];
    if (_i >= 0) then { _pos = (_seen deleteAt _i) select 1 };
    _unit setVariable ["agh_throw_seen", _seen];
    _pos
};

private _args = [_unit, _item, _origin, _touched, _normal, _arrival];
private _at = [_unit, _item] call _claim;
if (_at isNotEqualTo []) exitWith { (_args + [_at, _object]) call agh_fnc_landingDecide };
private _box = [[]];
[
    {
        params ["_unit", "_item", "", "_claim", "_box"];
        private _p = [_unit, _item] call _claim;
        _box set [0, _p];
        _p isNotEqualTo []
    },
    { params ["", "", "_args", "", "_box"]; (_args + [_box select 0, _this select 6]) call agh_fnc_landingDecide },
    [_unit, _item, _args, _claim, _box, _sender, _object], 2,
    { diag_log text format ["AGH|refused|agh_fnc_srvLanding|%1", _this select 5] }
] call CBA_fnc_waitUntilAndExecute;
