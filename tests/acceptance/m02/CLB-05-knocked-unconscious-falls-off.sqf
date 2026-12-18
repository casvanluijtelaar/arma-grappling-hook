// @check CLB-05 Knocked unconscious on a rope, p1 is released at once and falls, the server frees the rope, and p1 wakes where it fell
// @tags acceptance acceptance-m02 CLB-05 CMP-01 US-032 M02-001 M02-010 M02-013
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 150
//
// CLB-05 for unconscious (death is M00's CTL-02-3 check), US-032 criterion 2's "unless they
// themselves fall unconscious". p1 hangs with its feet 3 m above the ground. It is knocked
// unconscious: without ACE the game's own state (setUnconscious), with ACE ACE's
// (ace_medical_fnc_setUnconscious, CMP-01). Within 0.5 s its machine reads it off the rope,
// agh_climbState OFF and agh_onRope objNull, and it is falling (at least 0.1 m below where it
// hung); within 2 s the server reads the rope free (agh_holder objNull) and hc1 reads p1 off
// the rope as the server does. p1 lands; it is woken, and it stands where it fell, free to move:
// off any rope, its feet within 1 m of below where it hung. The fall's damage is read and not
// dealt; that the body falls drawn whole is the user's in G7.

private _acc = call skd_lib_acceptance_m02;
(call (_acc get "onRope")) params ["_top", "_anchor"];
private _ace = ["p1", { !isNil "ace_medical_fnc_setUnconscious" }] call skd_fnc_on;
private _dedicated = ["server", { isDedicated }] call skd_fnc_on;
private _unit = ["p1"] call skd_fnc_player;

["knocked unconscious, p1 falls off the rope", {
    params ["_anchor", "_ace", "_dedicated", "_unit"];
    private _g = getTerrainHeightASL [100, 122];
    [_g + 3, "slide"] call ((call skd_lib_acceptance_m02) get "holdAt");
    // The reset between checks restores the player but does not wake it, so a check that ends
    // before the wake below (invalid, a failed wait) must not hand the next check an unconscious p1.
    [{
        params ["_ace"];
        if (_ace) then { [player, false] call ace_medical_fnc_setUnconscious } else { player setUnconscious false };
    }, [_ace], "p1"] call skd_fnc_cleanup;
    private _p0 = ["p1", { call ((call skd_lib_acceptance_m00) get "recStart"); call ((call skd_lib_acceptance_m02) get "log"); getPosASL player }] call skd_fnc_on;
    private _t0 = ["p1", {
        params ["_ace"];
        private _t = diag_tickTime;
        if (_ace) then { [player, true, 30, true] call ace_medical_fnc_setUnconscious } else { player setUnconscious true };
        _t
    }, [_ace]] call skd_fnc_on;
    ["p1", { private _p = getPosASL player; (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" && { isNull (player getVariable ["agh_onRope", objNull]) } && { ((_this select 0) select 2) - (_p select 2) >= 0.1 } }, "p1 is off the rope and falling", 3, [_p0]] call skd_fnc_waitUntil;
    private _first = ["p1", {
        params ["_t0", "_p0"];
        private _i = acc_m02_log findIf { (_x select 0) >= _t0 && { !(_x select 5) } && { ((_p0 select 2) - ((_x select 2) select 2)) >= 0.1 } };
        if (_i < 0) then { -1 } else { ((acc_m02_log select _i) select 0) - _t0 }
    }, [_t0, _p0]] call skd_fnc_on;
    ["s from being knocked out to off the rope and 0.1 m below", _first] call skd_fnc_evidence;
    [_first >= 0 && { _first <= 0.5 }, "==", true, "p1 is released at once and falls"] call skd_fnc_expect;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "the server reads the rope free", 2, [_anchor]] call skd_fnc_waitUntil;
    if (_dedicated) then {
        ["hc1", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) && { isNull ((_this select 1) getVariable ["agh_onRope", objNull]) } }, "hc1 reads the rope free and p1 off it", 3, [_anchor, _unit]] call skd_fnc_waitUntil;
    };
    ["p1", { isTouchingGround player || { ((getPosASL player) select 2) - getTerrainHeightASL (getPosASL player) < 0.2 } }, "p1 lands", 10] call skd_fnc_waitUntil;
    ["p1", {
        params ["_ace"];
        if (_ace) then { [player, false] call ace_medical_fnc_setUnconscious } else { player setUnconscious false };
        true
    }, [_ace]] call skd_fnc_on;
    ["p1", { lifeState player in ["HEALTHY", "INJURED"] && { !(player getVariable ["ACE_isUnconscious", false]) } }, "p1 wakes", 20] call skd_fnc_waitUntil;
    private _r = ["p1", {
        params ["_p0"];
        call ((call skd_lib_acceptance_m00) get "recStop");
        call ((call skd_lib_acceptance_m02) get "logStop");
        // The fall, for evidence: [s from the knock out, feet ASL, on the rope] every 0.1 s.
        private _t0 = acc_m02_log select 0 select 0;
        private _next = 0;
        acc_m05_fall = [];
        { if ((_x select 0) >= _next) then { acc_m05_fall pushBack [(_x select 0) - _t0, _x select 2, _x select 5]; _next = (_x select 0) + 0.1 } } forEach acc_m02_log;
        [getPosASL player, lifeState player, player getVariable ["agh_climbState", "OFF"], isNull (player getVariable ["agh_onRope", objNull]), call ((call skd_lib_acceptance_m00) get "hits")]
    }, [_p0]] call skd_fnc_on;
    ["awake: feet, life state, climb state, off rope, the fall's hits (read, not dealt)", _r] call skd_fnc_evidence;
    ["where p1 hung, feet ASL", _p0] call skd_fnc_evidence;
    ["the fall: [s from the log's start, feet ASL, on the rope] every 0.1 s", ["p1", { acc_m05_fall }] call skd_fnc_on] call skd_fnc_evidence;
    [[_r select 2, _r select 3], "==", ["OFF", true], "awake, p1 is off any rope"] call skd_fnc_expect;
    [((_r select 0) select [0, 2]) distance2D (_p0 select [0, 2]), "<", 1, "p1 is where it fell"] call skd_fnc_expect;
}, [_anchor, _ace, _dedicated, _unit]] call skd_fnc_step;
