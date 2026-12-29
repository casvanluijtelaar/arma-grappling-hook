// @check AUTH-06 A client that moves its climber beyond the server's length of rope draws the rope, and has the server draw it, only within the range
// @tags backend backend-m02 backend-climb AUTH-06 US-073 MP-01
// @setups dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 200

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// AUTH-06 and US-073 on a dedicated server. p1 hangs 5 m below the top of the long rope down the stack of
// seven containers (docs/testing.md); the server shares that length as agh_rope_above. As a modified client
// would, p1's machine stops its hold and puts p1 itself (C3) 6 m further from the rope's top than that. The server and p1
// then draw the rope through a hip no further from the top than agh_rope_above plus the range tolerance of
// 1.5 m and never above the top; the server's own rope does too; and p1's hold back on, it swings home.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

["p1 hangs 5 m below the top; the server shares that length", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _len = ["p1", {
        params ["_u", "_a"];
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { -1 };
        [_u, 5] call (_s get "toLen")
    }, [_p1, _a], 120] call skd_fnc_on;
    [_len, "~=", [5, 0.1], "p1 hangs 5 m below the top"] call skd_fnc_expect;
    ["p1", { abs (((_this select 0) getVariable ["agh_rope_above", -1]) - 5) < 0.3 }, "p1 reads the server's length of 5 m", 10, [_a]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["moved 6 m beyond it, p1 is drawn through a hip within the range on the server and on p1", {
    ["p1", {
        params ["_u"];
        removeMissionEventHandler ["EachFrame", agh_climb_eh];
        private _top = agh_climb_hold get "top";
        private _out = agh_climb_hold get "out";
        _u setPosASL ((_top vectorAdd (_out vectorMultiply 6)) vectorAdd [0, 0, -9]);
        _u enableSimulation false;
        // The hold draws its climber's own rope (agh_fnc_holdFrame), so the client that stopped it draws it itself.
        agh_climb_eh = addMissionEventHandler ["EachFrame", { [agh_climb_hold get "anchor"] call agh_fnc_ropeDraw }];
        true
    }, [_p1]] call skd_fnc_on;
    ["server", { ((getPosASL (_this select 0)) distance2D (getPosASL (_this select 1))) > 5 }, "the server sees p1 moved", 10, [_p1, _a]] call skd_fnc_waitUntil;
    {
        private _r = [_x, {
            params ["_a"];
            private _top = (([_a] call agh_fnc_ropePart) get "way") select 0;
            private _max = (_a getVariable ["agh_rope_above", 0]) + 1.5;
            private _h = [_a] call agh_fnc_ropeHands;
            [(_h distance _top) <= _max + 0.01, (_h select 2) <= (_top select 2), round ((_h distance _top) * 100) / 100, _max]
        }, [_a]] call skd_fnc_on;
        [format ["%1: within, below the top, distance, range", _x], _r] call skd_fnc_evidence;
        [_r select [0, 2], "==", [true, true], format ["on %1 the hip drawn lies within the range", _x]] call skd_fnc_expect;
    } forEach ["server", "p1"];
    ["p1", {
        params ["_a"];
        private _top = ((([_a] call agh_fnc_ropePart) get "way") select 0);
        private _max = (_a getVariable ["agh_rope_above", 0]) + 1.5;
        private _pts = _a getVariable ["agh_ropeDrawn", []];
        private _hands = [_a] call agh_fnc_ropeHands;
        // Within 5 cm: the rope is drawn again once the hip has moved 2 cm.
        (_hands isNotEqualTo []) && { (_pts findIf { (_x distance _hands) < 0.05 }) >= 0 }
    }, "p1 draws its rope through the hip within the range", 10, [_a]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["the hold back on, p1 swings home and slides to the ground", {
    ["p1", {
        (_this select 0) enableSimulation true;
        removeMissionEventHandler ["EachFrame", agh_climb_eh];
        agh_climb_eh = addMissionEventHandler ["EachFrame", { call agh_fnc_holdFrame }];
        true
    }, [_p1]] call skd_fnc_on;
    ["p1", { [_this select 0, "slide"] call agh_fnc_setClimbInput; true }, [_p1]] call skd_fnc_on;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "OFF" }, "p1 reaches the ground", 20, [_p1]] call skd_fnc_waitUntil;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server frees the rope", 5, [_a]] call skd_fnc_waitUntil;
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
