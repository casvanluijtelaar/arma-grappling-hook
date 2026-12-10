// @check US-036 Two requests for one free rope sent in the same frame give it to exactly one unit, and the other is refused taken and never moved
// @tags backend backend-m03 backend-rope US-036 AUTH-04 ROPE-04 C2
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 90

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// AUTH-04 and US-036 1 and 2 (docs/multiplayer.md, "The claim"). p1's machine makes a soldier of its own
// beside p1 at the foot of the long rope A, and in one frame sends the server two get-on requests, the
// soldier's first and p1's second, which reach the server together. The soldier gets on; p1 is refused
// with taken, and p1's climb state, recorded every frame from before the requests, never leaves OFF. On a
// dedicated server both requests come over the network from p1's machine, the soldier's being local to it.
// Two players' machines asking at once is backend/rope/US-036-two-players-grab-at-once, which waits on
// another machine (DEF-07).

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
["p1", _scene get "belowA", 0] call skd_fnc_place;
// p1's machine hands back the soldier's net id: on a dedicated server the soldier reaches the server a
// moment after it is made, so the server looks it up until it has it. In singleplayer, where the body
// runs on p1's own machine, the soldier itself comes back.
private _ai = ["p1", {
    private _ai = (createGroup west) createUnit ["B_Soldier_F", ASLToAGL ((getPosASL player) vectorAdd [0.8, 0, 0]), [], 0, "CAN_COLLIDE"];
    _ai setPosASL ((getPosASL player) vectorAdd [0.8, 0, 0]);
    _ai disableAI "MOVE";
    bk_raceAi = _ai;
    [_ai, netId _ai] select isMultiplayer
}] call skd_fnc_on;
if (_ai isEqualType "") then {
    ["server", { !isNull objectFromNetId (_this select 0) }, "the server has the soldier", 10, [_ai]] call skd_fnc_waitUntil;
    _ai = objectFromNetId _ai;
};
[{
    if (!isNil "agh_climb_hold") then { [agh_climb_hold get "unit", "removed"] call agh_fnc_holdEnd };
    if (!isNil "bk_raceEh") then { removeMissionEventHandler ["EachFrame", bk_raceEh]; bk_raceEh = nil };
    if (!isNil "bk_raceRefusedEh") then { ["agh_refused", bk_raceRefusedEh] call CBA_fnc_removeEventHandler; bk_raceRefusedEh = nil };
    if (!isNil "bk_raceAi") then { deleteVehicle bk_raceAi };
}, [], "p1"] call skd_fnc_cleanup;

["the soldier and p1 ask for the rope in the same frame", {
    private _pos = ["p1", { [getPosASL player, getPosASL bk_raceAi] }] call skd_fnc_on;
    ["server", { ((getPosASL (_this select 0)) distance ((_this select 2) select 0)) < 1 && { ((getPosASL (_this select 1)) distance ((_this select 2) select 1)) < 1 } },
        "the server has p1 and the soldier where they stand", 10, [_p1, _ai, _pos]] call skd_fnc_waitUntil;
    ["p1", {
        params ["_a"];
        bk_raceStates = [];
        bk_raceRefused = [];
        bk_raceRefusedEh = ["agh_refused", { bk_raceRefused pushBack _this }] call CBA_fnc_addEventHandler;
        bk_raceEh = addMissionEventHandler ["EachFrame", { bk_raceStates pushBackUnique (player getVariable ["agh_climbState", "OFF"]) }];
        bk_raceFrame = diag_frameNo;
        [bk_raceAi, _a] remoteExecCall ["agh_fnc_srvGetOn", 2];
        [player, _a] remoteExecCall ["agh_fnc_srvGetOn", 2];
        diag_frameNo == bk_raceFrame
    }, [_a]] call skd_fnc_on;
}] call skd_fnc_step;

["exactly one gets on: the soldier; p1 is refused taken and never moved", {
    ["server", { ((_this select 0) getVariable ["agh_holder", objNull]) isEqualTo (_this select 1) }, "the soldier holds the rope", 10, [_a, _ai]] call skd_fnc_waitUntil;
    ["p1", { bk_raceRefused isNotEqualTo [] }, "p1 hears its refusal", 10] call skd_fnc_waitUntil;
    ["p1", { !isNil "agh_climb_hold" && { (agh_climb_hold get "unit") isEqualTo bk_raceAi } }, "the soldier hangs on the rope", 10] call skd_fnc_waitUntil;
    // A few more frames, in case a late grant would still move p1.
    ["p1", { diag_frameNo > bk_raceFrame + 30 }, "30 frames pass", 10] call skd_fnc_waitUntil;
    ["p1", { if (!isNil "bk_raceEh") then { removeMissionEventHandler ["EachFrame", bk_raceEh]; bk_raceEh = nil }; [bk_raceRefused, bk_raceStates] }, "==", [[[_p1, "taken"]], ["OFF"]],
        "p1 is refused once with taken and its climb state stays OFF in every frame", 5] call skd_fnc_expectOn;
    [[_p1 getVariable ["agh_onRope", objNull], _ai getVariable ["agh_onRope", objNull]], "==", [objNull, _a], "only the soldier is on the rope on the server"] call skd_fnc_expect;
}] call skd_fnc_step;

["the soldier lets go and p1 retrieves the rope", {
    ["p1", { [bk_raceAi] call agh_fnc_letGo; true }] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free again", 10, [_a]] call skd_fnc_waitUntil;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
