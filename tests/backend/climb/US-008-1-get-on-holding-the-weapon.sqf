// @check US-008-1 Getting on with the rifle or the sidearm in hand keeps it up in hand, holding still and climbing
// @tags backend backend-m05 backend-climb US-008 CLB-03 CLB-09
// @setups sp-cba sp-cba-ace
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// US-008 1, CLB-09 (docs/climbing.md, "Weapons on the rope"). On the stack of containers p1 places the long rope
// and gets on from the foot with the MX in hand: holding at rest it is in the mod's rifle state, agh_rope_rfl,
// the MX in hand; climbing up it is in a pace of agh_rope_up_rfl, which keeps the MX up as holding still does. It
// lets go and lands holding the MX. The same with the P07: agh_rope_pst at rest, a pace of agh_rope_up_pst
// climbing. In both climbing states the game lets the weapon fire (disableWeapons 0).

call skd_lib_backend_rope;
call skd_lib_backend_weapons;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
private _kit = ["p1", { [_this select 0] call (call skd_lib_backend_weapons get "kit") }, [_p1]] call skd_fnc_on;
["p1's rifle and sidearm", _kit] call skd_fnc_evidence;

// [unit, anchor, weapon] on p1: takes the weapon, gets on from the foot, climbs to 16 m of rope above the
// hands, its feet about a metre above the ground, and waits at rest; reads the state and the weapon; climbs up
// until it is in a climbing state, reads it and the weapon, and stops; lets go and waits until it lands.
// Returns [state at rest, weapon at rest, state climbing, weapon climbing, weapon after landing, whether the
// climbing state blocks the weapon].
private _run = {
    params ["_u", "_a", "_w"];
    private _k = call skd_lib_backend_weapons;
    private _s = call skd_lib_backend_swing;
    if !([_u, _w] call (_k get "take")) exitWith { ["not taken"] };
    if !([_u, _a] call (_s get "getOn")) exitWith { ["not on"] };
    [_u, 16] call (_s get "toLen");
    private _rest = [_u, ["agh_rope_rfl", "agh_rope_pst"], 5] call (_k get "waitAnim");
    private _wRest = currentWeapon _u;
    [_u, "up"] call agh_fnc_setClimbInput;
    private _paced = flatten (["agh_rope_up", "agh_rope_up_rfl", "agh_rope_up_pst"] apply { private _m = _x; (_k get "paces") apply { _m + "_" + _x } });
    private _climbed = [_u, _paced, 5] call (_k get "waitAnim");
    private _blocked = getNumber (configFile >> "CfgMovesMaleSdr" >> "States" >> _climbed >> "disableWeapons");
    // The move without its pace, which agh_fnc_holdAnim picks from the climb's speed.
    if (_climbed in _paced) then { _climbed = _climbed select [0, count _climbed - 4] };
    private _wClimb = currentWeapon _u;
    [_u, "none"] call agh_fnc_setClimbInput;
    [_u] call agh_fnc_letGo;
    private _t = diag_tickTime;
    waitUntil { [_u] call (call skd_lib_backend_rope get "landed") || { diag_tickTime - _t > 15 } };
    [_rest, _wRest, _climbed, _wClimb, currentWeapon _u, _blocked]
};

["with the MX in hand p1 gets on, holds it up at rest and climbing, and lands holding it", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _r = ["p1", _run, [_p1, _a, _kit select 0], 90] call skd_fnc_on;
    ["state and weapon at rest, climbing, after landing", _r] call skd_fnc_evidence;
    [count _r, "==", 6, "p1 took the MX and got on"] call skd_fnc_expect;
    _r params ["_rest", "_wRest", "_climbed", "_wClimb", "_wLanded", "_blocked"];
    [_blocked, "==", 0, "climbing, the weapon in hand can fire"] call skd_fnc_expect;
    [_rest, "==", "agh_rope_rfl", "at rest p1 is in the mod's rifle state"] call skd_fnc_expect;
    [_wRest, "==", _kit select 0, "at rest the MX is in hand"] call skd_fnc_expect;
    [_climbed, "==", "agh_rope_up_rfl", "climbing p1 is in the mod's climbing state with the rifle up"] call skd_fnc_expect;
    [_wClimb, "==", _kit select 0, "climbing the MX is still the weapon in hand"] call skd_fnc_expect;
    [_wLanded, "==", _kit select 0, "p1 lands holding the MX"] call skd_fnc_expect;
}] call skd_fnc_step;

["with the P07 in hand p1 gets on, holds it up at rest and climbing, and lands holding it", {
    ["p1", { [_this select 0] call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _r = ["p1", _run, [_p1, _a, _kit select 1], 90] call skd_fnc_on;
    ["state and weapon at rest, climbing, after landing", _r] call skd_fnc_evidence;
    [count _r, "==", 6, "p1 took the P07 and got on"] call skd_fnc_expect;
    _r params ["_rest", "_wRest", "_climbed", "_wClimb", "_wLanded", "_blocked"];
    [_blocked, "==", 0, "climbing, the weapon in hand can fire"] call skd_fnc_expect;
    [_rest, "==", "agh_rope_pst", "at rest p1 is in the mod's sidearm state"] call skd_fnc_expect;
    [_wRest, "==", _kit select 1, "at rest the P07 is in hand"] call skd_fnc_expect;
    [_climbed, "==", "agh_rope_up_pst", "climbing p1 is in the mod's climbing state with the sidearm up"] call skd_fnc_expect;
    [_wClimb, "==", _kit select 1, "climbing the P07 is still the weapon in hand"] call skd_fnc_expect;
    [_wLanded, "==", _kit select 1, "p1 lands holding the P07"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 retrieves the rope", {
    ["p1", { [_this select 0] call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
