// @check PLAT-04 A climber knocked out on the rope is shown in no rope state on another machine, not by a rope state still on its way nor by the one kept for later joiners, and back on the rope is shown in it again
// @tags backend backend-m05 backend-anims PLAT-04 CLB-05 AUTH-07 PLAT-08
// @setups dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// PLAT-04, CLB-05, AUTH-07 (docs/animations.md, "Every machine shows the climber's state"). p1 gets on the long
// rope A from the foot of the face and hangs 3 m up; the server and hc1 show p1 in a rope state. p1 is knocked
// unconscious, by ACE's own state where ACE is loaded, else the game's: the server frees the rope and, within
// 5 s, neither the server nor hc1 shows p1 in a rope state. Then for 3 s neither does, while a rope state still
// on its way from p1's machine reaches the server (agh_fnc_srvAnim) and the server delivers the rope state a
// later joiner would be sent (agh_fnc_clAnim): a hold that ends going down leaves no rope state to show. p1
// wakes, stands and gets on again, and the server and hc1 show p1 in a rope state again. p1 lets go.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
private _inRope = { ((animationState (_this select 0)) select [0, 9]) isEqualTo "agh_rope_" };
private _getOn = {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _pos = ["p1", { getPosASL player }] call skd_fnc_on;
    ["server", { ((getPosASL (_this select 0)) distance (_this select 1)) < 1 }, "the server has p1 at the foot", 10, [_p1, _pos]] call skd_fnc_waitUntil;
    private _len = ["p1", {
        params ["_u", "_a"];
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { -1 };
        [_u, (agh_climb_hold get "lenMax") - 3] call (_s get "toLen")
    }, [_p1, _a], 60] call skd_fnc_on;
    [_len, ">=", 0, "p1 hangs on the rope"] call skd_fnc_expect;
    { [_x, _inRope, format ["%1 shows p1 in a rope state", _x], 10, [_p1]] call skd_fnc_waitUntil } forEach ["server", "hc1"];
};

["p1 gets on and hangs 3 m up; the server and hc1 show it in a rope state", _getOn] call skd_fnc_step;

["knocked unconscious, p1 is shown in no rope state, and none still on its way or kept puts it back in one", {
    ["p1", {
        params ["_u"];
        [_u] call (call skd_lib_backend_rope get "keepAlive");
        if (!isNil "ace_medical_fnc_setUnconscious") then { [_u, true] call ace_medical_fnc_setUnconscious } else { _u setUnconscious true };
        true
    }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server frees the rope", 5, [_a]] call skd_fnc_waitUntil;
    { [_x, { !((animationState (_this select 0) select [0, 9]) isEqualTo "agh_rope_") }, format ["%1 shows p1 in no rope state", _x], 5, [_p1]] call skd_fnc_waitUntil } forEach ["server", "hc1"];
    // A rope state still on its way from p1's machine, and the one the server would send a later joiner.
    ["p1", { [player, "agh_rope_hold"] remoteExecCall ["agh_fnc_srvAnim", 2]; true }] call skd_fnc_on;
    [_p1, "agh_rope_hold"] remoteExecCall ["agh_fnc_clAnim", -2];
    {
        private _back = [_x, _inRope, format ["%1 shows p1 in a rope state again", _x], 3, [_p1]] call skd_fnc_tryWaitUntil;
        [_back, "==", false, format ["%1 shows the downed p1 in no rope state for 3 s", _x]] call skd_fnc_expect;
    } forEach ["server", "hc1"];
}] call skd_fnc_step;

["woken, p1 stands, gets on again and is shown in a rope state again", {
    ["p1", { private _u = _this select 0; [_u] call (call skd_lib_backend_rope get "stopKeepAlive"); [_u] call (call skd_lib_backend_rope get "heal"); true }, [_p1]] call skd_fnc_on;
    ["p1", { lifeState (_this select 0) in ["HEALTHY", "INJURED"] }, "p1 wakes", 20, [_p1]] call skd_fnc_waitUntil;
    ["p1", { [_this select 0] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20, [_p1]] call skd_fnc_waitUntil;
    call _getOn;
}] call skd_fnc_step;

["p1 lets go and retrieves the rope", {
    ["p1", { _this call (call skd_lib_backend_rope get "keepAlive"); [player] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
    ["p1", { _this call (call skd_lib_backend_rope get "stopKeepAlive"); _this call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
