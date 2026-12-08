// @check CLB-02 A let go 15 m up deals the game's own fall damage from that point
// @tags backend backend-m00 backend-climb CLB-02 US-064 US-009
// @setups sp-cba sp-cba-ace
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// CLB-02, toward US-064 2: the mod defines no fall of its own. Two riflemen of p1's class: one gets on from
// the top, climbs down to 15 m, holds and lets go; it is read and removed, and the other is put at rest at
// the same point and falls as the game makes it. The engine deals damage in both falls, and the most it
// deals each is within 0.1, or 10 %, of the other's. Whether they die is the game's, ACE's medical with
// ACE, and is kept as evidence. p1 waits on the top, 4 m from the line, since a rifleman that lands on a
// player takes no fall damage.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
private _ground = _scene get "ground";
["p1", (_scene get "onTopA") vectorAdd [4, 0, 0], 180] call skd_fnc_place;

private _men = ["two riflemen of p1's class, holding still, their damage traced", {
    private _men = [1, 2] apply { [typeOf _p1, [1010 + _x * 3, 1000, getTerrainHeightASL [1010 + _x * 3, 1000]], 0] call skd_fnc_create };
    {
        private _s = _x;
        { _s disableAI _x } forEach ["MOVE", "PATH", "TARGET", "AUTOTARGET", "FSM"];
        _s setVariable ["bk_dmg", 0];
        _s addEventHandler ["HandleDamage", { params ["_s", "", "_d"]; _s setVariable ["bk_dmg", (_s getVariable ["bk_dmg", 0]) max _d]; nil }];
    } forEach _men;
    _men
}] call skd_fnc_step;
_men params ["_s1", "_s2"];

private _p15 = ["the first gets on from the top, climbs down to 15 m and lets go", {
    [_s1, _scene get "onTopA", 180] call skd_fnc_place;
    [_s1, _a] call agh_fnc_getOn;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", "OFF"]) isEqualTo "AT_TOP" }, "the rifleman is AT_TOP", 10, [_s1]] call skd_fnc_waitUntil;
    ["p1", { [_this select 0, "down", (((getPosASL (_this select 0)) select 2) - (_this select 1)) - 15] call (call skd_lib_backend_rope get "climb") }, [_s1, _ground], 30] call skd_fnc_on;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "HOLDING" }, "the rifleman holds", 5, [_s1]] call skd_fnc_waitUntil;
    private _p = getPosASL _s1;
    [(_p select 2) - _ground, "~=", [15, 0.1], "the rifleman is 15 m up"] call skd_fnc_expect;
    _s1 setVariable ["bk_dmg", 0];
    [_s1] call agh_fnc_letGo;
    ["p1", { [_this select 0] call (call skd_lib_backend_rope get "landed") }, "the rifleman lands", 15, [_s1]] call skd_fnc_waitUntil;
    ["let go", [_s1 getVariable ["bk_dmg", -1], alive _s1, lifeState _s1]] call skd_fnc_evidence;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server frees the rope", 5, [_a]] call skd_fnc_waitUntil;
    _p
}] call skd_fnc_step;

["the second falls from the same point as the game makes it, and the damage is the same", {
    private _dLetGo = _s1 getVariable ["bk_dmg", -1];
    deleteVehicle _s1;
    _s2 setVariable ["bk_dmg", 0];
    _s2 setDir 0;
    _s2 setPosASL _p15;
    _s2 setVelocity [0, 0, 0];
    ["p1", { [_this select 0] call (call skd_lib_backend_rope get "landed") }, "the second rifleman lands", 15, [_s2]] call skd_fnc_waitUntil;
    private _dGame = _s2 getVariable ["bk_dmg", -2];
    ["game fall", [_dGame, alive _s2, lifeState _s2]] call skd_fnc_evidence;
    [_dGame, ">", 0, "the game's fall from 15 m deals damage"] call skd_fnc_expect;
    [_dLetGo, "~=", [_dGame, 0.1 max (0.1 * _dGame)], "the let go deals the game's own fall damage"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 retrieves the rope from the top", {
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
