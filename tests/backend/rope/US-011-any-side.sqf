// @check US-011 A player of another side sees a rope, gets on it, climbs over at the top, and the rope stays up and free
// @tags backend backend-m03 backend-rope US-011 ROPE-04 ROPE-05 PLC-02
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 90

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// US-011 1 to 3, ROPE-04, ROPE-05 and PLC-02 (docs/multiplayer.md, "Any player of any side"). p1, of the
// BLUFOR side, places the short rope B at the top's lip, then joins an OPFOR group: as an enemy of the side
// that placed it, p1 still lists and draws the rope as the server, gets on from the top with the scroll
// menu, and climbs over at the top. The rope stays up and free, and p1 retrieves it. That the rope stays
// when its placer leaves the mission is backend/rope/US-029-holder-leaves.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _b = ["p1", "agh_placed_short", _scene get "onTopB", 180] call (bk_rope get "place");
[{ if (side group player isNotEqualTo west) then { [player] joinSilent (createGroup west) } }, [], "p1"] call skd_fnc_cleanup;

["p1 joins OPFOR and still has the rope as the server", {
    ["p1", { [player] joinSilent (createGroup east); str (side group player) }, "==", "EAST", "p1 is of OPFOR", 5] call skd_fnc_expectOn;
    [_b, ["p1"]] call (bk_rope get "expectAgree");
    [_b, ["p1"]] call (bk_rope get "expectDrawn");
}] call skd_fnc_step;

["p1, of OPFOR, gets on from the top with the scroll menu and climbs over", {
    ["p1", _scene get "onTopB", 180] call skd_fnc_place;
    private _pos = ["p1", { getPosASL player }] call skd_fnc_on;
    ["server", { ((getPosASL (_this select 0)) distance (_this select 1)) < 1 }, "the server has p1 on the top", 10, [_p1, _pos]] call skd_fnc_waitUntil;
    ["p1", _p1, "Get on rope"] call skd_fnc_useAction;
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "AT_TOP" }, "p1 is AT_TOP", 10] call skd_fnc_waitUntil;
    ["p1", { [player] call agh_fnc_climbOver; true }] call skd_fnc_on;
    ["p1", { (player getVariable ["agh_climbState", ""]) isEqualTo "OFF" && { isNil "agh_climb_hold" } }, "p1 has climbed over", 15] call skd_fnc_waitUntil;
    ["p1", { ((getPosASL player) select 2) > (_this select 0) - 0.3 }, "p1 is on the top", 5, [_scene get "topZ"]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["the rope stays up and free, and p1 retrieves it", {
    private _left = ["server", { isNull (_this select 0) || { agh_ropeCount != 1 } || { !isNull ((_this select 0) getVariable ["agh_holder", objNull]) } },
        "the rope changed", 3, [_b]] call skd_fnc_tryWaitUntil;
    [_left, "==", false, "the rope stays up and free after the climb over"] call skd_fnc_expect;
    [_b, ["p1"]] call (bk_rope get "expectAgree");
    ["p1", _scene get "onTopB", 180] call skd_fnc_place;
    ["p1", _b] call (bk_rope get "retrieve");
}] call skd_fnc_step;
