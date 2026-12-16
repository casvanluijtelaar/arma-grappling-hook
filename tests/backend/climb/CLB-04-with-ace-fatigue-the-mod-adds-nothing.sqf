// @check CLB-04 With ACE advanced fatigue on, the game's stamina is off on the rope, the mod blocks nothing for stamina, and climbing takes no ACE reserve
// @tags backend backend-m05 backend-climb CLB-04 US-012 DEF-02
// @setups sp-cba-ace
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// With ACE, on the long rope down the stack of seven containers (docs/testing.md). ACE's advanced fatigue turns
// the game's stamina off for the player, so the rope states' stamina values do nothing (addons/anims). p1 climbs
// up 5 s: getStamina does not move, ACE's reserves do not fall, since ACE counts a climber who touches no
// ground as at rest (docs/climbing.md, "Stamina and load"), and with getStamina at 0 climbing up is still not
// refused (CLB-04, DEF-02).

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
["p1", "agh_refused"] call skd_fnc_record;

["p1 climbs up 5 s with ACE fatigue on: the game's stamina does not move and ACE's reserves do not fall", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _r = ["p1", {
        params ["_u", "_a"];
        private _s = call skd_lib_backend_swing;
        if !([_u, _a] call (_s get "getOn")) exitWith { [-1] };
        [_u, 12] call (_s get "toLen");
        private _reserves = { [missionNamespace getVariable ["ace_advanced_fatigue_ae1Reserve", -1], missionNamespace getVariable ["ace_advanced_fatigue_ae2Reserve", -1], missionNamespace getVariable ["ace_advanced_fatigue_anReserve", -1]] apply { round _x } };
        private _before = [getStamina _u, call _reserves];
        [_u, "up"] call agh_fnc_setClimbInput;
        [2.5] call (_s get "waitGame");
        private _ground = isTouchingGround _u;
        [2.5] call (_s get "waitGame");
        private _after = [getStamina _u, call _reserves, agh_climb_hold get "input", agh_climb_hold get "state"];
        [_u, "none"] call agh_fnc_setClimbInput;
        [missionNamespace getVariable ["ace_advanced_fatigue_enabled", false], isStaminaEnabled _u, _ground, _before, _after]
    }, [_p1, _a], 90] call skd_fnc_on;
    ["ACE fatigue on, game stamina on, touching the ground climbing, [stamina, ACE reserves ae1 ae2 an] before, [stamina, reserves, input, state] after 5 s", _r] call skd_fnc_evidence;
    _r params ["_ace", "_game", "_ground", "_before", "_after"];
    [[_ace, _game], "==", [true, false], "ACE fatigue is on and the game's stamina is off for p1"] call skd_fnc_expect;
    [[_after select 2, _after select 3], "==", ["up", "CLIMBING_UP"], "p1 still climbs up after 5 s"] call skd_fnc_expect;
    [(_after select 0) - (_before select 0), "~=", [0, 0.05], "the game's stamina does not move"] call skd_fnc_expect;
    private _fell = false;
    { if (_x >= 0 && { (_after select 1) select _forEachIndex < _x - 1 }) then { _fell = true } } forEach (_before select 1);
    [_fell, "==", false, "climbing takes no ACE reserve"] call skd_fnc_expect;
}] call skd_fnc_step;

["with getStamina at 0, climbing up, walking the wall and push off are not refused", {
    private _r = ["p1", {
        params ["_u"];
        private _s = call skd_lib_backend_swing;
        _u setStamina 0;
        [_u, "up"] call agh_fnc_setClimbInput;
        [1] call (_s get "waitGame");
        private _out = [getStamina _u, agh_climb_hold get "input", agh_climb_hold get "tired"];
        [_u, "none"] call agh_fnc_setClimbInput;
        _out
    }, [_p1], 30] call skd_fnc_on;
    ["stamina, climb up's input after 1 s, out of stamina", _r] call skd_fnc_evidence;
    [[_r select 1, _r select 2], "==", ["up", false], "climbing up is not refused for the game's stamina"] call skd_fnc_expect;
    [count (["p1", "agh_refused"] call skd_fnc_events), "==", 0, "nothing is refused"] call skd_fnc_expect;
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
