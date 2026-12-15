// @check US-034 A client's forged and malformed requests, for the rope it holds and for units of the server and the headless client, change nothing and raise no script error
// @tags backend backend-m03 backend-rope US-034 AUTH-01 AUTH-02 AUTH-03 AUTH-07 AUTH-09 RET-02
// @setups dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 120

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// US-034 1 to 4 on the machines this machine runs (docs/multiplayer.md, "Requests"). p1 places the long
// rope A and gets on from the top. A soldier is made on the server and one on the headless client, each
// local there. From p1's machine, a modified client's requests reach the server: retrieve of the rope p1
// holds, which the rules refuse with taken; get on, retrieve, place, leave and height for the two
// soldiers, which are not local to p1's machine, and a rope state for them through the server and straight to
// the other machines; and requests with too few, too many or wrong arguments,
// and none at all. For 5 s nothing changes: p1 still holds the rope, the count is 1, neither soldier is on
// a rope, no other rope is up; p1 and the headless client read the rope as the server; no machine raises a
// script error (Shakedown fails the check on one). The round reads the server's AGH|refused lines with
// shakedown logs. The same from one player for another player's unit is backend/rope/AUTH-03-forged-requests
// (DEF-07).

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
private _srvU = (createGroup west) createUnit ["B_Soldier_F", ASLToAGL ((_scene get "belowA") vectorAdd [2, -2, 0]), [], 0, "CAN_COLLIDE"];
[{ deleteVehicle (_this select 0) }, [_srvU], "server"] call skd_fnc_cleanup;
// The headless client hands back the soldier's net id: the soldier reaches the server a moment after
// it is made, so the server looks it up until it has it.
private _hcId = ["hc1", {
    private _u = (createGroup west) createUnit ["B_Soldier_F", ASLToAGL ((_this select 0) vectorAdd [-2, -2, 0]), [], 0, "CAN_COLLIDE"];
    bk_hcU = _u;
    netId _u
}, [_scene get "belowA"]] call skd_fnc_on;
[{ if (!isNil "bk_hcU") then { deleteVehicle bk_hcU } }, [], "hc1"] call skd_fnc_cleanup;
["server", { !isNull objectFromNetId (_this select 0) }, "the server has the headless client's soldier", 10, [_hcId]] call skd_fnc_waitUntil;
private _hcU = objectFromNetId _hcId;
["server", { local (_this select 0) && { !local (_this select 1) } && { owner (_this select 1) > 2 } }, "one soldier is the server's, the other the headless client's", 10, [_srvU, _hcU]] call skd_fnc_waitUntil;

["p1 gets on from the top", {
    ["p1", { _this call agh_fnc_getOn; true }, [_p1, _a]] call skd_fnc_on;
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "AT_TOP" }, "p1 is AT_TOP", 10] call skd_fnc_waitUntil;
    ["server", { ((_this select 0) getVariable ["agh_holder", objNull]) isEqualTo (_this select 1) }, "p1 holds the rope", 10, [_a, _p1]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["p1's machine sends forged and malformed requests", {
    ["p1", {
        params ["_a", "_srvU", "_hcU"];
        // The rules refuse a retrieve of a held rope, from the machine of the unit it names (US-034 1).
        [player, _a] remoteExecCall ["agh_fnc_srvRetrieve", 2];
        // Units of other machines (US-034 2, AUTH-02).
        { [_x, _a] remoteExecCall ["agh_fnc_srvGetOn", 2]; [_x, _a] remoteExecCall ["agh_fnc_srvRetrieve", 2] } forEach [_srvU, _hcU];
        { [_x, "agh_placed_long"] remoteExecCall ["agh_fnc_srvPlace", 2]; [_x, "letGo"] remoteExecCall ["agh_fnc_srvLeave", 2]; [_x, 3] remoteExecCall ["agh_fnc_srvHeight", 2] } forEach [_srvU, _hcU];
        // Wrong or missing arguments (US-034 3, AUTH-03).
        [] remoteExecCall ["agh_fnc_srvGetOn", 2];
        5 remoteExecCall ["agh_fnc_srvGetOn", 2];
        ["x"] remoteExecCall ["agh_fnc_srvGetOn", 2];
        [player, "x"] remoteExecCall ["agh_fnc_srvGetOn", 2];
        [_a, player] remoteExecCall ["agh_fnc_srvGetOn", 2];
        [player] remoteExecCall ["agh_fnc_srvRetrieve", 2];
        [player, _a, 1] remoteExecCall ["agh_fnc_srvRetrieve", 2];
        [player, objNull] remoteExecCall ["agh_fnc_srvRetrieve", 2];
        [player, 5] remoteExecCall ["agh_fnc_srvPlace", 2];
        [player, "fly"] remoteExecCall ["agh_fnc_srvLeave", 2];
        [player, "3"] remoteExecCall ["agh_fnc_srvHeight", 2];
        [player, [1, 2]] remoteExecCall ["agh_fnc_srvClimbOver", 2];
        // A rope state for units of other machines, a state the mod does not show, and one straight to the
        // other machines, past the server (AUTH-07).
        { [_x, "agh_rope_hold"] remoteExecCall ["agh_fnc_srvAnim", 2]; [_x, "agh_rope_hold"] remoteExecCall ["agh_fnc_clAnim", 0] } forEach [_srvU, _hcU];
        [player, "AinvPknlMstpSnonWnonDnon_medic0"] remoteExecCall ["agh_fnc_srvAnim", 2];
        [player, 5] remoteExecCall ["agh_fnc_srvAnim", 2];
        true
    }, [_a, _srvU, _hcU]] call skd_fnc_on;
}] call skd_fnc_step;

["nothing changes in 5 s, and every machine reads the rope as the server", {
    private _changed = ["server", {
        params ["_a", "_p1", "_srvU", "_hcU"];
        isNull _a || { ((_a getVariable ["agh_holder", objNull]) isNotEqualTo _p1) } || { agh_ropeCount != 1 }
            || { count (allMissionObjects "agh_anchor") != 1 }
            || { !isNull (_srvU getVariable ["agh_onRope", objNull]) } || { !isNull (_hcU getVariable ["agh_onRope", objNull]) }
            || { ((animationState _srvU) select [0, 9]) isEqualTo "agh_rope_" } || { ((animationState _hcU) select [0, 9]) isEqualTo "agh_rope_" }
    }, "a request changed the rope", 5, [_a, _p1, _srvU, _hcU]] call skd_fnc_tryWaitUntil;
    [_changed, "==", false, "the rope stays up with p1 on it, counted once, and no soldier is on it or in a rope state"] call skd_fnc_expect;
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "AT_TOP" }, "p1 still hangs at the top", 5] call skd_fnc_waitUntil;
    [_a, ["p1", "hc1"]] call (bk_rope get "expectAgree");
    [_a, ["p1"], true] call (bk_rope get "expectDrawn");
}] call skd_fnc_step;

["p1 slides down, lets go 1 m up and retrieves the rope", {
    ["p1", { [player, "slide", ((getPosASL player) select 2) - (_this select 0) - 1, 20] call (call skd_lib_backend_rope get "climb"); [player] call agh_fnc_letGo; true }, [_scene get "ground"]] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 10] call skd_fnc_waitUntil;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
