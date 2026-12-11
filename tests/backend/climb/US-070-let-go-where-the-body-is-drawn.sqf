// @check US-070 A climber who lets go is put where the climbing pose drew their body, as far toward the face as leaves room, so a let go with the body in an opening lands in it
// @tags backend backend-m04 backend-climb US-070 CLB-02 M02-006
// @setups sp-cba sp-cba-ace dedicated-hc-cba
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// US-070 2, CLB-02, finding M02-006 (docs/climbing.md, "Letting go"). The climbing pose draws the body 0.55 m in
// front of the unit's origin. p1 hangs at rest on the long rope A with 12 m of rope above its hands, its origin
// 0.86 m off the face: let go, it is put toward the face, no nearer than 0.45 m (the game then moves it clear of
// the rope, which hangs free through where its body was drawn), and lands at the foot of the face clear of it. Back on, it pushes off and lets go 0.5 s later, swinging out with nothing toward the face within
// 1 m of its origin: it is put toward the face, up to the 0.55 m to where its body was drawn and at least 0.35 m
// once the game has moved it clear of the rope hanging through there, carrying its swing.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
// The face's plane, across the ground: the stack's south lip, y0 - 1.24.
private _faceY = 1040 - 1.24;

// [push] runs on p1: gets on from the foot, climbs to 12 m of rope above its hands, optionally pushes off and waits
// 0.5 s, and lets go; returns [origin just before, origin just after the let go, the swing's velocity].
private _letGo = {
    params ["_u", "_a", "_ground", "_push"];
    private _s = call skd_lib_backend_swing;
    if !([_u, _a] call (_s get "getOn")) exitWith { [] };
    [_u, 12] call (_s get "toLen");
    if (_push) then {
        [_u] call agh_fnc_pushOff;
        private _t = diag_tickTime;
        waitUntil { diag_tickTime - _t >= 0.5 };
    };
    [_u] call (call skd_lib_backend_rope get "keepAlive");
    private _before = getPosASL _u;
    private _vel = agh_climb_hold get "vel";
    [_u] call agh_fnc_letGo;
    [_before, getPosASL _u, _vel]
};

["hanging at rest, p1 lets go: it is put no nearer the face than 0.45 m and lands at its foot", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _r = ["p1", _letGo, [_p1, _a, _scene get "ground", false], 60] call skd_fnc_on;
    ["origin before and after the let go, the swing's velocity", _r] call skd_fnc_evidence;
    [count _r, "==", 3, "p1 got on and let go"] call skd_fnc_expect;
    _r params ["_before", "_after"];
    [(_before select 1) - _faceY, "~=", [-0.86, 0.05], "hanging, p1's origin is 0.86 m off the face"] call skd_fnc_expect;
    [(_after select 1) - _faceY, ">=", -0.87, "let go, p1 is no further off the face than it hung"] call skd_fnc_expect;
    [(_after select 1) - _faceY, "<=", -0.44, "let go, p1 is no nearer the face than 0.45 m"] call skd_fnc_expect;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
    private _at = ["p1", { getPosASL player }] call skd_fnc_on;
    [(_at select 2) - (_scene get "ground"), "<", 0.3, "p1 lands on the ground at the foot of the face, not on its rims"] call skd_fnc_expect;
    ["p1", { _this call (call skd_lib_backend_rope get "stopKeepAlive"); _this call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
}] call skd_fnc_step;

["swinging out from a push off, p1 lets go: it is put toward the face where its body was drawn, carrying its swing", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands at the foot", 10] call skd_fnc_waitUntil;
    private _r = ["p1", _letGo, [_p1, _a, _scene get "ground", true], 60] call skd_fnc_on;
    ["origin before and after the let go, the swing's velocity", _r] call skd_fnc_evidence;
    [count _r, "==", 3, "p1 got on, pushed off and let go"] call skd_fnc_expect;
    _r params ["_before", "_after", "_vel"];
    [(_before select 1) - _faceY, "<", -1.6, "p1 swings more than 1 m further out than at rest"] call skd_fnc_expect;
    [(_after select 1) - (_before select 1), ">=", 0.35, "p1 is put toward the face, where its body was drawn, less what the game moves it clear of the rope"] call skd_fnc_expect;
    [(_after select 1) - (_before select 1), "<=", 0.56, "p1 is put no further toward the face than its body was drawn"] call skd_fnc_expect;
    [_vel select 1, "<", 0, "p1 was swinging out"] call skd_fnc_expect;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
    ["p1", { _this call (call skd_lib_backend_rope get "stopKeepAlive"); _this call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
}] call skd_fnc_step;

["p1 retrieves the rope", {
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
