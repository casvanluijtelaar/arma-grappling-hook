// @check GUN-02 A holder on foot who walks off a balcony's edge is caught by the rope at their length and hangs on it unhurt
// @tags backend backend-m17 backend-climb backend-gun GUN-02 CLB-16 CLB-14
// @setups sp-cba
// @timeout 300

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// GUN-02, "a caught fall", and CLB-16 (docs/climbing.md, "Ground under the feet"). The balcony of
// backend/climb/CLB-16-a-swing-onto-a-balcony-stands-the-climber-on-it, 8 m up: p1 swings onto it as there and
// stands on it on foot, then walks off its west edge at 2 m/s, toward the rope, which the rope's length lets them
// do, held back from going further out: the rope catches the fall, p1 hangs on it, HOLDING
// or AT_END, the server has p1 its holder off foot, and p1 takes no damage. A shooter on the ground below a top
// stands within the rope's length of its lip, so a fall caught on foot starts from a top the holder climbed to.

call skd_lib_backend_rope;
call skd_lib_backend_throw;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
call (bk_gun get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _ground = _scene get "ground";
private _onTop = _scene get "onTopA";
private _faceY = 1040 - 1.24;
private _bx = (_onTop select 0) + 4;
private _balcony = ["Land_Cargo20_military_green_F", [_bx, _faceY - 1.3, _ground + 5.4], 0] call skd_fnc_create;
_balcony enableSimulationGlobal false;
_balcony setPosASL [_bx, _faceY - 1.3, _ground + 5.4];
["p1", { !isNull (_this select 0) && { ((getPosASL (_this select 0)) distance2D (_this select 1)) < 0.5 } }, "p1 has the balcony", 20, [_balcony, [_bx, _faceY - 1.3]]] call skd_fnc_waitUntil;
private _topB = ([[_bx, _faceY - 1.5], _ground + 20] call (bk_throw get "topAt")) param [2, -1];
["the balcony's top", _topB] call skd_fnc_evidence;
[_topB - _ground, ">", 6, "the balcony's top is well above the ground"] call skd_fnc_expect;
private _a = ["p1", "agh_placed_long", _onTop, 180] call (bk_rope get "place");

["p1 swings onto the balcony and stands on it, still tied", {
    private _r = ["p1", {
        params ["_u", "_a", "_topB"];
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { [false] };
        private _lip = getPosASL _a;
        [_u, (_lip select 2) - (_topB + 0.03) - 1, 1.5] call (_s get "toLen");
        if (isNil "agh_climb_hold") exitWith { [false] };
        private _len = agh_climb_hold get "len";
        agh_climb_hold set ["vel", [2.5, 0, 0]];
        agh_climb_hold set ["atRest", false];
        private _t = diag_tickTime;
        waitUntil { (_u getVariable ["agh_climbState", ""]) isEqualTo "ON_FOOT" || { diag_tickTime - _t > 8 } || { isNil "agh_climb_hold" && { isNil "agh_foot_hold" } } };
        [true, _len, _u getVariable ["agh_climbState", ""], if (isNil "agh_foot_hold") then { -1 } else { agh_foot_hold get "len" }, (getPosASL _u) apply { round (_x * 100) / 100 }, stance _u]
    }, [_p1, _a, _topB], 120] call skd_fnc_on;
    ["got on, the length before the swing, the climb state, the length on foot, where p1 is, the stance", _r] call skd_fnc_evidence;
    [_r select 0, "==", true, "p1 gets on and climbs down"] call skd_fnc_expect;
    [_r select 2, "==", "ON_FOOT", "p1 goes onto their feet on the balcony"] call skd_fnc_expect;
    [abs (((_r select 4) select 2) - _topB), "<", 0.2, "p1 stands on the balcony's top"] call skd_fnc_expect;
    [_r select 5, "==", "STAND", "standing, with room for it"] call skd_fnc_expect;
    [_r select 3, ">=", (_r select 1) - 0.01, "tied at the length they had above the hip, at least"] call skd_fnc_expect;
    ["server", { ((_this select 0) getVariable ["agh_holder", objNull]) isEqualTo (_this select 1) && { (_this select 0) getVariable ["agh_onFoot", false] } }, "the server has p1 the holder on foot", 5, [_a, _p1]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["p1 walks off the balcony's west edge, toward the rope, and the rope catches them", {
    ["p1", { (_this select 0) setDamage 0; true }, [_p1]] call skd_fnc_on;
    ["p1", {
        params ["_u"];
        bk_fallLog = [];
        [{
            params ["_args", "_pfh"];
            _args params ["_u", "_t"];
            if (diag_tickTime - _t > 2.5 || { isNil "agh_foot_hold" }) exitWith { [_pfh] call CBA_fnc_removePerFrameHandler };
            _u setVelocity [-2, 0, (velocity _u) select 2];
            if (count bk_fallLog < 40) then { bk_fallLog pushBack [(getPosASL _u) apply { round (_x * 100) / 100 }, isTouchingGround _u, ((velocity _u) select 2), agh_foot_hold getOrDefault ["air", -2]] };
        }, 0, [_u, diag_tickTime]] call CBA_fnc_addPerFrameHandler;
        true
    }, [_p1]] call skd_fnc_on;
    private _caught = ["p1", { ((_this select 0) getVariable ["agh_climbState", ""]) in ["HOLDING", "AT_END"] && { !isNil "agh_climb_hold" } }, "the rope catches p1: p1 hangs on it", 15, [_p1]] call skd_fnc_tryWaitUntil;
    ["each frame of the walk: where p1 is, touching the ground, falling speed, off the ground since", ["p1", { bk_fallLog }] call skd_fnc_on] call skd_fnc_evidence;
    [_caught, "==", true, "the rope catches p1: p1 hangs on it"] call skd_fnc_expect;
    ["server", { ((_this select 0) getVariable ["agh_holder", objNull]) isEqualTo (_this select 1) && { !((_this select 0) getVariable ["agh_onFoot", true]) } }, "the server has p1 the holder, off foot", 5, [_a, _p1]] call skd_fnc_waitUntil;
    private _d = ["p1", { [damage (_this select 0), (_this select 0) getVariable ["agh_climbState", ""], getPosASL (_this select 0)] }, [_p1]] call skd_fnc_on;
    ["damage, climb state, where p1 hangs", _d] call skd_fnc_evidence;
    [_d select 0, "==", 0, "p1 takes no damage"] call skd_fnc_expect;
}] call skd_fnc_step;
