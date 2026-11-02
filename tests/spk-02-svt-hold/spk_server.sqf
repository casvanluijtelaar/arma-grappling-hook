// SPDX-License-Identifier: GPL-2.0-or-later
// SPK-02, the server's part: builds the wall and the ledge, asks the climber's machine for each step,
// has the watchers sample, and judges each part of the pass condition. See README.md.
// Every wait has a ceiling. The verdict is logged as AGHT_SPK|verdict and passed to aght_done.sqf.

private _run = call compile preprocessFileLineNumbers "aght_run.sqf";
private _manual = _run get "manual";
private _mp = isMultiplayer;
private _quick = getMissionConfigValue ["spkQuick", 0] == 1;
SPK_reports = createHashMap;
SPK_verdicts = [];

private _waitFor = {
    params ["_cond", "_ceiling"];
    private _t = diag_tickTime;
    waitUntil { sleep 0.5; (call _cond) || { diag_tickTime - _t > _ceiling } };
    call _cond
};
private _names = { if (!isMultiplayer) exitWith { [name player] }; (allPlayers select { !(_x isKindOf "HeadlessClient_F") }) apply { name _x } };
private _first = if (_mp && !_manual) then { ["p1", "p2"] } else { ["p1"] };
if !([{ (_first findIf { !(_x in (call _names)) }) < 0 }, 240] call _waitFor) exitWith {
    diag_log format ["AGHT_SPK|verdict|FAIL|%1 did not join", _first];
    [false] call compile preprocessFileLineNumbers "aght_done.sqf";
};
sleep 3;
private _byName = { params ["_n"]; if (!isMultiplayer) exitWith { [objNull, player] select (_n == name player) }; private _i = allPlayers findIf { name _x == _n }; if (_i < 0) then { objNull } else { allPlayers # _i } };
private _climber = ["p1"] call _byName;

// The wall: a cargo tower 30 m north of the players, its south face toward them. The rope's line runs
// up that face 0.35 m out from it. A sandbag ledge juts from the face across the line, its top 4 m up.
private _tower = createVehicle ["Land_Cargo_Tower_V1_F", [1010, 1030, 0], [], 0, "CAN_COLLIDE"];
_tower setDir 0;
_tower setPosATL [1010, 1030, 0];
sleep 1;
(boundingBoxReal _tower) params ["_min", "_max"];
private _bottom = AGLToASL (_tower modelToWorld [0, (_min # 1) - 0.35, 0]);
_bottom set [2, getTerrainHeightASL _bottom];
private _ledgeClass = "Land_BagFence_Long_F";
private _ledge = createVehicle [_ledgeClass, [0, 0, 0], [], 0, "CAN_COLLIDE"];
(boundingBoxReal _ledge) params ["_lmin", "_lmax"];
private _ledgeTop = 4;
_ledge setDir 0;
// Its back against the face, its top at _ledgeTop above the line's bottom.
_ledge setPosASL (_bottom vectorAdd [0, 0.35 - ((_lmax # 1) - (_lmin # 1)) / 2, _ledgeTop - (_lmax # 2)]);
// The model origin need not be where setPosASL puts it: move it by what its top is off.
private _topNow = (_ledge modelToWorldWorld [0, 0, _lmax # 2]) # 2;
_ledge setPosASL ((getPosASL _ledge) vectorAdd [0, 0, (_bottom # 2) + _ledgeTop - _topNow]);
private _lb = boundingBoxReal _ledge;
diag_log format ["AGHT_SPK|scene|server|bottom=%1|towerMinY=%2|ledge=%3|ledgeBox=%4|ledgeTopASL=%5|ledgeFrontY=%6|lineY=%7|version=%8",
    _bottom call SPK_fnc_rv, _min # 1, _ledgeClass, _lb, ((_ledge modelToWorldWorld [0, 0, (_lb # 1) # 2]) # 2) call SPK_fnc_r,
    ((_ledge modelToWorldWorld [0, (_lb # 0) # 1, 0]) # 1) call SPK_fnc_r, _bottom # 1, productVersion];
// What a ray finds on the line: down it from 9 m, and from the line to the face at 3.9 m, through the ledge.
{
    _x params ["_k", "_a", "_b"];
    diag_log format ["AGHT_SPK|ray|server|%1|%2", _k, (lineIntersectsSurfaces [_a, _b, objNull, objNull, true, 5, "GEOM", "FIRE"]) apply { [typeOf (_x # 2), ((_x # 0 # 2) - (_bottom # 2)) call SPK_fnc_r, ((_x # 0) distance _a) call SPK_fnc_r] }];
} forEach [["down", _bottom vectorAdd [0, 0, 9], _bottom vectorAdd [0, 0, 0.05]], ["toFace", _bottom vectorAdd [0, 0, 3.9], _bottom vectorAdd [0, 1, 3.9]], ["down-line2", _bottom vectorAdd [3, 0, 9], _bottom vectorAdd [3, 0, 0.05]]];
SPK_scene = [_bottom, 0];
publicVariable "SPK_scene";

if (_manual) exitWith {
    diag_log "AGHT_SPK|manual|the scene is up";
    [true] call compile preprocessFileLineNumbers "aght_done.sqf";
};

// [label, step, args, ceiling] call _step: asks the climber's machine for a step and waits for its report.
private _step = {
    params ["_label", "_s", ["_args", []], ["_ceiling", 60]];
    [_label, _s, _args] remoteExec ["SPK_fnc_step", _climber];
    private _t = diag_tickTime;
    waitUntil { sleep 0.2; "p1" in (SPK_reports getOrDefault [_label, createHashMap]) || { diag_tickTime - _t > _ceiling } };
    (SPK_reports getOrDefault [_label, createHashMap]) getOrDefault ["p1", []]
};
private _judge = {
    params ["_item", "_ok", "_readings"];
    SPK_verdicts pushBack [_item, _ok];
    diag_log format ["AGHT_SPK|pass|%1|%2|%3", _item, ["FAIL", "PASS"] select _ok, _readings];
};
private _at = { params ["_z"]; _bottom vectorAdd [0, 0, _z] };
// A second line 3 m along the face, clear of the ledge, for the falls.
private _bottom2 = _bottom vectorAdd [3, 0, 0];
private _at2 = { params ["_z"]; _bottom2 vectorAdd [0, 0, _z] };
private _watchers = { (call _names) - ["p1"] };

// Put the climber at the line's bottom, the watcher 15 m south of it.
["place", "place", [_bottom, 0]] call _step;
private _p2 = ["p2"] call _byName;
if (!isNull _p2) then { [[_bottom vectorAdd [0, -15, 0]], { params ["_p"]; player setPosASL _p; player setDir 0 }] remoteExec ["call", _p2] };

// 1. Held at 10 m for 60 s, the height stays within 0.05 m. The late client joins meanwhile.
private _r = ["to10", "move", [[10] call _at, 1, "up"]] call _step;
if (_mp) then { diag_log "AGHT_TEST|START|p3" };
private _holdSecs = [60, 10] select _quick;
_r = ["hold10", "hold", [_holdSecs], _holdSecs + 20] call _step;
["hold-10m-60s", (_r param [1, 1]) <= 0.05 && { _r param [7, false] } && { !_quick }, _r] call _judge;

if (_mp) then {
    private _in = [{ "p3" in (call _names) }, 180] call _waitFor;
    ["late-joiner-in", _in, call _names] call _judge;
    sleep 5;
};

// 2. Sliding at 3 m/s reaches its target, past the ledge from above.
_r = ["slide", "move", [[1] call _at, 3, "hold", 20]] call _step;
private _expect = 9 / 3;
["slide-3ms", (_r param [0, false]) && { ((_r # 2) distance ([1] call _at)) <= 0.05 } && { abs ((_r # 1) - _expect) <= 0.5 }, _r + ["expected", _expect]] call _judge;
["ledge-slide-held", (_r param [0, false]) && { (_r # 3) <= 0.25 }, ["maxEngineDev", _r # 3, "framesTouching", _r # 4]] call _judge;

// 3. Climbing at 0.3 m/s reaches its target, past the ledge from below, while every watcher samples.
[_climber] remoteExec ["SPK_fnc_watchStart", 0];
sleep 1;
_r = ["climb", "move", [[9] call _at, 0.3, "up", 45], 50] call _step;
sleep 1;
["climb"] remoteExec ["SPK_fnc_watchStop", 0];
_expect = 8 / 0.3;
["climb-03ms", (_r param [0, false]) && { ((_r # 2) distance ([9] call _at)) <= 0.05 } && { abs ((_r # 1) - _expect) <= 1 }, _r + ["expected", _expect call SPK_fnc_r]] call _judge;
["ledge-climb-held", (_r param [0, false]) && { (_r # 3) <= 0.25 }, ["maxEngineDev", _r # 3, "framesTouching", _r # 4]] call _judge;
if (_mp) then {
    private _w = call _watchers;
    private _t = diag_tickTime;
    waitUntil { sleep 0.2; (_w findIf { !(_x in (SPK_reports getOrDefault ["climb", createHashMap])) }) < 0 || { diag_tickTime - _t > 10 } };
    private _got = SPK_reports getOrDefault ["climb", createHashMap];
    {
        private _d = _got getOrDefault [_x, []];
        private _back = _d param [7, 1e9];
        [format ["watcher-%1-no-step-back", _x], _back <= 0.1 && { (_d param [1, 0]) > 100 }, _d] call _judge;
    } forEach (["p2", "p3"] select { _x in _w });
};

// 4. Hit without falling unconscious, the player stays held.
_r = ["hit", "hit", [], 20] call _step;
["hit-stays-held", (_r param [3, 0]) > 0 && { _r param [9, false] } && { (_r param [11, ""]) in ["HEALTHY", "INJURED"] } && { _r param [13, false] } && { (_r param [15, 1]) <= 0.05 }, _r] call _judge;
["heal1", "heal"] call _step;

// 5. Let go at 8 m: the leg damage is within 0.05 of 0.63.
["placeB", "place", [_bottom2, 0]] call _step;
["to8", "move", [[8] call _at2, 1, "up"]] call _step;
sleep 2;
_r = ["letgo", "letgo", [], 25] call _step;
["letgo-8m-legs", abs ((_r param [5, 9]) - 0.63) <= 0.05 && { _r param [9, false] }, _r] call _judge;

// 6. Released while unconscious, the body falls whole on every machine; once awake the player is free.
["place2", "place", [_bottom2, 0]] call _step;
["heal2", "heal"] call _step;
["to6", "move", [[6] call _at2, 1, "up"]] call _step;
["hold6", "hold", [2]] call _step;
["held", _climber] remoteExec ["SPK_fnc_bodyReport", 0];
_r = ["down", "down", [], 10] call _step;
["released-when-down", _r param [1, false], _r] call _judge;
sleep 6;
["fallen-6s", _climber] remoteExec ["SPK_fnc_bodyReport", 0];
sleep 4;
["fallen-10s", _climber] remoteExec ["SPK_fnc_bodyReport", 0];
sleep 3;
private _ref = (SPK_reports getOrDefault ["fallen-10s", createHashMap]) getOrDefault ["p1", []];
{
    private _who = _x;
    private _b = (SPK_reports getOrDefault ["fallen-10s", createHashMap]) getOrDefault [_who, []];
    // Whole and on the ground: the highest body point under 1 m above the ground, the points within 2.2 m
    // of each other, and the unit within 1 m of where its own machine has it.
    private _ok = _b isNotEqualTo [] && { (_b # 4) >= 3 } && { (_b # 5) <= 2.2 } && { (_b # 6) <= 1 } && { _ref isNotEqualTo [] } && { ((_b # 0) distance (_ref # 0)) <= 1 };
    [format ["fallen-whole-%1", _who], _ok, _b + ["offOwn", if (_ref isEqualTo [] || { _b isEqualTo [] }) then { -1 } else { ((_b # 0) distance (_ref # 0)) call SPK_fnc_r }]] call _judge;
} forEach (["p1", "p2", "p3"] select { _x in (call _names) });
_r = ["wake", "wake", [], 50] call _step;
["woke-free", (_r param [1, ""]) in ["HEALTHY", "INJURED"] && { !(_r param [9, true]) } && { (_r param [5, 9]) <= 0.3 } && { (_r param [7, "x"]) == "<NULL-object>" }, _r] call _judge;

private _ok = (SPK_verdicts findIf { !(_x # 1) }) < 0;
diag_log format ["AGHT_SPK|verdict|%1|setup=%2|passed=%3|failed=%4", ["FAIL", "PASS"] select _ok, _run get "setup",
    (SPK_verdicts select { _x # 1 }) apply { _x # 0 }, (SPK_verdicts select { !(_x # 1) }) apply { _x # 0 }];
[_ok] call compile preprocessFileLineNumbers "aght_done.sqf";
