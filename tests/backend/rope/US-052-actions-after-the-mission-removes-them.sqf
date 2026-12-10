// @check US-052 The mod's actions come back once each after a mission removes all or one of the player's actions, and work with the commanding menu hidden
// @tags backend backend-m03 backend-rope US-052 CTL-03 C6
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 90

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// US-052 1 and 2 and CTL-03 (docs/multiplayer.md, "Actions"). p1's machine runs removeAllActions on p1's
// unit, as a mission's script may: within 3 s the unit carries each of the mod's 12 actions once again,
// and place hook is offered with a placed hook. Then one action is removed by its id: all 12 are back,
// none twice. With the commanding menu hidden, p1 places a rope, gets on with the scroll menu, a mission's
// removeAllActions while p1 hangs takes "Let go of the rope" away and it comes back, and p1 lets go with
// it; the let go key works too; then p1 retrieves the rope with the scroll menu.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
[{ showCommandingMenu "" }, [], "p1"] call skd_fnc_cleanup;

// The titles of the mod's actions p1's unit carries, each with how many times.
private _count = {
    ["p1", {
        private _have = (actionIDs player) apply { (player actionParams _x) select 0 };
        private _mod = (player getVariable ["agh_rope_actions", [objNull, []]]) select 1;
        _mod = _mod + ((player getVariable ["agh_climb_actions", [objNull, []]]) select 1);
        [count _mod, _mod select { (player actionParams _x) isEqualTo [] }]
    }] call skd_fnc_on
};

// Condition on p1: the unit carries the 12 titles of the mod's actions, each exactly once.
private _once = {
    private _t = (actionIDs player) apply { (player actionParams _x) select 0 };
    private _mod = ["Place hook (15 m)", "Place hook (30 m)", "Get on rope", "Retrieve rope", localize "STR_agh_climb_actionLetGo",
        localize "STR_agh_climb_actionClimbOver", localize "STR_agh_climb_actionClimbUp", localize "STR_agh_climb_actionClimbDown",
        localize "STR_agh_climb_actionSlide", localize "STR_agh_climb_actionMoveLeft", localize "STR_agh_climb_actionMoveRight",
        localize "STR_agh_climb_actionPushOff"];
    (_mod findIf { private _m = _x; ({ _x isEqualTo _m } count _t) != 1 }) < 0
};

["the mod's actions as the session starts", {
    private _n = call _count;
    ["actions at the start", ["p1", { (actionIDs player) apply { (player actionParams _x) select 0 } }] call skd_fnc_on] call skd_fnc_evidence;
    [_n, "==", [12, []], "p1's unit carries the mod's 12 actions"] call skd_fnc_expect;
}] call skd_fnc_step;

["the mission removes all actions: each comes back once within 3 s", {
    ["p1", { removeAllActions player; actionIDs player }, "==", [], "removeAllActions leaves p1's unit with none", 5] call skd_fnc_expectOn;
    ["p1", _once, "the 12 actions are back, each once", 3] call skd_fnc_waitUntil;
    ["p1", { _this call (call skd_lib_backend_rope get "give") }, [_p1, ["agh_placed_short"]]] call skd_fnc_on;
    ["p1", { [player, "Place hook (15 m)"] call (call skd_lib_backend_rope get "offered") }, "==", true, "place hook is offered", 5] call skd_fnc_expectOn;
}] call skd_fnc_step;

["the mission removes one action: all 12 are back, none twice", {
    ["p1", {
        private _id = (actionIDs player) select { ((player actionParams _x) select 0) isEqualTo "Get on rope" };
        player removeAction (_id select 0);
        true
    }] call skd_fnc_on;
    ["p1", _once, "the 12 actions are back, each once", 3] call skd_fnc_waitUntil;
    [call _count, "==", [12, []], "the marks name the 12 actions the unit carries"] call skd_fnc_expect;
}] call skd_fnc_step;

["with the commanding menu hidden, p1 gets on, loses its actions on the rope, lets go and retrieves with the menu", {
    private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
    ["p1", { showCommandingMenu ""; true }] call skd_fnc_on;
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    private _pos = ["p1", { getPosASL player }] call skd_fnc_on;
    ["server", { ((getPosASL (_this select 0)) distance (_this select 1)) < 1 }, "the server has p1 on the top", 10, [_p1, _pos]] call skd_fnc_waitUntil;
    ["p1", _p1, "Get on rope"] call skd_fnc_useAction;
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "AT_TOP" }, "p1 is AT_TOP", 10] call skd_fnc_waitUntil;
    ["p1", { removeAllActions player; true }] call skd_fnc_on;
    ["p1", { [player, "Let go of the rope"] call (call skd_lib_backend_rope get "offered") }, "p1 is offered let go again", 3] call skd_fnc_waitUntil;
    // Climb down to 2 m above the ground first, so the let go is a short fall.
    ["p1", { [player, "slide", ((getPosASL player) select 2) - (_this select 0) - 2, 20] call (call skd_lib_backend_rope get "climb"); true }, [_scene get "ground"]] call skd_fnc_on;
    ["p1", _p1, "Let go of the rope"] call skd_fnc_useAction;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free after the menu's let go", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 lands", 10] call skd_fnc_waitUntil;
    ["p1", { _this call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _pos2 = ["p1", { getPosASL player }] call skd_fnc_on;
    ["server", { ((getPosASL (_this select 0)) distance (_this select 1)) < 1 }, "the server has p1 at the foot", 10, [_p1, _pos2]] call skd_fnc_waitUntil;
    ["p1", { _this call agh_fnc_getOn; true }, [_p1, _a]] call skd_fnc_on;
    ["p1", { !isNil "agh_climb_hold" }, "p1 is on the rope again", 10] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_letGo"] call skd_fnc_pressKey;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free after the let go key", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 10] call skd_fnc_waitUntil;
    ["p1", { [player, []] call (call skd_lib_backend_rope get "give"); true }] call skd_fnc_on;
    ["p1", _p1, "Retrieve rope"] call skd_fnc_useAction;
    ["p1", { "agh_placed_long" in items player }, "p1 has the hook back", 10] call skd_fnc_waitUntil;
    ["server", { isNull (_this select 0) && { agh_ropeCount == 0 } }, "the rope is gone", 10, [_a]] call skd_fnc_waitUntil;
}] call skd_fnc_step;
