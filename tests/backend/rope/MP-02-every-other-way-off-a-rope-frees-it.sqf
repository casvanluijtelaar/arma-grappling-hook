// @check MP-02 A climber put into a vehicle, moved away, killed or gone from the game leaves the rope free, and a rope whose leave never reached the server is freed when its climber next asks to get on one
// @tags backend backend-m06 backend-rope backend-climb MP-02 CLB-10 AUTH-02 AUTH-06 PR-06 PR-09 US-053 PLAT-09 M06-007
// @setups sp-cba sp-cba-ace
// @timeout 180

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// MP-02 (docs/multiplayer.md, "Every way off a rope", which names the tests of the other ways). A leave that never
// reaches the server is made with the end of the hold that tells it nothing, agh_fnc_holdEnd's "removed": p1 is off the
// rope and the server still has p1 on it, for longer than the server's own look at a holder takes. p1 then asks for the
// same rope, for one beside it, and for one out of reach, which is refused: each time the rope they were counted on is
// free. While p1 is on a rope, p1's own machine asks for no other. A request that was sent before the grant of the first
// arrived is one that reaches the server before the holder's first report of a height: it leaves p1 on the first rope, as
// p1's machine and the server both have it. In singleplayer every call runs at once, so the report is taken back for it
// and the server's function is called as such a request would. One that comes 5 s and more after a grant that no report
// followed puts p1 on the second rope, on both sides. Then p1 is put into a vehicle and moved 40 m away from the rope:
// p1 stays there and the rope is free, and a holder the server sees in a vehicle is freed with no word from their
// machine. A soldier of p1's machine dies on the rope, and one's player leaves the game.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
private _b = ["server", {
    params ["_a"];
    [(getPosASL _a) vectorAdd [0.5, 0, 0], 180, agh_ropeLengthLong, "agh_placed_long", "placed"] call (call skd_lib_backend_rope get "put")
}, [_a]] call skd_fnc_on;
["p1", { (_this select 0) in agh_rope_list }, "p1 lists the second rope", 10, [_b]] call skd_fnc_waitUntil;
["p1", "agh_refused"] call skd_fnc_record;
private _holder = { params ["_x"]; _x getVariable ["agh_holder", objNull] };
private _foot = {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 10] call skd_fnc_waitUntil;
};
// [rope] call _on: p1 at the foot gets on the rope, and both sides have it so.
private _on = {
    params ["_x"];
    ["p1", { _this call agh_fnc_getOn; true }, [_p1, _x]] call skd_fnc_on;
    ["p1", { !isNil "agh_climb_hold" && { (agh_climb_hold get "anchor") isEqualTo (_this select 0) } }, "p1 is on the rope", 5, [_x]] call skd_fnc_waitUntil;
    [[_x] call _holder, "==", _p1, "the server has p1 on it"] call skd_fnc_expect;
};
// [rope] call _lost: p1 leaves the rope and the server never hears of it.
private _lost = {
    params ["_x"];
    ["p1", { [player, "removed"] call agh_fnc_holdEnd; true }] call skd_fnc_on;
    private _freed = ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server frees the rope by itself", 1.5, [_x]] call skd_fnc_tryWaitUntil;
    [_freed, "==", false, "the server still has p1 on the rope they left"] call skd_fnc_expect;
};

["the server never hears p1 leave: p1 is offered the same rope and gets on it", {
    call _foot;
    [_a] call _on;
    [_a] call _lost;
    ["p1", { [player, "Get on rope"] call (call skd_lib_backend_rope get "offered") }, "==", true, "get on is offered to p1", 5] call skd_fnc_expectOn;
    [_a] call _on;
}] call skd_fnc_step;

["again, and p1 asks for the rope beside it: the first is free", {
    [_a] call _lost;
    [_b] call _on;
    [[_a] call _holder, "==", objNull, "the rope p1 left is free"] call skd_fnc_expect;
}] call skd_fnc_step;

["again, and p1 asks for a rope out of reach: refused, and the rope they left is free", {
    [_b] call _lost;
    ["p1", _scene get "open", 0] call skd_fnc_place;
    ["p1", { _this call agh_fnc_getOn; true }, [_p1, _a]] call skd_fnc_on;
    [["p1", "agh_refused", 5] call skd_fnc_waitEvent, "==", [_p1, "outOfReach"], "p1 is refused"] call skd_fnc_expect;
    [[_b] call _holder, "==", objNull, "the rope p1 left is free"] call skd_fnc_expect;
}] call skd_fnc_step;

