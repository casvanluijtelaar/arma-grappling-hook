// @check PERF-05 With 20 ropes up, the grapple gun's among them, and two players climbing, the server's and each client's average frame rate stay within 15 % of the same mission without ropes
// @tags backend backend-m06 backend-perf PERF-05 PERF-01 PERF-02 US-065
// @setups dedicated-two-cba dedicated-two-cba-ace
// @timeout 600

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// PERF-05, US-065 criterion 1, with PERF-01 (docs/multiplayer.md, "What ropes cost"). The scene is three stacks of
// containers side by side, 18.5 m high. The same mission is read three times, each over the same window on the
// server, p1 and p2 at once: with no rope, p1 and p2 standing at the foot of the face; with 20 long ropes up, p1's
// and p2's placed ropes and 18 the server puts up along the lips (one of them the grapple gun's, source "gun"), and
// p1 and p2 each climbing up and down their rope between 3 m and 8 m above the ground; and with no rope again. Each
// machine's frame rate with the ropes is held against the mean of its two readings without them: within 15 %
// (PERF-05). The server, p1 and p2 share the machine's threads, so the readings hold the frame rate with ropes against
// the same mission without them on that machine, and the absolute rates say nothing of a server of its own (M06).
// With the 20 ropes up and nobody on them, no machine with a player runs the mod's per-frame handler for held ropes,
// and the server runs no more CBA per-frame handlers than with no rope (PERF-01).

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _p2 = ["p2"] call skd_fnc_player;
private _machines = ["server", "p1", "p2"];
private _window = 30;
{
    [{
        if (!isNil "bk_perfEh") then { removeMissionEventHandler ["EachFrame", bk_perfEh]; bk_perfEh = nil };
        if (!isNull player) then { [player, "none"] call agh_fnc_setClimbInput };
    }, [], _x] call skd_fnc_cleanup;
} forEach ["p1", "p2"];

// The two outer stacks, at the sides of the scene's own, simulation off.
private _x0 = 1000;
private _y0 = 1040;
private _lenX = 0;
["two more stacks stand beside the scene's", {
    private _first = (nearestObjects [[_x0, _y0], ["Land_Cargo20_military_green_F"], 3]) select 0;
    private _bb = boundingBoxReal _first;
    _lenX = ((_bb select 1) select 0) - ((_bb select 0) select 0);
    private _h = ((_bb select 1) select 2) - ((_bb select 0) select 2);
    private _base = getPosASL _first;
    {
        private _off = _x;
        for "_i" from 0 to 6 do {
            private _p = _base vectorAdd [_off * (_lenX + 0.05), 0, _i * _h];
            private _c = ["Land_Cargo20_military_green_F", _p, 0] call skd_fnc_create;
            _c enableSimulationGlobal false;
            _c setPosASL _p;
        };
    } forEach [-1, 1];
    ["a container's length along the lip, m", _lenX] call skd_fnc_evidence;
}] call skd_fnc_step;

// [label] (body): each machine's mean frame rate over the window, read at once on the server, p1 and p2.
private _read = {
    params ["_label"];
    { [_x, { bk_fps0 = [diag_frameNo, diag_tickTime]; true }] call skd_fnc_on } forEach _machines;
    ["server", { diag_tickTime - (_this select 0) >= (_this select 1) }, format ["%1: the window of %2 s", _label, _window], _window + 30, [diag_tickTime, _window]] call skd_fnc_waitUntil;
    private _fps = _machines apply {
        [_x, { (diag_frameNo - (bk_fps0 select 0)) / (diag_tickTime - (bk_fps0 select 1)) }] call skd_fnc_on
    };
    _fps = _fps apply { round (_x * 10) / 10 };
    [format ["%1: frames a second on the server, p1, p2", _label], _fps] call skd_fnc_evidence;
    _fps
};

