// @check PERF-03 The server shares a climber's height no more than 10 times a second however often the climber reports, and nothing of a rope nobody is on
// @tags backend backend-m03 backend-rope PERF-03 PERF-01 AUTH-06
// @setups dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 90

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// PERF-03 (docs/multiplayer.md, "What goes over the network"). The headless client, a machine the server
// shares the rope's state with, watches the long rope A every frame. While nobody is on it, for 3 s,
// none of its state changes there. p1 gets on from the foot of the face; then p1's machine, as a modified
// client might, reports a height every frame for 4 s, from one end of the rope to the other and back.
// The length of rope above the hands that the headless client reads changes at most 10 times a second
// over those 4 s, and does change, at least 5 times a second.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
[{ if (!isNil "bk_watchEh") then { removeMissionEventHandler ["EachFrame", bk_watchEh]; bk_watchEh = nil } }, [], "hc1"] call skd_fnc_cleanup;
[{ if (!isNil "bk_spamEh") then { removeMissionEventHandler ["EachFrame", bk_spamEh]; bk_spamEh = nil } }, [], "p1"] call skd_fnc_cleanup;

// On the headless client: counts the changes of the rope's public state it reads, over the seconds given.
private _watch = {
    params ["_secs"];
    ["hc1", {
        params ["_a", "_secs"];
        bk_watch = [_a, [], diag_tickTime + _secs, false];
        bk_watchLast = [_a getVariable ["agh_rope_above", -1], _a getVariable ["agh_holder", objNull], _a getVariable ["agh_bottomASL", []], _a getVariable ["agh_length", -1]];
        bk_watchEh = addMissionEventHandler ["EachFrame", {
            bk_watch params ["_a", "_changes", "_until"];
            if (diag_tickTime > _until) exitWith {
                bk_watch set [3, true];
                removeMissionEventHandler ["EachFrame", _thisEventHandler];
                bk_watchEh = nil;
            };
            private _now = [_a getVariable ["agh_rope_above", -1], _a getVariable ["agh_holder", objNull], _a getVariable ["agh_bottomASL", []], _a getVariable ["agh_length", -1]];
            if (_now isNotEqualTo bk_watchLast) then { _changes pushBack [diag_tickTime, _now select 0]; bk_watchLast = _now };
        }];
        true
    }, [_a, _secs]] call skd_fnc_on;
    ["hc1", { bk_watch select 3 }, "the headless client has watched the rope", _secs + 10] call skd_fnc_waitUntil;
    ["hc1", { bk_watch select 1 }] call skd_fnc_on
};

["nobody is on the rope: none of its state changes on the headless client in 3 s", {
    private _changes = [3] call _watch;
    [count _changes, "==", 0, "no change of the rope's state reaches the headless client"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 gets on and reports a height every frame for 4 s: the headless client reads at most 10 shares a second", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _pos = ["p1", { getPosASL player }] call skd_fnc_on;
    ["server", { ((getPosASL (_this select 0)) distance (_this select 1)) < 1 }, "the server has p1 at the foot", 10, [_p1, _pos]] call skd_fnc_waitUntil;
    ["p1", { _this call agh_fnc_getOn; true }, [_p1, _a]] call skd_fnc_on;
    ["server", { ((_this select 0) getVariable ["agh_holder", objNull]) isEqualTo (_this select 1) }, "p1 holds the rope", 10, [_a, _p1]] call skd_fnc_waitUntil;
    ["p1", {
        params ["_a"];
        bk_spam = [diag_tickTime, 0];
        bk_spamEh = addMissionEventHandler ["EachFrame", {
            bk_spam params ["_t0"];
            private _k = diag_tickTime - _t0;
            if (_k > 4.5) exitWith { removeMissionEventHandler ["EachFrame", _thisEventHandler]; bk_spamEh = nil };
            // From 0 to 16 m and back, once a second.
            private _h = 16 * abs (((_k mod 1) * 2) - 1);
            bk_spam set [1, _h];
            [player, _h] remoteExecCall ["agh_fnc_srvHeight", 2];
        }];
        true
    }, [_a]] call skd_fnc_on;
    private _changes = [4] call _watch;
    ["changes on the headless client", _changes] call skd_fnc_evidence;
    [count _changes, "<=", 41, "at most 10 shares a second, 4 s with one for the edge of the window"] call skd_fnc_expect;
    [count _changes, ">=", 20, "the shares go on, at least 5 a second"] call skd_fnc_expect;
    private _gaps = [];
    for "_i" from 1 to (count _changes - 1) do { _gaps pushBack (((_changes select _i) select 0) - ((_changes select (_i - 1)) select 0)) };
    ["gaps between shares", _gaps] call skd_fnc_evidence;
}] call skd_fnc_step;

["p1 lets go near the ground and retrieves the rope", {
    ["p1", { isNil "bk_spamEh" }, "p1 has stopped reporting", 5] call skd_fnc_waitUntil;
    ["p1", { _this call (call skd_lib_backend_rope get "keepAlive"); [player] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 10] call skd_fnc_waitUntil;
    ["p1", { _this call (call skd_lib_backend_rope get "stopKeepAlive"); _this call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
