// @check CTL-02 Let go of the rope is in the scroll menu while on a rope, and choosing it drops the player from the short rope's top
// @tags backend backend-m00 backend-climb CTL-02 PR-09 US-009 US-064 CLB-02 US-024
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// CTL-02 and PR-09 (docs/placed-rope.md, "The items and the actions"). p1 places the short rope B, 15 m,
// which ends above the ground: every machine draws it hanging its whole length with no coil. p1 gets on
// from the top (AT_TOP). "Let go of the rope" is not offered before, is offered on the rope, drops p1 at
// once when chosen in the scroll menu, and is not offered after. The engine deals the fall's damage, which
// the mod does not define (CLB-02); the check keeps p1 alive to go on, reads the most damage the engine
// dealt, and heals p1, ACE's medical included.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _players = call (bk_rope get "players");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _b = ["p1", "agh_placed_short", _scene get "onTopB", 180] call (bk_rope get "place");

["rope B is 15 m and ends above the ground, drawn hanging its whole length on every machine", {
    private _topZ = (getPosASL _b) select 2;
    [_b getVariable ["agh_length", -1], "==", agh_ropeLengthShort, "the rope is the short length"] call skd_fnc_expect;
    [((_b getVariable ["agh_bottomASL", [0, 0, 0]]) select 2), "~=", [_topZ - agh_ropeLengthShort, 0.05], "the rope ends its length below the top"] call skd_fnc_expect;
    private _ref = [_b, _players] call (bk_rope get "expectDrawn");
    ([_ref, (_b getVariable "agh_bottomASL") select 2] call (bk_rope get "coil")) params ["_onBottom"];
    [_onBottom, "<=", 1, "the server's rope lays no coil"] call skd_fnc_expect;
    [((_ref select -1) select 2), "~=", [_topZ - agh_ropeLengthShort, 0.3], "the server's rope ends 15 m below the top"] call skd_fnc_expect;
}] call skd_fnc_step;

["Let go of the rope is not offered off the rope", {
    ["p1", { [_this select 0, "Let go of the rope"] call (call skd_lib_backend_rope get "offered") }, "==", false, "not offered", 10, [_p1]] call skd_fnc_expectOn;
}] call skd_fnc_step;

["p1 gets on from the top", {
    ["p1", { _this call agh_fnc_getOn; true }, [_p1, _b]] call skd_fnc_on;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", "OFF"]) isEqualTo "AT_TOP" }, "p1 is AT_TOP", 10, [_p1]] call skd_fnc_waitUntil;
    ["p1", { [_this select 0, "Let go of the rope"] call (call skd_lib_backend_rope get "offered") }, "==", true, "offered on the rope", 10, [_p1]] call skd_fnc_expectOn;
}] call skd_fnc_step;

["choosing Let go of the rope in the scroll menu drops p1 at once", {
    private _h = ["p1", { (getPosATL (_this select 0)) select 2 }, [_p1]] call skd_fnc_on;
    [_h, ">=", 15, "p1 lets go more than 15 m up"] call skd_fnc_expect;
    ["p1", { _this call (call skd_lib_backend_rope get "keepAlive") }, [_p1]] call skd_fnc_on;
    ["p1", _p1, "Let go of the rope"] call skd_fnc_useAction;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "OFF" }, "p1 is off the rope", 2, [_p1]] call skd_fnc_waitUntil;
    ["p1", { [_this select 0, "Let go of the rope"] call (call skd_lib_backend_rope get "offered") }, "==", false, "not offered after", 10, [_p1]] call skd_fnc_expectOn;
    ["p1", { [_this select 0] call (call skd_lib_backend_rope get "landed") }, "p1 lands", 15, [_p1]] call skd_fnc_waitUntil;
    private _landed = ["p1", { _this call (call skd_lib_backend_rope get "medState") }, [_p1]] call skd_fnc_on;
    ["p1's state on landing, before the heal", _landed] call skd_fnc_evidence;
    private _dmg = ["p1", { private _d = _this call (call skd_lib_backend_rope get "stopKeepAlive"); _this call (call skd_lib_backend_rope get "heal"); _d }, [_p1]] call skd_fnc_on;
    ["the engine's fall damage", _dmg] call skd_fnc_evidence;
    [_dmg, ">", 0, "the engine deals fall damage to a player who lets go 15 m up"] call skd_fnc_expect;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server frees the rope", 5, [_b]] call skd_fnc_waitUntil;
    private _awake = ["p1", { if !(lifeState (_this select 0) in ["HEALTHY", "INJURED"]) then { _this call (call skd_lib_backend_rope get "heal") }; lifeState (_this select 0) in ["HEALTHY", "INJURED"] }, "p1 is healed and awake", 15, [_p1]] call skd_fnc_tryWaitUntil;
    if (!_awake) then {
        ["p1's state when the heal gave up", ["p1", { _this call (call skd_lib_backend_rope get "medState") }, [_p1]] call skd_fnc_on] call skd_fnc_evidence;
    };
    [_awake, "==", true, "p1 is healed and awake"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 retrieves the rope from the top", {
    ["p1", _scene get "onTopB", 180] call skd_fnc_place;
    ["p1", _b] call (bk_rope get "retrieve");
}] call skd_fnc_step;
