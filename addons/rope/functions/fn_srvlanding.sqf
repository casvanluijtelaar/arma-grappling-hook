// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, itemClass, originASL, touchedASL, surfaceNormal, touchedObject, arrival] remoteExecCall ["agh_fnc_srvLanding", 2]:
// the server takes a landing report of a thrown hook, thrown or fired by the grapple gun or a 40mm launcher (PR-03, PR-04). The
// report is evidence the server checks (AUTH-03): a malformed one is dropped and logged once, with no decision.
// A well-formed one counts only for a throw or shot the server saw that no report has answered yet
// (agh_fnc_claimShot); it answers that throw, so it is decided once (agh_fnc_layDecide). A forged or
// repeated report leaves neither a rope nor a missed hook. The arrival is the hook's velocity at contact.
#include "..\script_component.hpp"

if (!isServer) exitWith {};
if !(["agh_fnc_srvLanding", _this, [objNull, "", [], [], [], objNull, []]] call agh_fnc_requestOk) exitWith {};
params ["_unit", "_item", "_origin", "_touched", "_normal", "_object", "_arrival"];

private _isVec = { _this isEqualTypeArray [0, 0, 0] && { (_this findIf { !finite _x }) == -1 } };
private _sender = [remoteExecutedOwner, "local"] select !isRemoteExecuted;
// The rope needs the arrival to rebuild the hook's flight (ROPE-10, AUTH-03).
if (!(_item in ["agh_hook_short", "agh_hook_long", "agh_gunhook_short", "agh_gunhook_long", "agh_40mm"]) || { [_origin, _touched, _normal, _arrival] findIf { !(_x call _isVec) } >= 0 } || { vectorMagnitude _arrival <= 0.1 }) exitWith {
    diag_log text format ["AGH|refused|agh_fnc_srvLanding|%1", _sender];
};

[_unit, _item, {
    params ["_unit", "_item", "_origin", "_touched", "_normal", "_arrival", "_object", "_at", "_source", "_moving"];
    [_unit, ([_item] call agh_fnc_hookItem) select 0, _origin, _touched, _normal, _arrival, _at, _object, _source, _moving] call agh_fnc_layDecide;
}, [_unit, _item, _origin, _touched, _normal, _arrival, _object], "agh_fnc_srvLanding"] call agh_fnc_claimShot;
