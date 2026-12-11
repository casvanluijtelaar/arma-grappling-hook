// @check US-004 Getting off the grapple gun's line any way reels it in over its length at the reel-in speed, leaves nothing, and the gun fires again
// @tags backend backend-m04 backend-gun US-004 US-028 GUN-03 CLB-05
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 300

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// US-004 2 and 3, GUN-03 (docs/grapple-gun.md, "Getting off"). p1 gets on its line three times. It climbs
// 3 m and lets go: it falls, the server has the gun REELING at once, and the hook is back, LOADED, within the
// line's length out divided by the reel-in speed. It climbs 2 m and climbs down: back where it fired from it
// stands, and the line reels in. It climbs 3 m and is knocked unconscious: it is released, and the line reels
// in. Each time no line is left on the server or drawn on p1, and the gun holds its hook again.

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;

private _gone = {
    params ["_line"];
    ["server", { isNull (_this select 0) }, "the line's anchor is gone on the server", 5, [_line]] call skd_fnc_waitUntil;
    ["p1", { agh_line_list isEqualTo [] && { agh_line_drawn isEqualTo [] } }, "p1 draws no line", 5] call skd_fnc_waitUntil;
};

["p1 climbs 3 m and lets go: it falls and the line reels in", {
    (["p1", _scene] call (bk_gun get "onLine")) params ["_line"];
    ["p1", { _this call (call skd_lib_backend_gun get "rideFor") }, [_p1, 3], 20] call skd_fnc_on;
    call (bk_gun get "logStart");
    private _out = (([_line] call agh_fnc_lineGeom) select 0) distance ((getPosASL _p1) vectorAdd [0, 0, 1.6]);
    ["the line out as p1 lets go", _out] call skd_fnc_evidence;
    ["p1", { [_this select 0] call agh_fnc_letGo; true }, [_p1]] call skd_fnc_on;
    ["p1", { [_this select 0] call (call skd_lib_backend_rope get "landed") }, "p1 lands", 15, [_p1]] call skd_fnc_waitUntil;
    private _s = ["p1", (_out / agh_reelSpeed) + 1.5] call (bk_gun get "expectBack");
    [_s, "~=", [_out / agh_reelSpeed, 1], "the reel takes the line out divided by the reel-in speed"] call skd_fnc_expect;
    [_line] call _gone;
}] call skd_fnc_step;

["p1 climbs 2 m and climbs down: back where it fired from, it stands, and the line reels in", {
    (["p1", _scene] call (bk_gun get "onLine")) params ["_line", "_stood"];
    ["p1", { _this call (call skd_lib_backend_gun get "rideFor") }, [_p1, 2], 20] call skd_fnc_on;
    call (bk_gun get "logStart");
    ["p1", { [_this select 0, "down"] call agh_fnc_setClimbInput; true }, [_p1]] call skd_fnc_on;
    ["p1", { isNil "agh_climb_hold" && { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "OFF" } }, "p1 is off the line", 10, [_p1]] call skd_fnc_waitUntil;
    ["p1", { [_this select 0] call (call skd_lib_backend_rope get "landed") }, "p1 stands", 10, [_p1]] call skd_fnc_waitUntil;
    private _at = ["p1", { getPosASL (_this select 0) }, [_p1]] call skd_fnc_on;
    [_at distance _stood, "<", 0.5, "p1 stands where it fired from"] call skd_fnc_expect;
    private _out = (([_line] call agh_fnc_lineGeom) select 0) distance (_stood vectorAdd [0, 0, 1.6]);
    ["p1", (_out / agh_reelSpeed) + 1.5] call (bk_gun get "expectBack");
    [_line] call _gone;
}] call skd_fnc_step;

["p1 climbs 3 m and is knocked unconscious: it is released and the line reels in", {
    (["p1", _scene] call (bk_gun get "onLine")) params ["_line"];
    ["p1", { _this call (call skd_lib_backend_gun get "rideFor") }, [_p1, 3], 20] call skd_fnc_on;
    call (bk_gun get "logStart");
    ["p1", {
        params ["_u"];
        [_u] call (call skd_lib_backend_rope get "keepAlive");
        if (!isNil "ace_medical_fnc_setUnconscious") then { [_u, true] call ace_medical_fnc_setUnconscious } else { _u setUnconscious true };
        true
    }, [_p1]] call skd_fnc_on;
    ["p1", { isNil "agh_climb_hold" }, "p1 is off the line", 1, [_p1]] call skd_fnc_waitUntil;
    ["p1", (agh_gunRange / agh_reelSpeed) + 1.5] call (bk_gun get "expectBack");
    [_line] call _gone;
    ["p1", { private _u = _this select 0; [_u] call (call skd_lib_backend_rope get "stopKeepAlive"); [_u] call (call skd_lib_backend_rope get "heal"); true }, [_p1]] call skd_fnc_on;
    ["p1", { lifeState (_this select 0) in ["HEALTHY", "INJURED"] }, "p1 wakes", 20, [_p1]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["the gun fires again, taking nothing from the inventory", {
    private _mags = ["p1", { magazines (_this select 0) }, [_p1]] call skd_fnc_on;
    call (bk_gun get "logStart");
    // Woken, p1 gets up before its gun fires again: the trigger is pulled up to ten times, a second apart.
    private _t = ["p1", { _this call (call skd_lib_backend_gun get "fire") }, [_p1, (getPosASL _p1) vectorAdd [0, 30, -15], 80, 10], 40] call skd_fnc_on;
    [(createHashMapFromArray _t) get "fired", "==", true, "p1 fires the gun"] call skd_fnc_expect;
    // A hook that lands near may be out, missed and back within a frame or two, before a poll sees it out, so
    // the server's log since the shot is read: the gun leaves LOADED.
    ["server", { (bk_gunLog findIf { (_x select 1) isNotEqualTo "LOADED" }) >= 0 }, "the shot takes the gun from LOADED", 5] call skd_fnc_waitUntil;
    ["p1", { magazines (_this select 0) }, "==", _mags, "p1's inventory is as it was", 5, [_p1]] call skd_fnc_expectOn;
}] call skd_fnc_step;
