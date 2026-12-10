// @check US-074 When a swinging climber's game holds one frame half a second, the server and the headless client draw the swing with no jump
// @tags backend backend-m04 backend-climb US-074 MP-06 M02-007
// @setups dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 180

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// US-074 3, MP-06, finding M02-007 (docs/climbing.md, "The swing"). p1 gets on the long rope A from the foot of
// the stack's face, climbs to 6 m of rope above its hands and comes to rest. The server and the headless client
// record, each frame, where they draw p1's unit. p1 pushes off, and 0.4 s later one frame on p1's machine is
// held 0.54 s. On each watcher, from the push off until p1 is back at the face, no frame's step differs from
// the one before by more than 0.1 m (SPK-08's "without jumps"), and on p1's own machine p1 moved no more than
// 0.05 s of its swing in the held frame (US-074 1).

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
{ [{ call (call skd_lib_backend_rope get "watchStop") }, [], _x] call skd_fnc_cleanup } forEach ["server", "hc1"];

// [record] call _jump: the largest change of a frame's step, from one frame to the next, in the record.
private _jump = {
    params ["_log"];
    private _most = 0;
    for "_i" from 2 to (count _log - 1) do {
        private _s1 = ((_log select (_i - 1)) select 1) vectorDiff ((_log select (_i - 2)) select 1);
        private _s2 = ((_log select _i) select 1) vectorDiff ((_log select (_i - 1)) select 1);
        _most = _most max (vectorMagnitude (_s2 vectorDiff _s1));
    };
    round (_most * 1000) / 1000
};

["p1 gets on from the foot of the face and hangs at rest with 6 m of rope above its hands", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _len = ["p1", {
        params ["_u", "_a"];
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { -1 };
        [_u, 6] call (_s get "toLen")
    }, [_p1, _a], 60] call skd_fnc_on;
    [_len, "~=", [6, 0.1], "p1 hangs with 6 m of rope above its hands"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 pushes off and one frame is held 0.54 s: the watchers see no jump", {
    { [_x, { _this call (call skd_lib_backend_rope get "watchStart") }, [_p1]] call skd_fnc_on } forEach ["server", "hc1"];
    private _own = ["p1", {
        params ["_u"];
        [_u] call agh_fnc_pushOff;
        private _t = diag_tickTime;
        waitUntil { diag_tickTime - _t >= 0.4 };
        bk_hitch = [false, [], []];
        bk_hitchEh = addMissionEventHandler ["EachFrame", {
            if (bk_hitch select 0) exitWith {
                bk_hitch set [2, getPosASL player];
                removeMissionEventHandler ["EachFrame", _thisEventHandler];
            };
            bk_hitch set [0, true];
            bk_hitch set [1, [getPosASL player, vectorMagnitude (agh_climb_hold get "vel")]];
            private _t = diag_tickTime;
            for "_i" from 1 to 1e9 do { if (diag_tickTime - _t >= 0.54) exitWith {} };
        }];
        _t = diag_tickTime;
        waitUntil { (bk_hitch select 2) isNotEqualTo [] || { diag_tickTime - _t > 5 } };
        waitUntil { (_u getVariable ["agh_climbState", ""]) isNotEqualTo "PUSHING_OFF" || { diag_tickTime - _t > 15 } };
        [(bk_hitch select 1) select 1, ((bk_hitch select 1) select 0) distance (bk_hitch select 2)]
    }, [_p1], 30] call skd_fnc_on;
    ["p1's speed going into the held frame, and how far p1 moved in it on its own machine", _own] call skd_fnc_evidence;
    [_own select 1, "<=", ((_own select 0) * 0.05) + 0.03, "in the held frame p1 moves no more than 0.05 s of its swing"] call skd_fnc_expect;
    {
        private _m = _x;
        private _log = [_m, { call (call skd_lib_backend_rope get "watchStop") }] call skd_fnc_on;
        private _j = [_log] call _jump;
        [format ["%1: the largest change of a frame's step, and frames", _m], [_j, count _log]] call skd_fnc_evidence;
        [count _log, ">=", 50, format ["%1 recorded the swing", _m]] call skd_fnc_expect;
        [_j, "<=", 0.1, format ["%1 draws the held swing without a jump", _m]] call skd_fnc_expect;
    } forEach ["server", "hc1"];
}] call skd_fnc_step;

["p1 lets go and retrieves the rope", {
    ["p1", { _this call (call skd_lib_backend_rope get "keepAlive"); [player] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 10] call skd_fnc_waitUntil;
    ["p1", { _this call (call skd_lib_backend_rope get "stopKeepAlive"); _this call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
