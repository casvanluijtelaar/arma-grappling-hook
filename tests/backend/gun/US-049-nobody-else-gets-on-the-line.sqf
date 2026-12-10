// @check US-049 Nobody but its shooter is offered or let on a grapple gun line, and forged gun reports and requests change nothing
// @tags backend backend-m04 backend-gun US-049 GUN-05 AUTH-02 AUTH-03 AUTH-06 US-034
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// US-049 1 and 2, GUN-05, and AUTH-03 for the gun's reports (docs/grapple-gun.md, "Only its shooter"). p1 is on
// its line. No machine with a player lists the line for the rope actions, so none offers Get on for it. A
// soldier of the second machine, the headless client where there is one and else the server, stands below the
// line and its machine asks the server to put it on the line, as a client would: the server refuses, and p1
// stays on its line as it was. From p1's debug console, p1's machine forges the gun's reports: a miss
// beyond the range and a landing of the gun's hook on lip B, while its line is up, and a height on the line;
// none changes the line, its holder or the gun state. p1 lets go, the line reels in, and with the gun LOADED and
// no shot fired, a forged landing of the gun's hook makes no line and no decision.

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;
private _other = ["server", "hc1"] select ("hc1" in (call skd_fnc_machines));

// Watches for 5 s that the line stays up, held by p1, and the gun ON_LINE, and that no new decision is made.
private _unchanged = {
    params ["_line", "_what"];
    private _d0 = count (["server", "agh_decided"] call skd_fnc_events);
    private _changed = ["server", {
        params ["_line", "_u"];
        isNull _line || { (_line getVariable ["agh_holder", objNull]) isNotEqualTo _u } || { (_u getVariable ["agh_gunState", ""]) isNotEqualTo "ON_LINE" }
            || { count ((allMissionObjects "agh_line_anchor") select { !(_x getVariable ["agh_rope_removed", false]) }) != 1 }
    }, "the line, its holder or the gun state changed", 5, [_line, _p1]] call skd_fnc_tryWaitUntil;
    [_changed, "==", false, format ["%1 changes nothing for 5 s", _what]] call skd_fnc_expect;
    [count (["server", "agh_decided"] call skd_fnc_events), "==", _d0, format ["%1 makes no decision", _what]] call skd_fnc_expect;
};

private _line = objNull;
["p1 is on its line, and no machine with a player offers Get on for it", {
    _line = (["p1", _scene] call (bk_gun get "onLine")) select 0;
    [call (bk_rope get "players"), { !((_this select 0) in agh_rope_list) }, "==", true, "no machine with a player lists the line for the rope actions", 5, [_line]] call skd_fnc_expectEach;
}] call skd_fnc_step;

["a soldier of another machine asks to get on the line: the server refuses and p1 stays", {
    private _at = (([_line] call agh_fnc_lineGeom) select 2) vectorAdd [1, 0, -1.6];
    [_other, {
        params ["_line", "_at"];
        private _g = createGroup [west, true];
        bk_gunOther = _g createUnit ["B_Soldier_F", ASLToAGL _at, [], 0, "CAN_COLLIDE"];
        bk_gunOther disableAI "ALL";
        bk_gunOther setPosASL _at;
        [bk_gunOther, _line] remoteExecCall ["agh_fnc_srvGetOn", 2];
        true
    }, [_line, _at]] call skd_fnc_on;
    [{ if (!isNil "bk_gunOther") then { deleteVehicle bk_gunOther } }, [], _other] call skd_fnc_cleanup;
    [_line, "the other soldier's request"] call _unchanged;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", ""]) in ["HOLDING", "AT_TOP"] }, "==", true, "p1 is still on its line", 5, [_p1]] call skd_fnc_expectOn;
}] call skd_fnc_step;

["p1's machine forges a range miss, a landing of the gun's hook and a height: nothing changes", {
    private _lipB = (_scene get "onTopB") vectorAdd [0, -1.3, -0.3];
    ["p1", {
        params ["_lipB"];
        [player] remoteExecCall ["agh_fnc_srvGunMiss", 2];
        [player, "agh_gun_hook", (getPosASL player) vectorAdd [0, 0, 1.5], _lipB, [0, -1, 0], objNull, [0, 40, 0]] remoteExecCall ["agh_fnc_srvLanding", 2];
        [player, 0.5] remoteExecCall ["agh_fnc_srvHeight", 2];
        true
    }, [_lipB]] call skd_fnc_on;
    [_line, "the forged reports"] call _unchanged;
}] call skd_fnc_step;

["with the gun LOADED and no shot fired, a forged landing of the gun's hook makes no line", {
    ["p1", { [_this select 0] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["server", { ((_this select 0) getVariable ["agh_gunState", ""]) isEqualTo "LOADED" }, "the hook is back", (agh_gunRange / agh_reelSpeed) + 3, [_p1]] call skd_fnc_waitUntil;
    ["p1", { [_this select 0] call (call skd_lib_backend_rope get "landed") }, "p1 lands", 15, [_p1]] call skd_fnc_waitUntil;
    private _d0 = count (["server", "agh_decided"] call skd_fnc_events);
    private _lip = [_scene] call (bk_gun get "faceTarget");
    ["p1", {
        params ["_lip"];
        [player, "agh_gun_hook", (getPosASL player) vectorAdd [0, 0, 1.5], _lip, [0, -1, 0], objNull, [0, 40, 0]] remoteExecCall ["agh_fnc_srvLanding", 2];
        true
    }, [_lip]] call skd_fnc_on;
    private _made = ["server", { count ((allMissionObjects "agh_line_anchor") select { !(_x getVariable ["agh_rope_removed", false]) }) > 0 || { ((_this select 0) getVariable ["agh_gunState", ""]) isNotEqualTo "LOADED" } },
        "a line is made or the gun state changes", 5, [_p1]] call skd_fnc_tryWaitUntil;
    [_made, "==", false, "the forged landing makes no line and leaves the gun LOADED"] call skd_fnc_expect;
    [count (["server", "agh_decided"] call skd_fnc_events), "==", _d0, "the forged landing makes no decision"] call skd_fnc_expect;
}] call skd_fnc_step;
