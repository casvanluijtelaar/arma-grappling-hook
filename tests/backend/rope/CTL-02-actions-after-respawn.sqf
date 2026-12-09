// @check CTL-02 A player who respawns has the mod's five scroll-menu actions on the new unit, offered where they apply, after dying off a rope and on one
// @tags backend backend-m00 backend-rope CTL-02 C6
// @setups dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 150

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// C6 and CTL-02 (docs/placed-rope.md, "The items and the actions"): the actions are added again on every
// unit change, a respawn included. The engine hands a respawned unit the variables of the unit that died,
// so the new unit must get its actions and a climb state OFF all the same. p1 dies off a rope and
// respawns; then p1 gets on a rope, dies on it and respawns. Each time the new unit carries the five
// actions, place hook is offered while it carries a placed hook, and get on is offered at a rope in reach.
// The mission Shakedown generates respawns a player on a dedicated server, so the check runs there.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
private _titles = ["Place hook (15 m)", "Place hook (30 m)", "Get on rope", "Retrieve rope", "Let go of the rope"];

// p1 dies and the mission respawns it; returns the new unit once it is p1's player and alive.
private _respawn = {
    private _old = ["p1"] call skd_fnc_player;
    ["p1", { (_this select 0) setDamage 1; true }, [_old]] call skd_fnc_on;
    ["p1", { player isNotEqualTo (_this select 0) && { alive player } }, "p1 respawns in a new unit", 30, [_old]] call skd_fnc_waitUntil;
    private _new = ["p1", { player }] call skd_fnc_on;
    [[isNull _new, _new isEqualTo _old], "==", [false, false], "p1's player is the new unit"] call skd_fnc_expect;
    _new
};

// The new unit carries the five actions, a climb state OFF and no rope, and place hook is offered with
// the long placed hook in its inventory.
private _expectActions = {
    params ["_u"];
    ["p1", {
        private _u = _this select 0;
        private _have = (actionIDs _u) apply { (_u actionParams _x) select 0 };
        (_this select 1) select { !(_x in _have) }
    }, "==", [], "the respawned unit carries the five actions", 10, [_u, _titles]] call skd_fnc_expectOn;
    ["p1", { [(_this select 0) getVariable ["agh_climbState", ""], isNil "agh_climb_hold"] }, "==", ["OFF", true],
        "the respawned unit is off any rope", 10, [_u]] call skd_fnc_expectOn;
    [["server", "p1"], { isNull ((_this select 0) getVariable ["agh_onRope", objNull]) }, "==", true,
        "the respawned unit holds no rope (agh_onRope)", 10, [_u]] call skd_fnc_expectEach;
    ["p1", { _this call (call skd_lib_backend_rope get "give") }, [_u, ["agh_placed_long"]]] call skd_fnc_on;
    ["p1", { [_this select 0, "Place hook (30 m)"] call (call skd_lib_backend_rope get "offered") }, "==", true,
        "place hook is offered on the respawned unit", 10, [_u]] call skd_fnc_expectOn;
};

["p1 dies off a rope and respawns with the five actions", {
    private _u = call _respawn;
    [_u] call _expectActions;
}] call skd_fnc_step;

["p1 gets on a rope, dies on it, and respawns with the five actions, off the rope that is freed", {
    private _b = ["p1", "agh_placed_short", _scene get "onTopB", 180] call (bk_rope get "place");
    private _p1 = ["p1"] call skd_fnc_player;
    ["p1", { _this call agh_fnc_getOn; true }, [_p1, _b]] call skd_fnc_on;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", "OFF"]) isEqualTo "AT_TOP" }, "p1 is AT_TOP", 10, [_p1]] call skd_fnc_waitUntil;
    private _u = call _respawn;
    [_u] call _expectActions;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server frees the rope", 10, [_b]] call skd_fnc_waitUntil;
    ["p1", _scene get "onTopB", 180] call skd_fnc_place;
    ["p1", { [_this select 0, "Get on rope"] call (call skd_lib_backend_rope get "offered") }, "==", true,
        "get on is offered to the respawned unit at the rope", 10, [_u]] call skd_fnc_expectOn;
    ["p1", _b] call (bk_rope get "retrieve");
}] call skd_fnc_step;

["the unit that respawned off the rope places a hook", {
    private _a = ["p1", "agh_placed_short", _scene get "onTopA", 180] call (bk_rope get "place");
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
