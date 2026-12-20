// @check CLB-16 A holder on foot knocked unconscious, or whose player leaves, lets go of the rope at once, and the rope stays up
// @tags backend backend-m17 backend-climb CLB-16 C19 C7 MP-02 PLAT-09 US-079
// @setups sp-cba sp-cba-ace
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// CLB-16 with C7 and C19 (docs/climbing.md, "Ground under the feet"; docs/multiplayer.md, "Disconnect"). A ledge of
// three 1 m cubes sticks out of the stack's face 8 m up, under a placed long rope at lip A. p1 slides down onto it and
// stands tied on foot. Knocked unconscious, by ACE's own state where ACE is loaded, else the game's: within 0.5 s p1's
// hold on foot ends and p1 is OFF, within 2 s the server frees the rope, and the rope stays up, counted, for 5 s. Woken,
// p1 gets on and stands on the ledge again, and the server takes p1's player as gone, by the server's own handler of
// HandleDisconnect (agh_fnc_onDisconnect): the server frees the rope at once, p1's hold on foot ends, and the rope
// stays up. A player who really leaves the game, the unit deleted or left to the server as an AI, needs a dedicated
// session: tests/backend/rope/US-029-holder-leaves holds it for a holder on the rope, and the server's part, which
// this check drives, is the same for a holder on foot.

call skd_lib_backend_rope;
call (bk_rope get "cleanup");
call (call skd_lib_backend_swing get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
private _scene = call (bk_rope get "scene");
private _ground = _scene get "ground";
private _onTop = _scene get "onTopA";
{
    private _c = ["Land_VR_Shape_01_cube_1m_F", [(_onTop select 0) + _x, (_onTop select 1) - 1.1, _ground + 7], 0] call skd_fnc_create;
    _c enableSimulationGlobal false;
    _c setPosASL [(_onTop select 0) + _x, (_onTop select 1) - 1.1, _ground + 7];
} forEach [-1, 0, 1];
private _a = ["p1", "agh_placed_long", _onTop, 180] call (bk_rope get "place");
["p1", "agh_onFootEnd"] call skd_fnc_record;
// p1 wakes as the check ends, whatever step it stopped at.
[{ private _r = call skd_lib_backend_rope; [player] call (_r get "stopKeepAlive"); [player] call (_r get "heal") }, [], "p1"] call skd_fnc_cleanup;
// p1 gets on from the top and slides down onto the ledge, where they stand tied on foot.
private _onLedge = {
    ["p1", _onTop, 180] call skd_fnc_place;
    ["p1", { [player] call (call skd_lib_backend_rope get "landed") }, "p1 stands on the top", 10] call skd_fnc_waitUntil;
    ["p1", {
        params ["_u", "_a"];
        [_u, _a] call ((call skd_lib_backend_swing) get "getOn");
        [_u, "slide"] call agh_fnc_setClimbInput;
        true
    }, [_p1, _a], 60] call skd_fnc_on;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "ON_FOOT" }, "p1 stands on the ledge, tied", 30, [_p1]] call skd_fnc_waitUntil;
    ["p1", { [_this select 0, "none"] call agh_fnc_setClimbInput; true }, [_p1]] call skd_fnc_on;
};

["p1 stands tied on the ledge and is knocked unconscious: the hold ends, the rope is freed and stays up", {
    call _onLedge;
    ["p1", {
        params ["_u"];
        [_u] call (call skd_lib_backend_rope get "keepAlive");
        if (!isNil "ace_medical_fnc_setUnconscious") then { [_u, true] call ace_medical_fnc_setUnconscious } else { _u setUnconscious true };
        true
    }, [_p1]] call skd_fnc_on;
    ["p1", { isNil "agh_foot_hold" && { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "OFF" } }, "p1's hold on foot ends and p1 is OFF", 0.5, [_p1]] call skd_fnc_waitUntil;
    private _end = ["p1", "agh_onFootEnd", 2] call skd_fnc_waitEvent;
    ["the hold on foot's end", _end] call skd_fnc_evidence;
    [_end select 2, "==", "down", "the hold ends as the unit goes down"] call skd_fnc_expect;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) && { !((_this select 0) getVariable ["agh_onFoot", true]) } }, "the server frees the rope", 2, [_a]] call skd_fnc_waitUntil;
    private _gone = ["server", { isNull (_this select 0) || { agh_ropeCount != 1 } || { !isNull ((_this select 0) getVariable ["agh_holder", objNull]) } }, "the rope changed", 5, [_a]] call skd_fnc_tryWaitUntil;
    [_gone, "==", false, "the rope stays up, free and counted, for 5 s"] call skd_fnc_expect;
    ["p1", { private _u = _this select 0; [_u] call (call skd_lib_backend_rope get "stopKeepAlive"); [_u] call (call skd_lib_backend_rope get "heal"); true }, [_p1]] call skd_fnc_on;
    ["p1", { lifeState (_this select 0) in ["HEALTHY", "INJURED"] }, "p1 wakes", 20, [_p1]] call skd_fnc_waitUntil;
    ["p1", { [_this select 0] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 20, [_p1]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["p1 stands tied on the ledge again and the server takes p1's player as gone: the rope is freed at once and stays up", {
    call _onLedge;
    // The hold is more than 2 s old, so p1 reads the rope freed by the server as soon as the server writes it.
    ["p1", { time - (agh_foot_hold get "at") > 2 }, "p1 has held the rope for 2 s", 5] call skd_fnc_waitUntil;
    private _e0 = count (["p1", "agh_onFootEnd"] call skd_fnc_events);
    ["server", { [_this select 0] call agh_fnc_onDisconnect; true }, [_p1]] call skd_fnc_on;
    [["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, [_a]] call skd_fnc_on, "==", true, "the server frees the rope at once"] call skd_fnc_expect;
    ["p1", { isNil "agh_foot_hold" && { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "OFF" } }, "p1's hold on foot ends and p1 is OFF", 2, [_p1]] call skd_fnc_waitUntil;
    private _end = ["p1", "agh_onFootEnd", 2, _e0] call skd_fnc_waitEvent;
    [_end select 2, "==", "freed", "the hold ends as the server freed the rope"] call skd_fnc_expect;
    private _gone = ["server", { isNull (_this select 0) || { agh_ropeCount != 1 } || { !isNull ((_this select 0) getVariable ["agh_holder", objNull]) } }, "the rope changed", 5, [_a]] call skd_fnc_tryWaitUntil;
    [_gone, "==", false, "the rope stays up, free and counted, for 5 s"] call skd_fnc_expect;
}] call skd_fnc_step;
