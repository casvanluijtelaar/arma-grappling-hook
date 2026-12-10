// @check ROPE-07 A rope whose anchor something else deletes comes down as broken: the holder falls, every machine drops it, and its hook lies at the foot of the face
// @tags backend backend-m03 backend-rope ROPE-07 US-050 C15
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// ROPE-07 and US-050 1 to 3 (docs/placed-rope.md, "A broken rope"). p1 places the short rope A, gets on
// from the top and climbs down 2 m. A script on the server deletes the anchor, as the engine, a mission or
// another mod might. p1 falls as on a let go; agh_ropeDown with "broken" reaches every machine with a
// player; the count is 0 on every machine; nothing of the rope is listed or drawn, and get on and retrieve
// are not offered where it hung; a missed hook with the placed hook lies at the foot of the face below the
// lip, and p1 takes it with the game's Take. Then a free rope B is deleted from p1's machine: the server
// takes it down as broken too.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _players = call (bk_rope get "players");
private _all = _players + (if ("hc1" in (call skd_fnc_machines)) then { ["hc1"] } else { [] });
[{ { deleteVehicle _x } forEach (allMissionObjects "agh_hook_holder") }, [], "server"] call skd_fnc_cleanup;

private _a = ["p1", "agh_placed_short", _scene get "onTopA", 180] call (bk_rope get "place");
private _lip = getPosASL _a;
[_players, "agh_ropeDown"] call skd_fnc_record;

["p1 gets on from the top and climbs down 2 m", {
    ["p1", { _this call agh_fnc_getOn; true }, [_p1, _a]] call skd_fnc_on;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", "OFF"]) isEqualTo "AT_TOP" }, "p1 is AT_TOP", 10, [_p1]] call skd_fnc_waitUntil;
    ["p1", { [_this select 0, "down", 2] call (call skd_lib_backend_rope get "climb"); _this call (call skd_lib_backend_rope get "keepAlive") }, [_p1]] call skd_fnc_on;
    ["server", { ((_this select 0) getVariable ["agh_holder", objNull]) isEqualTo (_this select 1) }, "p1 holds the rope on the server", 10, [_a, _p1]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["the server deletes the anchor: p1 falls, every machine drops the rope as broken", {
    private _z0 = ["p1", { (getPosASL (_this select 0)) select 2 }, [_p1]] call skd_fnc_on;
    deleteVehicle _a;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" && { isNil "agh_climb_hold" } }, "p1 is off the rope", 2, [_p1]] call skd_fnc_waitUntil;
    ["p1", { (_this select 1) - ((getPosASL (_this select 0)) select 2) >= 0.1 }, "p1 falls", 2, [_p1, _z0]] call skd_fnc_waitUntil;
    {
        private _ev = [_x, "agh_ropeDown", 5] call skd_fnc_waitEvent;
        [_ev select 1, "==", "broken", format ["%1 raises agh_ropeDown with broken", _x]] call skd_fnc_expect;
    } forEach _players;
    [_all, { missionNamespace getVariable ["agh_ropeCount", -1] }, "==", 0, "the count is 0 on every machine", 10] call skd_fnc_expectEach;
    [_players, { [count agh_rope_list, count agh_rope_drawn] }, "==", [0, 0], "no machine lists or draws the rope", 10] call skd_fnc_expectEach;
    [count (allMissionObjects "agh_anchor"), "==", 0, "no anchor is left on the server"] call skd_fnc_expect;
    ["p1", { [_this select 0] call (call skd_lib_backend_rope get "landed") }, "p1 lands", 20, [_p1]] call skd_fnc_waitUntil;
    ["p1", { _this call (call skd_lib_backend_rope get "stopKeepAlive"); _this call (call skd_lib_backend_rope get "heal") }, [_p1]] call skd_fnc_on;
}] call skd_fnc_step;

["the hook lies at the foot of the face as a missed hook, and p1 takes it", {
    ["server", {
        private _h = allMissionObjects "agh_hook_holder";
        count _h == 1 && { vectorMagnitude velocity (_h select 0) < 0.05 }
    }, "one missed hook comes to rest", 20] call skd_fnc_waitUntil;
    private _h = (allMissionObjects "agh_hook_holder") select 0;
    ["missed hook", [getPosASL _h, itemCargo _h, magazineCargo _h]] call skd_fnc_evidence;
    [itemCargo _h, "==", ["agh_placed_short"], "the missed hook holds the placed hook the rope came from"] call skd_fnc_expect;
    private _off = (getPosASL _h) vectorDiff _lip;
    [[_off select 0, _off select 1, 0] distance [0, 0, 0], "<", 3, "it lies within 3 m across the ground of the lip"] call skd_fnc_expect;
    [((getPosASL _h) select 2) - (_scene get "ground"), "<", 1, "it lies on the ground at the foot of the face"] call skd_fnc_expect;
    ["p1", getPosASL _h, 180] call skd_fnc_place;
    ["p1", { _this call (call skd_lib_backend_rope get "give") }, [_p1, []]] call skd_fnc_on;
    ["p1", { (_this select 0) action ["TakeItem", _this select 1, "agh_placed_short"]; true }, [_p1, _h]] call skd_fnc_on;
    ["p1", { "agh_placed_short" in items (_this select 0) }, "p1 takes the hook with the game's Take", 10, [_p1]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["a free rope deleted from p1's machine comes down as broken too", {
    private _b = ["p1", "agh_placed_short", _scene get "onTopB", 180] call (bk_rope get "place");
    ["p1", { deleteVehicle (_this select 0); true }, [_b]] call skd_fnc_on;
    [_all, { missionNamespace getVariable ["agh_ropeCount", -1] }, "==", 0, "the count is 0 again on every machine", 10] call skd_fnc_expectEach;
    [_players, { [count agh_rope_list, count agh_rope_drawn] }, "==", [0, 0], "no machine lists or draws rope B", 10] call skd_fnc_expectEach;
    {
        private _evs = [_x, "agh_ropeDown"] call skd_fnc_events;
        ["agh_ropeDown on " + _x, _evs] call skd_fnc_evidence;
        [count _evs, "==", 2, format ["%1 raised agh_ropeDown once for each rope", _x]] call skd_fnc_expect;
    } forEach _players;
    ["server", { count (allMissionObjects "agh_hook_holder") == 1 }, "rope B's hook lies as a missed hook", 10] call skd_fnc_waitUntil;
}] call skd_fnc_step;
