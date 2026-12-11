// @check US-004-2-3 Knocked unconscious on the line, the rider falls off at once and the line reels in, leaving nothing behind
// @tags acceptance acceptance-m04 US-004 GUN-03 CLB-05 CMP-01
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 150
//
// US-004 criterion 2, falling unconscious. p1 rides the line up 2.5 s and is knocked unconscious:
// without ACE the game's own state (setUnconscious), with ACE ACE's (ace_medical_fnc_setUnconscious,
// CMP-01), as M02's CLB-05 does. Within 0.5 s its machine has it off the line and falling; the
// server frees the line and has the gun REELING and then LOADED after the line out, from the line
// anchor to the hands the server had just before, over the reel-in speed, within 0.5 s; nothing
// of the line stays. p1 is woken after it lands.

private _m4 = call skd_lib_acceptance_m04;
([] call (_m4 get "begin")) params ["_top", "_fy"];
["p1", { player allowDamage false; true }] call skd_fnc_on;
([_top, _fy] call (_m4 get "onLine")) params ["_line"];
private _unit = ["p1"] call skd_fnc_player;
private _ace = ["p1", { !isNil "ace_medical_fnc_setUnconscious" }] call skd_fnc_on;
[{
    params ["_ace"];
    if (_ace) then { [player, false] call ace_medical_fnc_setUnconscious } else { player setUnconscious false };
}, [_ace], "p1"] call skd_fnc_cleanup;

["knocked out, p1 falls off the line and the line reels in", {
    params ["_line", "_unit", "_ace"];
    private _m4 = call skd_lib_acceptance_m04;
    ["agh_climbUp", 2.5] call (_m4 get "ride");
    private _out = ["server", { (getPosASL (_this select 0)) distance ([_this select 0] call agh_fnc_ropeHands) }, [_line]] call skd_fnc_on;
    ["server", { _this call ((call skd_lib_acceptance_m04) get "gsWatch") }, [_unit]] call skd_fnc_on;
    private _t0 = ["p1", {
        params ["_ace"];
        acc_m04_z0 = (getPosASL player) select 2;
        acc_m04_offAt = -1;
        acc_m04_offEh = addMissionEventHandler ["EachFrame", {
            if (acc_m04_offAt < 0 && { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" } && { isNull (player getVariable ["agh_onRope", objNull]) } && { ((getPosASL player) select 2) < acc_m04_z0 - 0.1 }) then {
                acc_m04_offAt = diag_tickTime;
                removeMissionEventHandler ["EachFrame", _thisEventHandler];
            };
        }];
        private _t = diag_tickTime;
        if (_ace) then { [player, true, 30, true] call ace_medical_fnc_setUnconscious } else { player setUnconscious true };
        _t
    }, [_ace]] call skd_fnc_on;
    private _off = ["p1", { acc_m04_offAt >= 0 }, "p1 is off the line and falling", 3] call skd_fnc_tryWaitUntil;
    private _took = ["p1", { acc_m04_offAt - (_this select 0) }, [_t0]] call skd_fnc_on;
    ["knocked out: off and falling, s from the knock out on p1's clock", [_off, _took]] call skd_fnc_evidence;
    [_off && { _took <= 0.5 }, "==", true, "knocked out, p1 is off the line and falling at once"] call skd_fnc_expect;
    [_unit, _out, "the reel after the knock out"] call (_m4 get "reelHolds");
    [0, 0, "after the knock out:"] call (_m4 get "nothingLeft");
    ["p1", { isTouchingGround player || { ((getPosASL player) select 2) - getTerrainHeightASL (getPosASL player) < 0.2 } }, "p1 lands", 10] call skd_fnc_waitUntil;
    ["p1", { params ["_ace"]; if (_ace) then { [player, false] call ace_medical_fnc_setUnconscious } else { player setUnconscious false }; true }, [_ace]] call skd_fnc_on;
    ["p1", { lifeState player in ["HEALTHY", "INJURED"] && { !(player getVariable ["ACE_isUnconscious", false]) } }, "p1 wakes", 20] call skd_fnc_waitUntil;
}, [_line, _unit, _ace]] call skd_fnc_step;
