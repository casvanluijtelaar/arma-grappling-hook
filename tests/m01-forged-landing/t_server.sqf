// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The M01 forged-landing test, driven by the server. See README.md.
private _done = { params ["_ok"]; diag_log text format ["AGH_T|verdict|%1", ["FAIL", "PASS"] select _ok]; [_ok] call compile preprocessFileLineNumbers "agh_done.sqf" };
private _on = {
    params ["_u", "_label", "_args", "_code", ["_ceiling", 30]];
    private _res = [_u, [name _u], _label, _args, _code, _ceiling] call T_fnc_ask;
    _res getOrDefault [name _u, "noReport"]
};

private _t = diag_tickTime;
waitUntil { uiSleep 0.5; (!isNil "p1" && { isPlayer p1 }) || { diag_tickTime - _t > 180 } };
private _p = p1;
if !(["player-in", isPlayer _p, name _p] call T_fnc_check) exitWith { [false] call _done };
[_p, "ready", [], { waitUntil { uiSleep 0.1; !isNull player && { alive player } && { !isNil "agh_rope_list" } }; true }, 60] call _on;

// A stack of two containers, its top an edge a hook catches on (tests/m01-thrown-hook).
private _z0 = getTerrainHeightASL [1000, 1000];
private _base = [];
private _top = 0;
for "_i" from 0 to 1 do {
    private _c = createVehicle ["Land_Cargo20_military_green_F", [1000, 1040, 0], [], 0, "CAN_COLLIDE"];
    _c enableSimulationGlobal false;
    _c setDir 0;
    if (_i == 0) then { _base = getPosASL _c; _top = ((boundingBoxReal _c) select 1 select 2) - ((boundingBoxReal _c) select 0 select 2) };
    _c setPosASL (_base vectorAdd [0, 0, _i * _top]);
};
sleep 1;
private _sTop = (([[998, 1040], _z0 + 20] call T_fnc_topAt) param [2, -1]);
[_p, "put", [_p, [1000, 1030, _z0], 180], { _this call T_fnc_put }] call _on;
private _hand = (getPosASL _p) vectorAdd [0, 0, 1.5];

// [label, code on the thrower's machine, decisions, holders, anchors, items] call _case: runs the step, waits
// 4 s past the 2 s a report may wait for its throw, and judges what the server made of it.
private _case = {
    params ["_label", "_args", "_code", "_wantDec", "_wantHolders", "_wantAnchors", ["_wantItems", []]];
    private _n = count T_decided;
    private _h0 = allMissionObjects "agh_hook_holder";
    private _a0 = allMissionObjects "agh_anchor";
    private _r = [_p, _label, _args, _code, 40] call _on;
    sleep 4;
    private _dec = T_decided select [_n];
    private _newH = (allMissionObjects "agh_hook_holder") - _h0;
    private _newA = (allMissionObjects "agh_anchor") - _a0;
    private _items = [];
    { _items append (magazineCargo _x) } forEach _newH;
    [format ["US-061-4-%1", _label], (_r param [0, true]) isEqualTo true && { count _dec == _wantDec } && { count _newH == _wantHolders } && { count _newA == _wantAnchors } && { _wantItems isEqualTo [] || { _items isEqualTo _wantItems } },
        ["decided", _dec apply { [_x select 1, _x select 2, _x select 3] }, "holders", count _newH, "items", _items, "anchors", count _newA, "thrown", _r param [0, "-"]]] call T_fnc_check;
    _r
};

// 1. Reports for a throw that never was: a miss on open ground, and a catch on the stack's top.
["no-throw-miss", [_p, _hand, (getPosASL _p) vectorAdd [0, -8, 0]], {
    params ["_u", "_o", "_g"];
    [_u, "agh_hook_short", _o, _g, [0, 0, 1], objNull, [0, 0, -5]] remoteExecCall ["agh_fnc_srvLanding", 2];
    true
}, 0, 0, 0] call _case;
["no-throw-catch", [_p, _hand, [998, 1039.85, _sTop]], {
    params ["_u", "_o", "_g"];
    [_u, "agh_hook_short", _o, _g, [0, 0, 1], objNull, [0, 4, -4]] remoteExecCall ["agh_fnc_srvLanding", 2];
    true
}, 0, 0, 0] call _case;

// 2. A real throw onto open ground, decided once; then its own report sent again, twice.
private _real = ["real-throw", [_p, "agh_hook_short"], { _this call T_fnc_throwForge }, 1, 1, 0, ["agh_hook_short"]] call _case;
private _report = _real param [1, []];
["report-captured", count _report == 7, _report] call T_fnc_check;
["repeat", [_report], {
    params ["_rep"];
    _rep remoteExecCall ["agh_fnc_srvLanding", 2];
    _rep remoteExecCall ["agh_fnc_srvLanding", 2];
    true
}, 0, 0, 0] call _case;

// 3. US-061 1: a forged report for a real throw, sent while the hook flies, claiming a landing beyond the
// rope's reach: it answers the throw as a miss, and the hook's own report then counts for nothing.
["in-flight-beyond-reach", [_p, "agh_hook_short", ["agh_hook_short", _hand vectorAdd [0, -25, -1.5]]], { _this call T_fnc_throwForge }, 1, 1, 0, ["agh_hook_short"]] call _case;
private _beyond = (T_decided param [count T_decided - 1, []]);
["US-061-1-for-a-real-throw", (_beyond param [2, ""]) == "miss" && { (_beyond param [3, ""]) == "outOfReach" }, _beyond apply { if (_x isEqualType objNull) then { name _x } else { _x } }] call T_fnc_check;

// US-061 2 and 3: forged reports for real throws with an origin 6 m from the thrower, and with a touched point on a
// face that has no edge: no rope goes up, and the throw is answered as a miss.
["in-flight-origin-6m", [_p, "agh_hook_short", ["agh_hook_short", [998, 1039.85, _sTop], [6, 0, 0]]], { _this call T_fnc_throwForge }, 1, 1, 0, ["agh_hook_short"]] call _case;
["US-061-2-for-a-real-throw", ((T_decided param [count T_decided - 1, []]) param [3, ""]) == "outOfReach", (T_decided param [count T_decided - 1, []]) param [3, ""]] call T_fnc_check;
["in-flight-no-edge", [_p, "agh_hook_short", ["agh_hook_short", [999, 1038.76, _z0 + 2]]], { _this call T_fnc_throwForge }, 1, 1, 0, ["agh_hook_short"]] call _case;
["US-061-3-for-a-real-throw", ((T_decided param [count T_decided - 1, []]) param [3, ""]) == "noEdge", (T_decided param [count T_decided - 1, []]) param [3, ""]] call T_fnc_check;

// 4. A forged report naming the long hook for a throw of the short one: the long one was never thrown.
["wrong-item", [_p, "agh_hook_short", ["agh_hook_long", _hand vectorAdd [0, -8, -1.5]]], { _this call T_fnc_throwForge }, 1, 1, 0, ["agh_hook_short"]] call _case;

[T_allOk] call _done;