private _base1 = [];
private _withRopes = [];
private _base2 = [];
private _pfhBase = 0;
["without ropes, p1 and p2 at the foot of the face", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    ["p2", (_scene get "belowA") vectorAdd [4.5, 0, 0], 0] call skd_fnc_place;
    { [_x, { [player] call (call skd_lib_backend_rope get "landed") }, format ["%1 stands", _x], 20] call skd_fnc_waitUntil } forEach ["p1", "p2"];
    _pfhBase = ["server", { count (missionNamespace getVariable ["CBA_common_perFrameHandlerArray", []]) }] call skd_fnc_on;
    _base1 = ["first reading without ropes"] call _read;
}] call skd_fnc_step;

private _ropes = [];
["20 ropes go up: p1's and p2's placed ropes and 18 along the lips, the grapple gun's among them", {
    private _a1 = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
    private _a2 = ["p2", "agh_placed_long", _scene get "onTopB", 180] call (bk_rope get "place");
    _ropes = [_a1, _a2];
    private _more = ["server", {
        params ["_x0", "_lipY", "_topZ", "_lenX"];
        private _out = [];
        {
            private _cx = _x0 + _x * (_lenX + 0.05);
            for "_i" from 0 to 8 do {
                private _gun = _out isEqualTo [];
                _out pushBack ([[_cx - 2.4 + _i * 0.6, _lipY, _topZ], 180, agh_ropeLengthLong, ["agh_placed_long", "agh_gunhook_long"] select _gun, ["placed", "gun"] select _gun] call (call skd_lib_backend_rope get "put"));
            };
        } forEach [-1, 1];
        _out
    }, [_x0, _y0 - 1.24, _scene get "topZ", _lenX]] call skd_fnc_on;
    _ropes append _more;
    [count _ropes, "==", 20, "20 ropes are up"] call skd_fnc_expect;
    ["server", { agh_ropeCount == 20 }, "the server counts 20 ropes", 10] call skd_fnc_waitUntil;
    {
        [_x, { count (agh_rope_list select { !isNull _x }) == 20 }, format ["%1 lists the 20 ropes", _x], 30] call skd_fnc_waitUntil;
    } forEach ["p1", "p2"];
    ["the ropes' sources", ["server", { (_this select 0) apply { _x getVariable ["agh_source", ""] } }, [_ropes]] call skd_fnc_on] call skd_fnc_evidence;
    // PERF-01: nobody is on a rope, so no machine draws a held rope each frame and the server runs no handler more.
    {
        [_x, { agh_rope_drawEh }, "==", -1, format ["%1 runs no per-frame handler for the 20 ropes nobody is on", _x], 10] call skd_fnc_expectOn;
    } forEach ["p1", "p2"];
    ["server", { count (missionNamespace getVariable ["CBA_common_perFrameHandlerArray", []]) }, "<=", _pfhBase, "the server runs no more per-frame handlers than without ropes", 10] call skd_fnc_expectOn;
}] call skd_fnc_step;

