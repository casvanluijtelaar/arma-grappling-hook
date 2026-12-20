// @check GUN-07 With ACE advanced fatigue on, climbing up by the grapple gun's motor goes at the motor speed and takes no ACE reserve
// @tags backend backend-m17 backend-climb GUN-07 CLB-04 DEF-02
// @setups sp-cba-ace
// @timeout 150

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// GUN-07 with ACE (docs/grapple-gun.md, "The motor"), on the long rope down the stack of seven containers. p1 gets
// on with the grapple gun in hand, climbs down to 12 m and climbs up 4 s: the rope above the hip shortens at
// agh_speedMotor within 10 %, ACE's reserves do not fall, since ACE counts a climber who touches no ground as at
// rest (DEF-02), and the game's stamina, which ACE turns off, does not move.

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
call (bk_gun get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

["p1 climbs up 4 s by motor with ACE fatigue on: at the motor speed, and ACE's reserves do not fall", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    ["p1", { [_this select 0, "agh_gunhook_short"] call (call skd_lib_backend_gun get "arm") }, [_p1], 30] call skd_fnc_on;
    private _r = ["p1", {
        params ["_u", "_a"];
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { [-1] };
        [_u, 12] call (_s get "toLen");
        if (isNil "agh_climb_hold") exitWith { [-2] };
        private _reserves = { [missionNamespace getVariable ["ace_advanced_fatigue_ae1Reserve", -1], missionNamespace getVariable ["ace_advanced_fatigue_ae2Reserve", -1], missionNamespace getVariable ["ace_advanced_fatigue_anReserve", -1]] apply { round _x } };
        private _before = [getStamina _u, call _reserves, agh_climb_hold get "len"];
        [_u, "up"] call agh_fnc_setClimbInput;
        [0.5] call (_s get "waitGame");
        private _l0 = agh_climb_hold get "len";
        private _t0 = time;
        [3.5] call (_s get "waitGame");
        private _rate = (_l0 - (agh_climb_hold get "len")) / (time - _t0);
        private _after = [getStamina _u, call _reserves, agh_climb_hold get "state", currentWeapon _u];
        [_u, "none"] call agh_fnc_setClimbInput;
        [missionNamespace getVariable ["ace_advanced_fatigue_enabled", false], _rate, agh_speedMotor, _before, _after]
    }, [_p1, _a], 90] call skd_fnc_on;
    ["ACE fatigue on, the climb's rate, the motor speed, [stamina, reserves, length] before, [stamina, reserves, state, weapon] after", _r] call skd_fnc_evidence;
    _r params ["_ace", "_rate", "_motor", "_before", "_after"];
    [_ace, "==", true, "ACE fatigue is on"] call skd_fnc_expect;
    [_after select 3, "==", "agh_gun", "the grapple gun is in hand"] call skd_fnc_expect;
    [abs (_rate - _motor) / _motor, "<", 0.1, "p1 climbs up at the motor speed"] call skd_fnc_expect;
    [(_after select 0) - (_before select 0), "~=", [0, 0.05], "the game's stamina does not move"] call skd_fnc_expect;
    private _fell = false;
    { if (_x >= 0 && { (_after select 1) select _forEachIndex < _x - 1 }) then { _fell = true } } forEach (_before select 1);
    [_fell, "==", false, "climbing by motor takes no ACE reserve"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 climbs down, lets go and retrieves the rope", {
    ["p1", { [_this select 0, 16] call (call skd_lib_backend_swing get "toLen"); true }, [_p1], 60] call skd_fnc_on;
    ["p1", { _this call (call skd_lib_backend_rope get "keepAlive"); [player] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20] call skd_fnc_waitUntil;
    ["p1", { _this call (call skd_lib_backend_rope get "stopKeepAlive"); _this call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
