// @check GUN-02 A holder on foot knocked unconscious, or whose player leaves, lets go of the gun's rope at once, and the rope stays up
// @tags backend backend-m17 backend-gun GUN-02 GUN-03 C19 C7 MP-02 PLAT-09
// @setups sp-cba sp-cba-ace
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// GUN-02 with C7 and C19 (docs/grapple-gun.md, "On foot"; docs/multiplayer.md, "Disconnect"). p1 fires at the face
// below lip A and holds the rope on foot. Knocked unconscious, by ACE's own state where ACE is loaded, else the
// game's: within 0.5 s p1's hold on foot ends and p1 is OFF, within 2 s the server frees the rope, and the rope stays
// up, counted, for 5 s. Woken, p1 retrieves it. p1 fires again and holds the new rope on foot, and the server takes
// p1's player as gone, by the server's own handler of HandleDisconnect (agh_fnc_onDisconnect): the server frees the
// rope at once, p1's hold on foot ends, and the rope stays up. A player who really leaves the game, the unit
// deleted or left to the server as an AI, needs a dedicated session: tests/backend/rope/US-029-holder-leaves holds
// it for a holder on the rope, and the server's part, which this check drives, is the same for a holder on foot.

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
private _p1 = ["p1"] call skd_fnc_player;
private _scene = call (bk_rope get "scene");
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;
["p1", "agh_onFootEnd"] call skd_fnc_record;
// p1 wakes as the check ends, whatever step it stopped at.
[{ private _r = call skd_lib_backend_rope; [player] call (_r get "stopKeepAlive"); [player] call (_r get "heal") }, [], "p1"] call skd_fnc_cleanup;

["p1 holds the gun's rope on foot and is knocked unconscious: the hold ends, the rope is freed and stays up", {
    (["p1", _scene] call (bk_gun get "onFoot")) params ["_a"];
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
    ["p1", (_scene get "belowA") vectorAdd [0, 0.3, 0], 0] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;

["p1 holds a new rope on foot and the server takes p1's player as gone: the rope is freed at once and stays up", {
    (["p1", _scene] call (bk_gun get "onFoot")) params ["_a"];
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
    ["p1", (_scene get "belowA") vectorAdd [0, 0.3, 0], 0] call skd_fnc_place;
    ["p1", _a] call (bk_rope get "retrieve");
}] call skd_fnc_step;
