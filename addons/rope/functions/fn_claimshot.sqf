// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// [unit, itemClass, code, args, functionName] call agh_fnc_claimShot, on the server: ties a report of a thrown or
// fired hook to the throw or shot it belongs to (AUTH-03): the oldest throw or
// shot of that item by that unit in the last 60 s that no report has answered yet
// (spec/04-functional-requirements.md, section 1). The report answers it, so it is decided once: the code runs
// with args plus where the server had the unit at that throw or shot, its source, "thrown", "gun" or "40mm", and how fast it had
// the unit moving then. A report with no such throw waits up to
// 2 s for it, in case the throw's own message is still on its way, and is then dropped and logged once,
// AGH|refused|<functionName>|<sender>: a forged or repeated report leaves nothing.
#include "..\script_component.hpp"

params ["_unit", "_item", "_code", "_args", "_fn"];

// [unit, item] call _claim: takes the oldest unanswered throw of the item by the unit in the last 60 s off the
// unit's list, and returns [where the server had the thrower then, source, its speed then], or [] when there is none.
private _claim = {
    params ["_unit", "_item"];
    private _seen = (_unit getVariable ["agh_throw_seen", []]) select { time - (_x select 0) < 60 };
    private _i = _seen findIf { (_x select 2) == _item };
    private _pos = [];
    if (_i >= 0) then { private _e = _seen deleteAt _i; _pos = [_e select 1, _e param [3, "thrown"], _e param [4, 0]] };
    _unit setVariable ["agh_throw_seen", _seen];
    _pos
};

private _sender = [remoteExecutedOwner, "local"] select !isRemoteExecuted;
private _at = [_unit, _item] call _claim;
if (_at isNotEqualTo []) exitWith { (_args + _at) call _code };
private _box = [[]];
[
    {
        params ["_unit", "_item", "", "", "_claim", "_box"];
        private _p = [_unit, _item] call _claim;
        _box set [0, _p];
        _p isNotEqualTo []
    },
    { params ["", "", "_code", "_args", "", "_box"]; (_args + (_box select 0)) call _code },
    [_unit, _item, _code, _args, _claim, _box, _fn, _sender], 2,
    { diag_log text format ["AGH|refused|%1|%2", _this select 6, _this select 7] }
] call CBA_fnc_waitUntilAndExecute;
