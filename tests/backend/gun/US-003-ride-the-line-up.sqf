// @check US-003 The grapple gun fired at an edge puts its shooter on its line where they fired from; they ride it up at the motor speed, whatever they carry, with no stamina change, hang at the anchor, climb over, the line reels in and the gun fires again
// @tags backend backend-m04 backend-gun US-003 US-004 US-028 GUN-01 GUN-02 GUN-03 GUN-07 FB-04 MP-01 PR-03 FB-02
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 240

// SPDX-License-Identifier: GPL-2.0-or-later
// arma-grappling-hook. This program is free software: you can redistribute it and/or modify it under the
// terms of the GNU General Public License, version 2 or (at your option) any later version. It comes with
// NO WARRANTY; see the LICENSE file at the root of the repository.
// The demo of M04 (docs/grapple-gun.md). p1 carries the grapple gun, LOADED, and stands 14 m out from the
// stack's south face. It fires at the face just below lip A: the hook catches, the catch sound plays once at
// the line's anchor, and p1 is ON_LINE, HOLDING where it fired from, with the key hint of the line's five keys
// (US-003 1, FB-04). The line's anchor carries its state, p1 holds it, and every machine with a player draws it
// from the hook to p1's hands as the server's line (MP-01). Climb up moves p1 at the motor speed, and released
// it holds still (US-003 2); its stamina stays as it was; loaded to more than 70 % it moves as fast (US-003 3,
// GUN-07), and the ride takes none of the stamina the game leaves a soldier with that load. At the anchor it hangs AT_TOP (US-003 4), climbs over onto the top, and the line reels in within its
// length out divided by the reel-in speed, leaving nothing (US-004 1); the gun fires again, taking nothing from
// the inventory (US-004 3, US-028 3).

call skd_lib_backend_rope;
call skd_lib_backend_gun;
call (bk_rope get "cleanup");
call (bk_gun get "cleanup");
private _scene = call (bk_rope get "scene");
private _p1 = ["p1"] call skd_fnc_player;
["server", "agh_decided"] call skd_fnc_record;
["server", "agh_soundPlayed"] call skd_fnc_record;
private _players = call (bk_rope get "players");

private _line = objNull;
private _stood = [];
private _stamina = 0;
["p1 fires at the face below lip A: the hook catches and p1 is ON_LINE where it fired from", {
    ["p1", { player setStamina 30; true }] call skd_fnc_on;
    private _u = call (bk_gun get "armP1");
    _stood = ["p1", _scene] call (bk_gun get "stand");
    private _s0 = count (["server", "agh_soundPlayed"] call skd_fnc_events);
    (["p1", [_scene] call (bk_gun get "faceTarget")] call (bk_gun get "shoot")) params ["_t", "_dec", "_lines"];
    [_dec, "==", [_p1, "agh_gun_hook", "catch", ""], "agh_decided names p1, the gun's hook, a catch and no reason"] call skd_fnc_expect;
    [count _lines, "==", 1, "one line is up"] call skd_fnc_expect;
    _line = _lines select 0;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", "OFF"]) isEqualTo "HOLDING" }, "p1 is on the line, HOLDING", 10, [_p1]] call skd_fnc_waitUntil;
    _stamina = ["p1", { getStamina (_this select 0) }, [_p1]] call skd_fnc_on;
    private _snd = ((["server", "agh_soundPlayed"] call skd_fnc_events) select [_s0]) apply { _x get "args" };
    [_snd apply { _x select 0 }, "==", ["agh_snd_catch"], "one sound, the catch sound"] call skd_fnc_expect;
    [((_snd select 0) select 1) distance (getPosASL _line), "<", 0.5, "the catch sound plays at the line's anchor"] call skd_fnc_expect;
    [[_line getVariable ["agh_holder", objNull], _line getVariable ["agh_source", ""], _line getVariable ["agh_item", ""], _p1 getVariable ["agh_onRope", objNull], _p1 getVariable ["agh_gunState", ""]],
        "==", [_p1, "gun", "agh_gun_hook", _line, "ON_LINE"], "the server has p1 holding its line, of source gun, and the gun ON_LINE"] call skd_fnc_expect;
    [agh_ropeCount, "==", 0, "the line is not counted as a rope"] call skd_fnc_expect;
    private _at = ["p1", { getPosASL (_this select 0) }, [_p1]] call skd_fnc_on;
    [_at distance _stood, "<", 0.5, "p1 hangs where it fired from"] call skd_fnc_expect;
    private _hint = ["p1", { if (isNil "agh_climb_keyHint") then { [] } else { [agh_climb_keyHint select 0, "\n"] call CBA_fnc_split } }] call skd_fnc_on;
    ["the key hint", _hint] call skd_fnc_evidence;
    [count _hint, "==", 5, "the key hint names the line's five keys: climb up, climb down, slide, let go and climb over"] call skd_fnc_expect;
    ["p1", { !((_this select 0) in agh_rope_list) }, "==", true, "the line is never listed for the rope actions", 5, [_line]] call skd_fnc_expectOn;
    [_line, _players] call (bk_gun get "expectDrawn");
}] call skd_fnc_step;

