// @check US-008-3 A climber who switched weapons on the rope leaves it holding the weapon last held, by climbing over, reaching the ground or letting go
// @tags backend backend-m05 backend-climb US-008 CLB-09 CLB-08
// @setups sp-cba sp-cba-ace
// @timeout 300

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// US-008 3, CLB-09 (docs/climbing.md, "Weapons on the rope"). p1 gets on the long rope from the top with the MX
// in hand, switches to the P07 at the top and climbs over: it ends crouched on the top in the game's own
// crouching sidearm state, the P07 in hand (CLB-08). From the foot with the P07 in hand it switches to the MX,
// climbs down to the ground and stands with the MX in hand. Back on, it switches to the P07 and lets go a
// metre up, and lands holding the P07.

call skd_lib_backend_rope;
call skd_lib_backend_weapons;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
private _kit = ["p1", { [_this select 0] call (call skd_lib_backend_weapons get "kit") }, [_p1]] call skd_fnc_on;
["p1's rifle and sidearm", _kit] call skd_fnc_evidence;

["from the top, p1 switches to the P07 and climbs over: crouched on the top, the P07 in hand", {
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    private _r = ["p1", {
        params ["_u", "_a", "_rfl", "_pst"];
        private _k = call skd_lib_backend_weapons;
        private _s = call skd_lib_backend_swing;
        if !([_u, _rfl] call (_k get "take")) exitWith { ["not taken"] };
        if !([_u, _a] call (_s get "getOn")) exitWith { ["not on"] };
        if !([_u, _pst] call (_k get "take")) exitWith { ["not switched"] };
        [_u, ["agh_rope_pst"], 10] call (_k get "waitAnim");
        [_u] call agh_fnc_climbOver;
        private _over = "";
        private _t = diag_tickTime;
        waitUntil {
            if ((animationState _u) in ["agh_rope_over", "agh_rope_over_rfl"]) then { _over = animationState _u };
            ((_u getVariable ["agh_climbState", ""]) isEqualTo "OFF") || { diag_tickTime - _t > 15 }
        };
        [_over, animationState _u, currentWeapon _u, stance _u]
    }, [_p1, _a, _kit select 0, _kit select 1], 60] call skd_fnc_on;
    ["climb over state, end state, weapon, stance", _r] call skd_fnc_evidence;
    [count _r, "==", 4, "p1 got on and switched"] call skd_fnc_expect;
    _r params ["_over", "_end", "_w", "_stance"];
    [_over, "==", "agh_rope_over", "p1 climbs over in the mod's climb over state"] call skd_fnc_expect;
    [_end, "==", "amovpknlmstpsraswpstdnon", "p1 ends in the game's crouching sidearm state"] call skd_fnc_expect;
    [_w, "==", _kit select 1, "p1 holds the P07"] call skd_fnc_expect;
    [_stance, "==", "CROUCH", "p1 is crouched"] call skd_fnc_expect;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 5, [_a]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["from the foot, p1 switches to the MX, climbs down to the ground and stands holding it", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _r = ["p1", {
        params ["_u", "_a", "_rfl", "_pst"];
        private _k = call skd_lib_backend_weapons;
        private _s = call skd_lib_backend_swing;
        if !([_u, _pst] call (_k get "take")) exitWith { ["not taken"] };
        if !([_u, _a] call (_s get "getOn")) exitWith { ["not on"] };
        [_u, 17] call (_s get "toLen");
        if !([_u, _rfl] call (_k get "take")) exitWith { ["not switched"] };
        [_u, ["agh_rope_rfl"], 10] call (_k get "waitAnim");
        [_u, "down"] call agh_fnc_setClimbInput;
        private _t = diag_tickTime;
        waitUntil { ((_u getVariable ["agh_climbState", ""]) isEqualTo "OFF") || { diag_tickTime - _t > 30 } };
        [_u getVariable ["agh_climbState", ""], currentWeapon _u, stance _u]
    }, [_p1, _a, _kit select 0, _kit select 1], 90] call skd_fnc_on;
    ["climb state, weapon, stance", _r] call skd_fnc_evidence;
    [count _r, "==", 3, "p1 got on and switched"] call skd_fnc_expect;
    _r params ["_state", "_w", "_stance"];
    [_state, "==", "OFF", "p1 is off the rope"] call skd_fnc_expect;
    [_w, "==", _kit select 0, "p1 holds the MX"] call skd_fnc_expect;
    [_stance, "==", "STAND", "p1 stands"] call skd_fnc_expect;
}] call skd_fnc_step;

["back on, p1 switches to the P07 and lets go a metre up: it lands holding the P07", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _r = ["p1", {
        params ["_u", "_a", "_rfl", "_pst"];
        private _k = call skd_lib_backend_weapons;
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { ["not on"] };
        if !([_u, _pst] call (_k get "take")) exitWith { ["not switched"] };
        [_u, ["agh_rope_pst"], 10] call (_k get "waitAnim");
        [_u] call agh_fnc_letGo;
        private _t = diag_tickTime;
        waitUntil { [_u] call (call skd_lib_backend_rope get "landed") || { diag_tickTime - _t > 15 } };
        [currentWeapon _u, alive _u]
    }, [_p1, _a, _kit select 0, _kit select 1], 60] call skd_fnc_on;
    ["weapon, alive", _r] call skd_fnc_evidence;
    [count _r, "==", 2, "p1 got on and switched"] call skd_fnc_expect;
    [_r select 0, "==", _kit select 1, "p1 lands holding the P07"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 retrieves the rope", {
    ["p1", { [_this select 0] call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
