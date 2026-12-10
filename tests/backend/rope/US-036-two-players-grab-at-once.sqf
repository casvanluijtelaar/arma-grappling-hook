// @check US-036 Two players who ask for one free rope at the same moment: exactly one gets on, the other is refused taken, never moved, and refused retrieve too
// @tags backend backend-m03 backend-rope US-036 US-019 US-026 AUTH-04 AUTH-09 ROPE-04 RET-02
// @setups dedicated-two-cba dedicated-two-cba-ace
// @timeout 90

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// US-036 1 and 2 between two players' machines, with US-019 1 and US-026 1 (docs/multiplayer.md, "The
// claim"). Waits on another machine (DEF-07). p1 and p2 stand at the foot of the long rope A. Each
// machine sends its get-on request in the first frame its game clock passes the same server time, so
// both reach the server at about one moment. Exactly one holds the rope on the server; the other's
// machine hears taken once, and its climb state, recorded every frame from before the request, never
// leaves OFF. The other then asks to retrieve the rope and is refused taken, and the rope stays with the
// holder on every machine. The holder lets go and the other retrieves it.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
private _p2 = ["p2"] call skd_fnc_player;
private _a = ["p1", "agh_placed_long", _scene get "onTopA", 180] call (bk_rope get "place");
{
    [{
        if (!isNil "bk_raceEh") then { removeMissionEventHandler ["EachFrame", bk_raceEh]; bk_raceEh = nil };
        if (!isNil "bk_raceRefusedEh") then { ["agh_refused", bk_raceRefusedEh] call CBA_fnc_removeEventHandler; bk_raceRefusedEh = nil };
    }, [], _x] call skd_fnc_cleanup;
} forEach ["p1", "p2"];

["p1 and p2 stand at the foot of the face and ask at the same server time", {
    ["p1", _scene get "belowA", 0] call skd_fnc_place;
    ["p2", (_scene get "belowA") vectorAdd [0.8, 0, 0], 0] call skd_fnc_place;
    {
        private _u = [_x] call skd_fnc_player;
        private _pos = [_x, { getPosASL player }] call skd_fnc_on;
        ["server", { ((getPosASL (_this select 0)) distance (_this select 1)) < 1 }, format ["the server has %1 at the foot", _x], 10, [_u, _pos]] call skd_fnc_waitUntil;
    } forEach ["p1", "p2"];
    private _at = serverTime + 3;
    {
        [_x, {
            params ["_a", "_at"];
            bk_raceStates = [];
            bk_raceRefused = [];
            bk_raceAt = _at;
            bk_raceA = _a;
            bk_raceSent = false;
            bk_raceRefusedEh = ["agh_refused", { bk_raceRefused pushBack (_this select 1) }] call CBA_fnc_addEventHandler;
            bk_raceEh = addMissionEventHandler ["EachFrame", {
                bk_raceStates pushBackUnique (player getVariable ["agh_climbState", "OFF"]);
                if (!bk_raceSent && { serverTime >= bk_raceAt }) then {
                    bk_raceSent = true;
                    [player, bk_raceA] call agh_fnc_getOn;
                };
            }];
            true
        }, [_a, _at]] call skd_fnc_on;
    } forEach ["p1", "p2"];
    { [_x, { bk_raceSent }, format ["%1 has asked", _x], 10] call skd_fnc_waitUntil } forEach ["p1", "p2"];
}] call skd_fnc_step;

["exactly one holds the rope; the other is refused taken and never moved", {
    ["server", { !isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "someone holds the rope", 10, [_a]] call skd_fnc_waitUntil;
    private _holder = _a getVariable ["agh_holder", objNull];
    [_holder in [_p1, _p2], "==", true, "the holder is p1 or p2"] call skd_fnc_expect;
    private _win = ["p2", "p1"] select (_holder isEqualTo _p1);
    private _lose = ["p1", "p2"] select (_holder isEqualTo _p1);
    ["winner", _win] call skd_fnc_evidence;
    [_lose, { bk_raceRefused isNotEqualTo [] }, format ["%1 hears its refusal", _lose], 10] call skd_fnc_waitUntil;
    [_win, { !isNil "agh_climb_hold" }, format ["%1 hangs on the rope", _win], 10] call skd_fnc_waitUntil;
    [_lose, { if (!isNil "bk_raceEh") then { removeMissionEventHandler ["EachFrame", bk_raceEh]; bk_raceEh = nil }; [bk_raceRefused, bk_raceStates, isNil "agh_climb_hold"] }, "==", [["taken"], ["OFF"], true],
        format ["%1 is refused taken once and its climb state stays OFF in every frame", _lose], 5] call skd_fnc_expectOn;
    [_lose, {
        bk_raceRefused = [];
        [player, bk_raceA] call agh_fnc_retrieve;
        true
    }] call skd_fnc_on;
    [_lose, { bk_raceRefused isNotEqualTo [] }, format ["%1 hears back on retrieve", _lose], 10] call skd_fnc_waitUntil;
    [_lose, { bk_raceRefused }, "==", ["taken"], format ["%1's retrieve is refused taken", _lose], 5] call skd_fnc_expectOn;
    [_a, ["p1", "p2"]] call (bk_rope get "expectAgree");
    [[isNull _a, _a getVariable ["agh_holder", objNull]], "==", [false, _holder], "the rope stays with its holder"] call skd_fnc_expect;
}] call skd_fnc_step;

["the holder lets go and the other retrieves the rope", {
    private _holder = _a getVariable ["agh_holder", objNull];
    private _win = ["p2", "p1"] select (_holder isEqualTo _p1);
    private _lose = ["p1", "p2"] select (_holder isEqualTo _p1);
    [_win, { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the rope is free", 10, [_a]] call skd_fnc_waitUntil;
    [_lose, { [player, []] call (call skd_lib_backend_rope get "give"); true }] call skd_fnc_on;
    [_lose, _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
