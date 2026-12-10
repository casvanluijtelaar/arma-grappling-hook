// @check US-057 A player who joins late sees a climber climb up without jumps and stop where the climber stops, and uses the rope from the scroll menu
// @tags backend backend-m03 backend-climb US-057 US-046 US-030 MP-06 PLAT-08
// @setups dedicated-late-cba dedicated-late-cba-ace
// @timeout 180

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// US-057 1 to 3, US-046 3 and US-030 3 (docs/multiplayer.md, "What a watcher sees"). Waits on another
// machine (DEF-07). p1 gets on the long rope A from the foot of the face; then p2 joins. p2 records, every
// frame, where it draws p1's unit while p1 climbs 2 m up and holds: no move from one frame to the next is
// longer than 0.25 m, the unit never goes back down more than 0.05 m on the way up, and once p1 is at rest
// p2 draws p1 within 0.1 m of where p1's own machine has it. p1 lets go; p2 gets on with the scroll menu,
// lets go, and retrieves the rope with it.

call skd_lib_backend_rope;
[["p1"]] call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");

["p1 gets on from the foot of the face, and p2 joins", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    private _pos = ["p1", { getPosASL player }] call skd_fnc_on;
    ["server", { ((getPosASL (_this select 0)) distance (_this select 1)) < 1 }, "the server has p1 at the foot", 10, [_p1, _pos]] call skd_fnc_waitUntil;
    ["p1", { _this call agh_fnc_getOn; true }, [_p1, _a]] call skd_fnc_on;
    ["p1", { !isNil "agh_climb_hold" && { agh_climb_hold get "atRest" } }, "p1 hangs at rest", 15] call skd_fnc_waitUntil;
    ["p2"] call skd_fnc_join;
    ["p2", { !isNull player && { alive player } && { !isNil { (_this select 0) getVariable "agh_ropeDrawn" } } }, "p2 is in the game and draws the rope", 60, [_a]] call skd_fnc_waitUntil;
    [{ call (call skd_lib_backend_rope get "watchStop") }, [], "p2"] call skd_fnc_cleanup;
    [_a, ["p2"]] call (bk_rope get "expectAgree");
    [_a, ["p2"], true] call (bk_rope get "expectDrawn");
}] call skd_fnc_step;

["p1 climbs 2 m up and holds; p2 sees it smoothly and stop where p1 stops", {
    ["p2", { _this call (call skd_lib_backend_rope get "watchStart") }, [_p1]] call skd_fnc_on;
    ["p1", { [player, "up", 2, 25] call (call skd_lib_backend_rope get "climb"); true }, [], 30] call skd_fnc_on;
    ["p1", { agh_climb_hold get "atRest" }, "p1 is at rest after the climb", 15] call skd_fnc_waitUntil;
    private _own = ["p1", { getPosASL player }] call skd_fnc_on;
    ["p2", { ((getPosASLVisual (_this select 0)) distance (_this select 1)) < 0.1 }, "p2 draws p1 where p1 stops", 5, [_p1, _own]] call skd_fnc_waitUntil;
    private _log = ["p2", { call (call skd_lib_backend_rope get "watchStop") }] call skd_fnc_on;
    private _j = [_log, true] call (bk_rope get "watchJumps");
    ["p2 sees: longest frame step, back down, frames", _j] call skd_fnc_evidence;
    [_j select 0, "<=", 0.25, "p2 sees no jump"] call skd_fnc_expect;
    [_j select 1, "<=", 0.05, "p2 sees no move back down"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 lets go; p2 gets on, lets go and retrieves the rope from the scroll menu", {
    ["p1", { _this call (call skd_lib_backend_rope get "keepAlive"); [player] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { _this call (call skd_lib_backend_rope get "stopKeepAlive"); _this call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
    ["p1", _scene get "open", 0] call skd_fnc_place;
    private _p2 = ["p2"] call skd_fnc_player;
    ["p2", _scene get "belowA", 0] call skd_fnc_place;
    private _pos = ["p2", { getPosASL player }] call skd_fnc_on;
    ["server", { ((getPosASL (_this select 0)) distance (_this select 1)) < 1 }, "the server has p2 at the foot", 10, [_p2, _pos]] call skd_fnc_waitUntil;
    ["p2", _p2, "Get on rope"] call skd_fnc_useAction;
    ["server", { ((_this select 0) getVariable ["agh_holder", objNull]) isEqualTo (_this select 1) }, "p2 holds the rope", 10, [_a, _p2]] call skd_fnc_waitUntil;
    ["p2", _p2, "Let go of the rope"] call skd_fnc_useAction;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free again", 10, [_a]] call skd_fnc_waitUntil;
    ["p2", { [player] call (call skd_lib_backend_rope get "landed") }, "p2 stands", 10] call skd_fnc_waitUntil;
    ["p2", { [player, []] call (call skd_lib_backend_rope get "give"); true }] call skd_fnc_on;
    ["p2", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
