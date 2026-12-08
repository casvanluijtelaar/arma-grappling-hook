// @check AUTH-02 A headless client's calls of the client functions for a player's unit change nothing
// @tags backend backend-m00 backend-rope AUTH-02 PLAT-01 PLAT-05 US-034
// @setups dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 90

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// AUTH-02 and PLAT-05 (docs/placed-rope.md, "Requests and refusals"). With the long rope up and p1 at the
// lip with a placed hook, the headless client calls the client functions for p1's unit: get on, retrieve
// and place. It runs no player code, and none of the calls gets p1 on, takes the rope down or places a
// hook. A dropped call shows nothing, so the check watches the rope for 5 s with a wait that must not
// succeed. The forged requests of one player for another's unit are backend/rope/AUTH-03-forged-requests.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
["p1", { _this call (call skd_lib_backend_rope get "give") }, [_p1, ["agh_placed_long"]]] call skd_fnc_on;
["p1", _scene get "onTopB", 180] call skd_fnc_place;

["the headless client calls the client functions for p1's unit", {
    private _hc = ["hc1", {
        params ["_a", "_u"];
        [_u, _a] call agh_fnc_getOn;
        [_u, _a] call agh_fnc_retrieve;
        [_u, "agh_placed_long"] call agh_fnc_placeHook;
        [hasInterface, count agh_rope_list, isNil "agh_climb_hold"]
    }, [_a, _p1]] call skd_fnc_on;
    [_hc, "==", [false, 0, true], "the headless client has no interface, lists no rope and holds no one"] call skd_fnc_expect;
}] call skd_fnc_step;

["nothing changes in 5 s: the rope stays free and up, p1 keeps its hook, no rope is placed", {
    private _changed = ["server", {
        params ["_a", "_u"];
        isNull _a || { !isNull (_a getVariable ["agh_holder", objNull]) } || { agh_ropeCount != 1 }
            || { count (allMissionObjects "agh_anchor") != 1 } || { !isNull (_u getVariable ["agh_onRope", objNull]) }
    }, "a call changed the rope", 5, [_a, _p1]] call skd_fnc_tryWaitUntil;
    [_changed, "==", false, "no call changed the rope, its holder or the count"] call skd_fnc_expect;
    ["p1", { ["agh_placed_long" in items (_this select 0), (_this select 0) getVariable ["agh_climbState", ""]] }, "==", [true, "OFF"],
        "p1 keeps its hook and is on no rope", 10, [_p1]] call skd_fnc_expectOn;
}] call skd_fnc_step;

["p1 retrieves the rope", {
    ["p1", { _this call (call skd_lib_backend_rope get "give") }, [_p1, []]] call skd_fnc_on;
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
