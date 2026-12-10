// @check AUTH-03 A holder's reported height outside the rope is dropped, not clamped to the rope
// @tags backend backend-m03 backend-climb AUTH-03 AUTH-06 PR-07
// @setups sp-cba dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// AUTH-03, for agh_fnc_srvHeight. p1 gets on the long rope A from the foot of the stack's face and climbs to
// 6 m of rope above the hands. From p1's own machine, as a modified client would, the server is told heights
// of 1000 m, -50 m and 30 m on the rope, each outside it. For 2 s the server's height and its shared length
// of rope above the hands stay where p1's climb put them. A height inside the rope is still taken.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

["p1 gets on from the foot of the face and climbs to 6 m of rope above the hands", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _len = ["p1", {
        params ["_u", "_a"];
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { -1 };
        [_u, 6] call (_s get "toLen")
    }, [_p1, _a], 60] call skd_fnc_on;
    [_len, "~=", [6, 0.1], "p1 hangs with 6 m of rope above the hands"] call skd_fnc_expect;
    ["server", { ((_this select 0) getVariable ["agh_rope_above", -1]) > 5.7 && { ((_this select 0) getVariable ["agh_rope_above", -1]) < 6.3 } }, "the server shares about 6 m above the hands", 5, [_a]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["heights outside the rope from p1's machine change nothing", {
    private _before = [_a getVariable ["agh_rope_height", -1], _a getVariable ["agh_rope_above", -1]];
    ["p1", {
        // The hold would report again on its next move; it holds still, so only these reach the server.
        { [player, _x] remoteExecCall ["agh_fnc_srvHeight", 2] } forEach [1000, -50, 30];
        true
    }] call skd_fnc_on;
    private _changed = ["server", {
        params ["_a", "_before"];
        [_a getVariable ["agh_rope_height", -1], _a getVariable ["agh_rope_above", -1]] isNotEqualTo _before
    }, "the server took a height outside the rope", 2, [_a, _before]] call skd_fnc_tryWaitUntil;
    ["the server's height and length above the hands before", _before] call skd_fnc_evidence;
    [_changed, "==", false, "the server's height and the shared length stay where p1's climb put them"] call skd_fnc_expect;
}] call skd_fnc_step;

["a height inside the rope is taken", {
    ["p1", { [player, 1] remoteExecCall ["agh_fnc_srvHeight", 2]; true }] call skd_fnc_on;
    ["server", { abs (((_this select 0) getVariable ["agh_rope_height", -1]) - 1) < 0.01 }, "the server takes a height of 1 m", 5, [_a]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["p1 lets go and retrieves the rope", {
    ["p1", {
        private _s = call skd_lib_backend_swing;
        [player, (agh_climb_hold get "lenMax") - 1] call (_s get "toLen");
        _this call (call skd_lib_backend_rope get "keepAlive");
        [player] call agh_fnc_letGo;
        true
    }, [_p1], 60] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
    ["p1", { _this call (call skd_lib_backend_rope get "stopKeepAlive"); _this call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
