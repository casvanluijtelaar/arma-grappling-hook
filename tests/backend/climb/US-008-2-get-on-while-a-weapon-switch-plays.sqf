// @check US-008-2 A climber who gets on while the game's weapon switch still plays fires the weapon in hand holding still and climbing down
// @tags backend backend-m05 backend-climb US-008 CLB-03 M05-003
// @setups sp-cba sp-cba-ace
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// US-008 2, CLB-03, finding M05-003 (docs/climbing.md, "Weapons on the rope"). p1 stands on the top with the
// P07 up and switches to the MX with the game's own weapon switch; while the switch still plays on the gesture
// layer it gets on the rope at the top. On the rope the MX fires, holding still 2 m below the top and climbing
// down: each time the trigger is pulled every 0.4 s until a round goes, with a ceiling of 4 s. The evidence holds
// the gesture and state at each moment.

call skd_lib_backend_rope;
call skd_lib_backend_weapons;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
private _kit = ["p1", { [_this select 0] call (call skd_lib_backend_weapons get "kit") }, [_p1]] call skd_fnc_on;
["p1's rifle and sidearm", _kit] call skd_fnc_evidence;
// (p1) bk_m05_fire: pulls the trigger of the weapon in hand every 0.4 s until a round goes or 4 s. Returns the
// rounds fired.
["p1", {
    bk_m05_fire = {
        params ["_u"];
        private _w = currentWeapon _u;
        private _b = _u ammo _w;
        private _t = diag_tickTime;
        private _pull = -1;
        waitUntil {
            if (diag_tickTime - _pull > 0.4) then { _pull = diag_tickTime; _u forceWeaponFire [_w, (getArray (configFile >> "CfgWeapons" >> _w >> "modes")) select 0] };
            (_u ammo _w) < _b || { diag_tickTime - _t > 4 }
        };
        _b - (_u ammo _w)
    };
    true
}] call skd_fnc_on;

["p1 switches from the P07 to the MX on the top and gets on while the switch plays", {
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    private _r = ["p1", {
        params ["_u", "_a", "_rfl", "_pst"];
        private _k = call skd_lib_backend_weapons;
        private _s = call skd_lib_backend_swing;
        if !([_u, _pst] call (_k get "take")) exitWith { ["P07 not taken"] };
        private _t = diag_tickTime;
        waitUntil { gestureState _u isEqualTo "<none>" || { diag_tickTime - _t > 5 } };
        [1] call (_s get "waitGame");
        _u selectWeapon _rfl;
        _t = diag_tickTime;
        waitUntil { "wrfldnon" in toLowerANSI gestureState _u || { diag_tickTime - _t > 3 } };
        private _g0 = gestureState _u;
        if !([_u, _a] call (_s get "getOn")) exitWith { ["not on", _g0] };
        [_u] call (call skd_lib_backend_rope get "keepAlive");
        private _g1 = gestureState _u;
        [_u, (agh_climb_hold get "lenTop") + 2] call (_s get "toLen");
        [3] call (_s get "waitGame");
        [_g0, _g1, gestureState _u, animationState _u, currentWeapon _u, _u getVariable ["agh_climbState", ""], backpack _u]
    }, [_p1, _a, _kit select 0, _kit select 1], 60] call skd_fnc_on;
    ["gesture as the switch played, as p1 got on, 3 s on the rope; state, weapon, climb state, backpack", _r] call skd_fnc_evidence;
    [toLowerANSI (_r select 0), "==", "amovpercmstpsraswpstdnon_amovpercmstpsraswrfldnon", "p1 got on while the game's switch played"] call skd_fnc_expect;
    [_r select 4, "==", _kit select 0, "the MX is in hand"] call skd_fnc_expect;
    [_r select 3, "==", "agh_rope_rfl", "p1 holds the MX up on the rope"] call skd_fnc_expect;
}] call skd_fnc_step;

["holding still, p1 fires the MX", {
    private _r = ["p1", { [[_this select 0] call bk_m05_fire, gestureState (_this select 0)] }, [_p1], 30] call skd_fnc_on;
    ["rounds fired, gesture", _r] call skd_fnc_evidence;
    [_r select 0, "==", 1, "the MX fires holding still (CLB-03)"] call skd_fnc_expect;
}] call skd_fnc_step;

["climbing down, p1 fires the MX", {
    private _r = ["p1", {
        params ["_u"];
        [_u, "down"] call agh_fnc_setClimbInput;
        private _t = diag_tickTime;
        waitUntil { (_u getVariable ["agh_climbState", ""]) isEqualTo "CLIMBING_DOWN" || { diag_tickTime - _t > 3 } };
        private _n = [_u] call bk_m05_fire;
        private _st = [_u getVariable ["agh_climbState", ""], animationState _u];
        [_u, "none"] call agh_fnc_setClimbInput;
        [_n] + _st + [backpack _u]
    }, [_p1], 30] call skd_fnc_on;
    ["rounds fired, climb state, state", _r] call skd_fnc_evidence;
    [_r select 1, "==", "CLIMBING_DOWN", "p1 climbs down"] call skd_fnc_expect;
    [_r select 0, "==", 1, "the MX fires climbing down (CLB-03)"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 climbs down to the rope's bottom, lets go and retrieves the rope", {
    ["p1", {
        params ["_u"];
        [_u, agh_climb_hold get "lenMax", 4] call ((call skd_lib_backend_swing) get "toLen");
        [_u] call agh_fnc_letGo;
        [_u] call (call skd_lib_backend_rope get "stopKeepAlive");
        [_u] call (call skd_lib_backend_rope get "heal");
        true
    }, [_p1], 40] call skd_fnc_on;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
