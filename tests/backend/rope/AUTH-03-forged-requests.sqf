// @check AUTH-03 Forged and malformed rope requests from one player for another's unit change nothing, and each rope placed is paid for by one hook
// @tags backend backend-m00 backend-rope AUTH-01 AUTH-02 AUTH-03 PLC-01 RET-01 US-034
// @setups dedicated-two-cba dedicated-two-cba-ace
// @timeout 90

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// AUTH-02 and AUTH-03 (docs/placed-rope.md, "Requests and refusals"), toward US-034 1 to 3. With the long
// rope up, p1 sends the server functions requests naming p2's unit, with too few or too many arguments,
// and of the wrong types. None of them gets p2 on, takes the rope down or places a hook, and the server
// logs each malformed one. A dropped request shows nothing, so the check watches the rope for 5 s with a
// wait that must not succeed. The headless client's calls are backend/rope/AUTH-02-headless-client. Then p2, on
// a machine of its own, places a hook and takes it back with a full inventory, and the server settles both with p2's
// inventory: one hook for one rope, and one hook back.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _p2 = ["p2"] call skd_fnc_player;
private _a = ["p1", "agh_hook_long", _scene get "onTopA", 180] call (bk_rope get "place");
["p2", { _this call (call skd_lib_backend_rope get "give") }, [_p2, ["agh_hook_long"]]] call skd_fnc_on;
["p2", _scene get "onTopB", 180] call skd_fnc_place;

["p1 sends forged and malformed requests", {
    ["p1", {
        params ["_a", "_other"];
        [_other, _a] remoteExecCall ["agh_fnc_srvGetOn", 2];
        ["x"] remoteExecCall ["agh_fnc_srvGetOn", 2];
        [player] remoteExecCall ["agh_fnc_srvRetrieve", 2];
        [player, _a, 1] remoteExecCall ["agh_fnc_srvRetrieve", 2];
        [_other, _a] remoteExecCall ["agh_fnc_srvRetrieve", 2];
        [player, 5] remoteExecCall ["agh_fnc_srvPlace", 2];
        [_other, "agh_hook_long"] remoteExecCall ["agh_fnc_srvPlace", 2];
        [_other, "letGo"] remoteExecCall ["agh_fnc_srvLeave", 2];
        true
    }, [_a, _p2]] call skd_fnc_on;
}] call skd_fnc_step;

["nothing changes in 5 s: the rope stays free and up, p2 keeps its hook, no rope is placed", {
    private _changed = ["server", {
        params ["_a", "_u"];
        isNull _a || { !isNull (_a getVariable ["agh_holder", objNull]) } || { agh_ropeCount != 1 }
            || { count (allMissionObjects "agh_anchor") != 1 } || { !isNull (_u getVariable ["agh_onRope", objNull]) }
    }, "a request changed the rope", 5, [_a, _p2]] call skd_fnc_tryWaitUntil;
    [_changed, "==", false, "no request changed the rope, its holder or the count"] call skd_fnc_expect;
    ["p2", { ["agh_hook_long" in magazines (_this select 0), (_this select 0) getVariable ["agh_climbState", ""]] }, "==", [true, "OFF"],
        "p2 keeps its hook and is on no rope", 10, [_p2]] call skd_fnc_expectOn;
}] call skd_fnc_step;

["p1 retrieves the rope", {
    ["p1", { _this call (call skd_lib_backend_rope get "give") }, [_p1, []]] call skd_fnc_on;
    ["p1", _scene get "onTopA", 180] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;

["the server takes one hook for each rope p2 places", {
    private _seen = { params ["_n"]; ["server", { params ["_u", "_n"]; { _x == "agh_hook_long" } count magazines _u == _n }, format ["the server sees p2 with %1 hooks", _n], 10, [_p2, _n]] call skd_fnc_waitUntil };
    ["p2", { _this call (call skd_lib_backend_rope get "give") }, [_p2, ["agh_hook_long"]]] call skd_fnc_on;
    [1] call _seen;
    private _asked = ["p2", {
        params ["_u"];
        bk_asked = 0;
        bk_askUnit = _u;
        private _eh = addMissionEventHandler ["EachFrame", { bk_asked = bk_asked + 1; [bk_askUnit, "agh_hook_long"] call agh_fnc_placeHook }];
        private _t = diag_tickTime;
        waitUntil { diag_tickTime - _t > 1 };
        removeMissionEventHandler ["EachFrame", _eh];
        bk_asked
    }, [_p2]] call skd_fnc_on;
    ["requests to place sent", _asked] call skd_fnc_evidence;
    ["server", { allMissionObjects "agh_anchor" isNotEqualTo [] }, "p2's rope is up", 10] call skd_fnc_waitUntil;
    [0] call _seen;
    ["server", { count (allMissionObjects "agh_anchor") > 1 }, "a second rope", 2] call skd_fnc_tryWaitUntil;
    [[count (allMissionObjects "agh_anchor"), agh_ropeCount], "==", [1, 1], "one hook leaves one rope, and one is counted"] call skd_fnc_expect;
    [["p2", { { _x == "agh_hook_long" } count magazines (_this select 0) }, [_p2]] call skd_fnc_on, "==", 0, "and p2 has none"] call skd_fnc_expect;
}] call skd_fnc_step;

["p2 takes the rope back as it fills its inventory, and the hook is with p2 or at its feet", {
    private _b = (allMissionObjects "agh_anchor") select 0;
    [["p2", {
        params ["_u", "_b"];
        [_u, _b] call agh_fnc_retrieve;
        while { _u canAdd "FirstAidKit" } do { _u addItem "FirstAidKit" };
        _u canAdd "agh_hook_long"
    }, [_p2, _b]] call skd_fnc_on, "==", false, "p2 has no room left for it"] call skd_fnc_expect;
    ["server", { agh_ropeCount == 0 }, "the rope is down", 10] call skd_fnc_waitUntil;
    private _hooks = { ({ _x == "agh_hook_long" } count (["p2", { magazines (_this select 0) }, [_p2]] call skd_fnc_on)) + ({ "agh_hook_long" in magazineCargo _x } count (allMissionObjects "agh_hook_holder")) };
    ["server", { "agh_hook_long" in magazines (_this select 0) || { (allMissionObjects "agh_hook_holder") findIf { "agh_hook_long" in magazineCargo _x } >= 0 } }, "the hook is back", 10, [_p2]] call skd_fnc_waitUntil;
    ["p2", { "agh_hook_long" in magazines (_this select 0) || { (allMissionObjects "agh_hook_holder") findIf { "agh_hook_long" in magazineCargo _x } >= 0 } }, "p2 sees it", 10, [_p2]] call skd_fnc_waitUntil;
    [call _hooks, "==", 1, "one hook, neither lost nor doubled"] call skd_fnc_expect;
    ["p2", { params ["_u"]; while { "FirstAidKit" in items _u } do { _u removeItem "FirstAidKit" }; true }, [_p2]] call skd_fnc_on;
}] call skd_fnc_step;