["a second request sent before the first was answered leaves p1 on the first rope, and one long after moves p1, the same for p1's machine and the server", {
    call _foot;
    [_a] call _on;
    ["p1", { _this call agh_fnc_getOn; true }, [_p1, _b]] call skd_fnc_on;
    [[[_a] call _holder, [_b] call _holder], "==", [_p1, objNull], "p1, on the first rope, asks for no other"] call skd_fnc_expect;
    {
        _x params ["_ago", "_rope", "_what"];
        private _r = ["p1", {
            params ["_u", "_a", "_b", "_ago"];
            isNil {
                _a setVariable ["agh_rope_heard", false];
                _a setVariable ["agh_rope_heldAt", time - _ago];
                [_u, _b] call agh_fnc_srvGetOn;
            };
            uiSleep 0.5;
            [agh_climb_hold get "anchor", _u getVariable ["agh_onRope", objNull], _a getVariable ["agh_holder", objNull], _b getVariable ["agh_holder", objNull]]
        }, [_p1, _a, _b, _ago], 10] call skd_fnc_on;
        [_r, "==", [_rope, _rope] + ([[_p1, objNull], [objNull, _p1]] select (_rope isEqualTo _b)), _what] call skd_fnc_expect;
    } forEach [[0, _a, "a request before the first report changes nothing"], [6, _b, "one 6 s after the grant moves p1 to the second rope"]];
}] call skd_fnc_step;

["p1, on the rope, is put into a vehicle: p1 sits in it and the rope is free", {
    private _car = ["B_Quadbike_01_F", (_scene get "open") vectorAdd [0, 0, 0.3], 0] call skd_fnc_create;
    ["p1", { !isNull (_this select 0) }, "p1 has the vehicle", 10, [_car]] call skd_fnc_waitUntil;
    ["p1", { player moveInDriver (_this select 0); true }, [_car]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 5, [_b]] call skd_fnc_waitUntil;
    private _r = ["p1", { uiSleep 1; [isNil "agh_climb_hold", player getVariable ["agh_climbState", ""], objectParent player, ((animationState player) select [0, 9]) isEqualTo "agh_rope_"] }, [], 10] call skd_fnc_on;
    [_r, "==", [true, "OFF", _car, false], "a second on, p1 is off the rope, in the vehicle, in none of the rope's states"] call skd_fnc_expect;
    ["server", { _this call agh_fnc_setHolder; true }, [_b, _p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "a holder the server sees in a vehicle holds no rope", 3, [_b]] call skd_fnc_waitUntil;
    ["p1", { moveOut player; true }] call skd_fnc_on;
    ["p1", { isNull objectParent player }, "p1 is out of the vehicle", 10] call skd_fnc_waitUntil;
    deleteVehicle _car;
}] call skd_fnc_step;

["p1, on the rope, is moved 40 m away: p1 stays there and the rope is free", {
    call _foot;
    [_a] call _on;
    private _to = (_scene get "open") vectorAdd [15, -15, 0];
    _to set [2, getTerrainHeightASL _to];
    ["p1", { player setPosASL (_this select 0); true }, [_to]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 5, [_a]] call skd_fnc_waitUntil;
    private _r = ["p1", { uiSleep 1; [isNil "agh_climb_hold", player getVariable ["agh_climbState", ""], (getPosASL player) distance (_this select 0) < 2, ((animationState player) select [0, 9]) isEqualTo "agh_rope_"] }, [_to], 10] call skd_fnc_on;
    [_r, "==", [true, "OFF", true, false], "a second on, p1 is off the rope, where they were moved, in none of the rope's states"] call skd_fnc_expect;
}] call skd_fnc_step;

{
    _x params ["_what", "_end"];
    [format ["a soldier on the rope %1: the rope is free", _what], {
        private _ai = ["p1", {
            params ["_at"];
            private _ai = (createGroup west) createUnit ["B_Soldier_F", ASLToAGL _at, [], 0, "CAN_COLLIDE"];
            _ai disableAI "ALL";
            _ai setPosASL _at;
            _ai
        }, [_scene get "belowA"]] call skd_fnc_on;
        ["p1", { _this call agh_fnc_getOn; true }, [_ai, _a]] call skd_fnc_on;
        ["p1", { !isNil "agh_climb_hold" && { (agh_climb_hold get "unit") isEqualTo (_this select 0) } }, "the soldier is on the rope", 5, [_ai]] call skd_fnc_waitUntil;
        [[_a] call _holder, "==", _ai, "the server has the soldier on it"] call skd_fnc_expect;
        ["server", _end, [_ai]] call skd_fnc_on;
        ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 3, [_a]] call skd_fnc_waitUntil;
        [[_ai getVariable ["agh_onRope", objNull]], "==", [objNull], "the soldier is on no rope"] call skd_fnc_expect;
        ["p1", { if (!isNil "agh_climb_hold") then { [agh_climb_hold get "unit", "removed"] call agh_fnc_holdEnd }; true }] call skd_fnc_on;
        deleteVehicle _ai;
    }] call skd_fnc_step;
} forEach [
    ["dies", { (_this select 0) setDamage 1; true }],
    ["is a player who leaves the game", { [_this select 0] call agh_fnc_onDisconnect; true }]
];
