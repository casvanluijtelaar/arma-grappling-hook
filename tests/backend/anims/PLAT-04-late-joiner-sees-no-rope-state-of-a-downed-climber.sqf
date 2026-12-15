// @check PLAT-04 A player who joins after a climber was knocked out on the rope and woke sees the climber in no rope state, and sees a climber on the rope in its rope state
// @tags backend backend-m05 backend-anims PLAT-04 PLAT-08 CLB-05
// @setups dedicated-late-cba dedicated-late-cba-ace
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// PLAT-04, PLAT-08, CLB-05 (docs/animations.md, "Every machine shows the climber's state"). Waits on another
// machine (DEF-07). p1 gets on the long rope A from the foot of the face and hangs 3 m up, is knocked
// unconscious, by ACE's own state where ACE is loaded, else the game's, and the server frees the rope; p1 wakes
// and stands. Then p2 joins: for 5 s after it is in the game, p2 shows p1 in no rope state, as no rope state is
// kept for a hold that ended going down. p1 gets on again, and p2 shows p1 in a rope state. p1 lets go.

call skd_lib_backend_rope;
[["p1"]] call (bk_rope get "cleanup");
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
};

["p1 gets on, is knocked unconscious on the rope, wakes and stands", {
    call _getOn;
    ["server", _inRope, "the server shows p1 in a rope state", 10, [_p1]] call skd_fnc_waitUntil;
    ["p1", {
        params ["_u"];
        [_u] call (call skd_lib_backend_rope get "keepAlive");
        if (!isNil "ace_medical_fnc_setUnconscious") then { [_u, true] call ace_medical_fnc_setUnconscious } else { _u setUnconscious true };
        true
    }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server frees the rope", 5, [_a]] call skd_fnc_waitUntil;
    ["p1", { [_this select 0] call (call skd_lib_backend_rope get "landed") }, "p1's body comes to rest", 20, [_p1]] call skd_fnc_waitUntil;
    ["p1", { private _u = _this select 0; [_u] call (call skd_lib_backend_rope get "stopKeepAlive"); [_u] call (call skd_lib_backend_rope get "heal"); true }, [_p1]] call skd_fnc_on;
    ["p1", { lifeState (_this select 0) in ["HEALTHY", "INJURED"] }, "p1 wakes", 20, [_p1]] call skd_fnc_waitUntil;
    ["p1", { [_this select 0] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20, [_p1]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["p2 joins and shows p1 in no rope state", {
    ["p2"] call skd_fnc_join;
    ["p2", { !isNull player && { alive player } && { !isNil { (_this select 0) getVariable "agh_ropeDrawn" } } }, "p2 is in the game and draws the rope", 60, [_a]] call skd_fnc_waitUntil;
    private _seen = ["p2", _inRope, "p2 shows p1 in a rope state", 5, [_p1]] call skd_fnc_tryWaitUntil;
    [_seen, "==", false, "p2 shows p1 in no rope state for 5 s after joining"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 gets on again, and p2 shows it in a rope state", {
    call _getOn;
    ["p2", _inRope, "p2 shows p1 in a rope state", 10, [_p1]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["p1 lets go and retrieves the rope", {
    ["p1", { _this call (call skd_lib_backend_rope get "keepAlive"); [player] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
    ["p1", { _this call (call skd_lib_backend_rope get "stopKeepAlive"); _this call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
