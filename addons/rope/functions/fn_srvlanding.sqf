// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, itemClass, originASL, touchedASL, surfaceNormal, touchedObject, arrival] remoteExecCall ["agh_fnc_srvLanding", 2]:
// the server decides a thrown hook's landing, catch or miss (PR-04). The report is evidence the server checks
// (AUTH-03): a malformed one is dropped and logged once, with no decision. Then, in PR-04's order:
//   1. The item is switched on. Every item is on until M08 (plan/implementation-plan.md, section 5).
//   2. The origin is within the report tolerance, 5 m, of where the server has the unit, now or when the
//      server saw it throw a hook in the last 60 s; the touched point is within the rope's length of the
//      origin. Reason: outOfReach.
//   3. The server's own edge check at the touched point finds an edge (agh_fnc_findEdge), and its lip is within
//      the rope's length of the origin (ROPE-03, part 4). Reasons: noEdge; outOfReach for a lip beyond reach.
//   4. The rope count is below the limit. There is no limit until M08.
// A catch puts the rope up from the lip (agh_fnc_ropeCreate) and plays agh_snd_catch at the anchor; a miss plays
// agh_snd_miss at the touched point and leaves the hook there in a holder that falls (agh_fnc_missedHook).
// Either raises agh_decided on the server: [unit, itemClass, "catch" | "miss", reason], reason "" on a catch.
#include "..\script_component.hpp"

if (!isServer) exitWith {};
// The hook's velocity at contact, its arrival, is optional: a report without it is re-found along the normal.
private _req = +_this;
if (_req isEqualType [] && { count _req == 6 }) then { _req pushBack [] };
if !(["agh_fnc_srvLanding", _req, [objNull, "", [], [], [], objNull, []]] call agh_fnc_requestOk) exitWith {};
_req params ["_unit", "_item", "_origin", "_touched", "_normal", "_object", "_arrival"];

private _isVec = { _this isEqualTypeArray [0, 0, 0] && { (_this findIf { !finite _x }) == -1 } };
if (!(_item in ["agh_hook_short", "agh_hook_long"]) || { !(_origin call _isVec) } || { !(_touched call _isVec) } || { !(_normal call _isVec) }) exitWith {
    diag_log text format ["AGH|refused|agh_fnc_srvLanding|%1", [remoteExecutedOwner, "local"] select !isRemoteExecuted];
};

private _version = getText (configFile >> "CfgMagazines" >> _item >> "agh_version");
private _length = [agh_ropeLengthShort, agh_ropeLengthLong] select (_version == "long");

private _decision = call {
    // 2. Reach: the origin where the server has the thrower, the touched point within the rope's length.
    private _seen = ((_unit getVariable ["agh_throw_seen", []]) select { time - (_x select 0) < 60 }) apply { _x select 1 };
    _seen pushBack (getPosASL _unit);
    if ((_seen findIf { (_x distance _origin) <= 5 }) < 0) exitWith { ["miss", "outOfReach"] };
    if ((_touched distance _origin) > _length) exitWith { ["miss", "outOfReach"] };
    // 3. The server's own edge check, finding the touched surface again along the hook's arrival, else into the
    // reported normal.
    if !(_arrival call _isVec && { vectorMagnitude _arrival > 0.1 }) then {
        _arrival = if (vectorMagnitude _normal > 0.5) then { _normal vectorMultiply -1 } else { _touched vectorDiff _origin };
    };
    ([_touched, _arrival, _origin, _unit] call agh_fnc_findEdge) params ["_found", "", "_lip", "_facing"];
    if (!_found) exitWith { ["miss", "noEdge"] };
    if ((_lip distance _origin) > _length) exitWith { ["miss", "outOfReach"] };
    ["catch", "", _lip, _facing]
};

_decision params ["_outcome", "_reason", "_lip", "_facing"];
if (_outcome == "catch") then {
    private _anchor = [_lip, _facing, _length, _item, "thrown"] call agh_fnc_ropeCreate;
    ["agh_snd_catch", getPosASL _anchor] call agh_fnc_playSound;
} else {
    [_item, _touched, _normal] call agh_fnc_missedHook;
    ["agh_snd_miss", _touched] call agh_fnc_playSound;
};
["agh_decided", [_unit, _item, _outcome, _reason]] call CBA_fnc_localEvent;
