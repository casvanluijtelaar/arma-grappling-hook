// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, itemClass, originASL, touchedASL, surfaceNormal, touchedObject, arrival] remoteExecCall ["agh_fnc_srvLanding", 2]:
// the server takes a landing report of a thrown hook, thrown or fired by the grapple gun (PR-03, PR-04). The
// report is evidence the server checks (AUTH-03): a malformed one is dropped and logged once, with no decision.
// A well-formed one counts only for a throw or shot the server saw that no report has answered yet
// (agh_fnc_claimShot); it answers that throw, so it is decided once (agh_fnc_landingDecide). A forged or
// repeated report leaves neither a rope nor a missed hook. The arrival, the hook's velocity at contact,
// may be left out while agh_lay_live is off.
#include "..\script_component.hpp"

if (!isServer) exitWith {};
private _req = +_this;
if (_req isEqualType [] && { count _req == 6 }) then { _req pushBack [] };
if !(["agh_fnc_srvLanding", _req, [objNull, "", [], [], [], objNull, []]] call agh_fnc_requestOk) exitWith {};
_req params ["_unit", "_item", "_origin", "_touched", "_normal", "_object", "_arrival"];

private _isVec = { _this isEqualTypeArray [0, 0, 0] && { (_this findIf { !finite _x }) == -1 } };
private _sender = [remoteExecutedOwner, "local"] select !isRemoteExecuted;
if (!(_item in ["agh_hook_short", "agh_hook_long", "agh_gunhook_short", "agh_gunhook_long"]) || { !(_origin call _isVec) } || { !(_touched call _isVec) } || { !(_normal call _isVec) }) exitWith {
    diag_log text format ["AGH|refused|agh_fnc_srvLanding|%1", _sender];
};
if !(_arrival call _isVec && { vectorMagnitude _arrival > 0.1 }) then { _arrival = [] };
// The laid rope needs the arrival to rebuild the hook's flight (ROPE-10, AUTH-03).
if (agh_lay_live && { _arrival isEqualTo [] }) exitWith {
    diag_log text format ["AGH|refused|agh_fnc_srvLanding|%1", _sender];
};

[_unit, _item, {
    params ["_unit", "_item", "_origin", "_touched", "_normal", "_arrival", "_object", "_sender", "_at", "_source", "_moving"];
    [_unit, _item, _origin, _touched, _normal, _arrival, _at, _object, _sender, _source, _moving] call agh_fnc_landingDecide;
}, [_unit, _item, _origin, _touched, _normal, _arrival, _object, _sender], "agh_fnc_srvLanding"] call agh_fnc_claimShot;