["with the 20 ropes up, p1 and p2 climb up and down their ropes", {
    {
        _x params ["_m", "_a", "_at"];
        [_m, _at, 0] call skd_fnc_place;
        private _on = [_m, {
            params ["_a"];
            [player, _a] call (call skd_lib_backend_swing get "getOn")
        }, [_a], 30] call skd_fnc_on;
        [_on, "==", true, format ["%1 is on its rope", _m]] call skd_fnc_expect;
    } forEach [["p1", _ropes select 0, _scene get "belowA"], ["p2", _ropes select 1, (_scene get "belowA") vectorAdd [4.5, 0, 0]]];
    // Each climber turns between climbing up and down by its height above the ground, each frame, and keeps its stamina.
    {
        [_x, {
            params ["_ground"];
            bk_perfGround = _ground;
            // The input is given once at each turn, as a player presses a key once and holds it.
            bk_perfDir = "up";
            bk_perfEh = addMissionEventHandler ["EachFrame", {
                if (isNil "agh_climb_hold") exitWith {};
                private _h = ((getPosASL player) select 2) - bk_perfGround;
                if (_h < 3 && { bk_perfDir isNotEqualTo "up" }) then { bk_perfDir = "up"; [player, "up"] call agh_fnc_setClimbInput };
                if (_h > 8 && { bk_perfDir isNotEqualTo "down" }) then { bk_perfDir = "down"; [player, "down"] call agh_fnc_setClimbInput };
                if (getStamina player < 30) then { player setStamina 60 };
            }];
            [player, "up"] call agh_fnc_setClimbInput;
            true
        }, [_scene get "ground"]] call skd_fnc_on;
    } forEach ["p1", "p2"];
    { [_x, { ((getPosASL player) select 2) - (_this select 0) > 3 }, format ["%1 climbs", _x], 30, [_scene get "ground"]] call skd_fnc_waitUntil } forEach ["p1", "p2"];
    _withRopes = ["the reading with 20 ropes and two climbers"] call _read;
    private _states = ["p1", "p2"] apply { [_x, { [player getVariable ["agh_climbState", "OFF"], ((getPosASL player) select 2) - (_this select 0), agh_rope_drawEh >= 0] }, [_scene get "ground"]] call skd_fnc_on };
    ["p1 and p2 after the window: state, height above the ground, drawing the other's held rope", _states] call skd_fnc_evidence;
    { [(_x select 0), "!=", "OFF", "each climber is still on its rope"] call skd_fnc_expect } forEach _states;
}] call skd_fnc_step;

["the climbers let go and the ropes come down, and the mission without ropes is read again", {
    {
        [_x, {
            if (!isNil "bk_perfEh") then { removeMissionEventHandler ["EachFrame", bk_perfEh]; bk_perfEh = nil };
            [player, "none"] call agh_fnc_setClimbInput;
            player call (call skd_lib_backend_rope get "keepAlive");
            [player] call agh_fnc_letGo;
            true
        }] call skd_fnc_on;
    } forEach ["p1", "p2"];
    { [_x, { [player] call (call skd_lib_backend_rope get "landed") }, format ["%1 stands", _x], 20] call skd_fnc_waitUntil } forEach ["p1", "p2"];
    { [_x, { player call (call skd_lib_backend_rope get "stopKeepAlive"); player call (call skd_lib_backend_rope get "heal") }] call skd_fnc_on } forEach ["p1", "p2"];
    ["server", {
        { [_x, "retrieved"] call agh_fnc_ropeRemove } forEach (allMissionObjects "agh_anchor");
        true
    }] call skd_fnc_on;
    ["server", { agh_ropeCount == 0 }, "the server counts no rope", 10] call skd_fnc_waitUntil;
    { [_x, { (agh_rope_list select { !isNull _x }) isEqualTo [] }, format ["%1 lists no rope", _x], 20] call skd_fnc_waitUntil } forEach ["p1", "p2"];
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    ["p2", (_scene get "belowA") vectorAdd [4.5, 0, 0], 0] call skd_fnc_place;
    _base2 = ["second reading without ropes"] call _read;
}] call skd_fnc_step;

["each machine's frame rate with the ropes is within 15 % of the same mission without them", {
    {
        private _base = ((_base1 select _forEachIndex) + (_base2 select _forEachIndex)) / 2;
        private _with = _withRopes select _forEachIndex;
        private _ratio = round ((_with / (_base max 0.1)) * 1000) / 1000;
        [format ["%1: frames a second without ropes (mean of two), with, ratio", _x], [_base, _with, _ratio]] call skd_fnc_evidence;
        [_ratio, ">=", 0.85, format ["%1's frame rate with 20 ropes and two climbers is within 15 percent of the mission without ropes (PERF-05)", _x]] call skd_fnc_expect;
    } forEach _machines;
}] call skd_fnc_step;