private _speed = 0;
["climb up moves p1 up the line at the motor speed, and released p1 holds still with its stamina unchanged", {
    private _r = ["p1", { _this call (call skd_lib_backend_gun get "rideFor") }, [_p1, 3], 20] call skd_fnc_on;
    ["the length along the line before and after, and the seconds", _r] call skd_fnc_evidence;
    _r params ["_l0", "_l1", "_s"];
    _speed = (_l0 - _l1) / _s;
    [_speed, "~=", [agh_speedMotor, agh_speedMotor * 0.1], "p1 moves up the line at the motor speed"] call skd_fnc_expect;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "HOLDING" }, "p1 holds on", 5, [_p1]] call skd_fnc_waitUntil;
    private _a = ["p1", { getPosASL (_this select 0) }, [_p1]] call skd_fnc_on;
    private _moved = ["p1", { ((getPosASL (_this select 0)) distance (_this select 1)) > 0.05 }, "p1 moves", 1.5, [_p1, _a]] call skd_fnc_tryWaitUntil;
    [_moved, "==", false, "released, p1 holds still"] call skd_fnc_expect;
    ["p1", { getStamina (_this select 0) }, "~=", [_stamina, 0.5], "p1's stamina is as it was when it got on", 5, [_p1]] call skd_fnc_expectOn;
    [_line, _players] call (bk_gun get "expectDrawn");
}] call skd_fnc_step;

["loaded to more than 70 %, p1 moves up the line as fast", {
    private _load = ["p1", {
        params ["_u"];
        _u addBackpack "B_Carryall_oli";
        while { load _u < 0.7 && { _u canAdd "Titan_AT" } } do { _u addItemToBackpack "Titan_AT" };
        while { load _u < 0.7 && { _u canAdd "130Rnd_338_Mag" } } do { _u addItem "130Rnd_338_Mag" };
        load _u
    }, [_p1]] call skd_fnc_on;
    ["p1's load", _load] call skd_fnc_evidence;
    [_load, ">", 0.7, "p1 carries more than 70 % of what a soldier can"] call skd_fnc_expect;
    private _r = ["p1", { _this call (call skd_lib_backend_gun get "rideFor") }, [_p1, 3], 20] call skd_fnc_on;
    _r params ["_l0", "_l1", "_s"];
    [(_l0 - _l1) / _s, "~=", [_speed, agh_speedMotor * 0.1], "loaded, p1 moves as fast as unloaded"] call skd_fnc_expect;
    // The game gives a soldier 60 s of stamina less the share of it their load takes, so loading p1 caps it there.
    ["p1", { getStamina (_this select 0) }, "~=", [_stamina min (60 * (1 - _load)), 0.5], "the ride takes none of the stamina the load leaves p1", 5, [_p1]] call skd_fnc_expectOn;
    ["p1", { removeBackpack (_this select 0); true }, [_p1]] call skd_fnc_on;
}] call skd_fnc_step;

["at the anchor p1 hangs AT_TOP until it climbs over", {
    ["p1", { [_this select 0, "up"] call agh_fnc_setClimbInput; true }, [_p1]] call skd_fnc_on;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "AT_TOP" }, "p1 reaches the anchor", 60, [_p1]] call skd_fnc_waitUntil;
    ["p1", { [_this select 0, "none"] call agh_fnc_setClimbInput; true }, [_p1]] call skd_fnc_on;
    private _left = ["p1", { ((_this select 0) getVariable ["agh_climbState", ""]) isNotEqualTo "AT_TOP" }, "p1 leaves AT_TOP", 2, [_p1]] call skd_fnc_tryWaitUntil;
    [_left, "==", false, "p1 hangs AT_TOP for 2 s"] call skd_fnc_expect;
    [_line getVariable ["agh_holder", objNull], "==", _p1, "the server still has p1 on the line"] call skd_fnc_expect;
}] call skd_fnc_step;

["p1 climbs over: crouched on the top, the line reels in and nothing stays on the edge", {
    call (bk_gun get "logStart");
    private _out = (([_line] call agh_fnc_lineGeom) select 0) distance ((getPosASL _p1) vectorAdd [0, 0, 1.6]);
    ["p1", { [_this select 0] call agh_fnc_climbOver; true }, [_p1]] call skd_fnc_on;
    ["p1", { ((_this select 0) getVariable ["agh_climbState", ""]) isEqualTo "OFF" && { isNull attachedTo (_this select 0) } }, "p1 is over and off the line", 10, [_p1]] call skd_fnc_waitUntil;
    private _z = ["p1", { (getPosASL (_this select 0)) select 2 }, [_p1]] call skd_fnc_on;
    [_z, "~=", [_scene get "topZ", 0.3], "p1 is on the top"] call skd_fnc_expect;
    ["p1", { stance (_this select 0) }, "==", "CROUCH", "p1 is crouched", 5, [_p1]] call skd_fnc_expectOn;
    ["the line out as p1 climbed over", _out] call skd_fnc_evidence;
    ["p1", (_out / agh_reelSpeed) + 2] call (bk_gun get "expectBack");
    { [_x, { isNull (_this select 0) || { (_this select 0) getVariable ["agh_rope_removed", false] } || { !((_this select 0) in agh_line_list) } }, format ["%1 draws no line", _x], 5, [_line]] call skd_fnc_waitUntil } forEach _players;
    ["server", { isNull (_this select 0) }, "the line's anchor is gone", 5, [_line]] call skd_fnc_waitUntil;
}] call skd_fnc_step;

["the gun fires again, taking nothing from the inventory", {
    private _mags = ["p1", { magazines (_this select 0) }, [_p1]] call skd_fnc_on;
    private _t = ["p1", { _this call (call skd_lib_backend_gun get "fire") }, [_p1, (getPosASL _p1) vectorAdd [0, 30, -15]], 30] call skd_fnc_on;
    _t = createHashMapFromArray _t;
    [_t get "fired", "==", true, "the gun fires"] call skd_fnc_expect;
    ["p1", { magazines (_this select 0) }, "==", _mags, "p1's inventory is as it was", 5, [_p1]] call skd_fnc_expectOn;
}] call skd_fnc_step;
