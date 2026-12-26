// @check CLB-10 A climber stays on the rope while the server stalls and their own game holds frames, which delays every request and answer
// @tags backend backend-m06 backend-climb CLB-10 US-048 MP-05
// @setups dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// CLB-10, US-048 criterion 2 (docs/multiplayer.md, "A climber through lag"). p1 gets on the long rope A from the foot
// of the stack's face and climbs to 10 m of rope above its hip. Then, for each case, p1 climbs up 3 m and down 3 m
// while: the server holds one frame 0.3 s in every second, so every report p1 sends and every answer and update it
// waits on arrives up to 0.3 s late and in bursts, the server's frame rate dropping to a few frames for those
// moments; p1's own game holds one frame 0.3 s in every second; and both at once. In every frame of every case,
// read on p1, p1 is on the rope (agh_climbState not OFF), and the server holds p1 as the rope's holder throughout
// (agh_holder, agh_onRope). The health watch ends a check under 10 frames a second over its window, so a stall
// is held to 0.3 s in each second.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
// Every stall ends with the check.
{
    [{
        if (!isNil "bk_stallEh") then { removeMissionEventHandler ["EachFrame", bk_stallEh]; bk_stallEh = nil };
        if (!isNil "bk_offEh") then { removeMissionEventHandler ["EachFrame", bk_offEh]; bk_offEh = nil };
    }, [], _x] call skd_fnc_cleanup;
} forEach ["server", "p1"];

// [] on a machine: from now on holds one frame 0.3 s in every second, until stallStop.
private _stallStart = {
    bk_stallNext = diag_tickTime + 1;
    bk_stallN = 0;
    bk_stallEh = addMissionEventHandler ["EachFrame", {
        if (diag_tickTime < bk_stallNext) exitWith {};
        private _t = diag_tickTime;
        for "_i" from 1 to 1e9 do { if (diag_tickTime - _t >= 0.3) exitWith {} };
        bk_stallN = bk_stallN + 1;
        bk_stallNext = diag_tickTime + 0.7;
    }];
    true
};
private _stallStop = {
    if (!isNil "bk_stallEh") then { removeMissionEventHandler ["EachFrame", bk_stallEh]; bk_stallEh = nil };
    missionNamespace getVariable ["bk_stallN", 0]
};

["p1 gets on from the foot of the face and hangs with 10 m of rope above its hip", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _len = ["p1", {
        params ["_u", "_a"];
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { -1 };
        [_u, 10] call (_s get "toLen")
    }, [_p1, _a], 60] call skd_fnc_on;
    [_len, "~=", [10, 0.1], "p1 hangs with 10 m of rope above its hip"] call skd_fnc_expect;
}] call skd_fnc_step;

{
    _x params ["_name", "_stalls"];
    [format ["%1: p1 climbs up 3 m and down 3 m and stays on the rope in every frame", _name], {
        { [_x, _stallStart] call skd_fnc_on } forEach _stalls;
        private _r = ["p1", {
            params ["_u"];
            private _climb = call skd_lib_backend_rope get "climb";
            bk_offFrames = 0;
            bk_frames = 0;
            bk_offEh = addMissionEventHandler ["EachFrame", {
                bk_frames = bk_frames + 1;
                if ((player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" || { isNull (player getVariable ["agh_onRope", objNull]) }) then { bk_offFrames = bk_offFrames + 1 };
            }];
            _u setStamina 60;
            private _up = [_u, "up", 3, 30] call _climb;
            _u setStamina 60;
            private _down = [_u, "down", 3, 30] call _climb;
            removeMissionEventHandler ["EachFrame", bk_offEh];
            bk_offEh = nil;
            [_up, _down, bk_frames, bk_offFrames, _u getVariable ["agh_climbState", "OFF"]]
        }, [_p1], 120] call skd_fnc_on;
        private _held = ["server", { ((_this select 0) getVariable ["agh_holder", objNull]) isEqualTo (_this select 1) && { ((_this select 1) getVariable ["agh_onRope", objNull]) isEqualTo (_this select 0) } }, [_a, _p1]] call skd_fnc_on;
        private _n = _stalls apply { [_x, [_x, _stallStop] call skd_fnc_on] };
        ["up [state, s, m], down [state, s, m], p1's frames, frames off the rope, p1's state after; the server holds p1; stalls per machine", [_r, _held, _n]] call skd_fnc_evidence;
        _r params ["_up", "_down", "_frames", "_off", "_after"];
        { [_x select 1, ">=", 3, format ["%1 held a frame 0.3 s at least three times", _x select 0]] call skd_fnc_expect } forEach _n;
        [_up select 2, ">=", 2.9, "p1 climbed up 3 m"] call skd_fnc_expect;
        [_down select 2, ">=", 2.9, "p1 climbed down 3 m"] call skd_fnc_expect;
        [_off, "==", 0, "p1 is on the rope in every frame"] call skd_fnc_expect;
        [_after, "!=", "OFF", "p1 is on the rope after the climb"] call skd_fnc_expect;
        [_held, "==", true, "the server holds p1 on the rope"] call skd_fnc_expect;
    }] call skd_fnc_step;
} forEach [["the server stalls", ["server"]], ["p1's game holds frames", ["p1"]], ["both", ["server", "p1"]]];

["p1 lets go and retrieves the rope", {
    ["p1", { _this call (call skd_lib_backend_rope get "keepAlive"); [player] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
    ["p1", { _this call (call skd_lib_backend_rope get "stopKeepAlive"); _this call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
