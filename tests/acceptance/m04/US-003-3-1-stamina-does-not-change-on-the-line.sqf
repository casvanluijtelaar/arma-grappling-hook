// @check US-003-3-1 On the line the rider's stamina neither drains nor recovers, riding up, holding or riding down
// @tags acceptance acceptance-m04 US-003 GUN-07
// @setups sp-cba dedicated-hc-cba
// @timeout 150
//
// US-003 criterion 3's stamina and GUN-07's "neither drains nor recovers by the mod's doing".
// p1, half out of breath (stamina 30 s of sprint, set off the line, where the game keeps it), gets
// on the line and rides up 3 s, holds 3 s and rides down 2 s. In every frame on the line its
// stamina (getStamina, M02's frame log) stays within 0.5 s of what it was in its first frame on the
// line: climbing up a rope by hand drains a second a second (CLB-04) and holding still recovers
// it, so either would move it by seconds. The ACE setups are not named: with ACE's advanced
// fatigue ACE keeps the stamina and counts a rider off the ground as resting, which is not the
// mod's doing (plan/deferred/02-ace-fatigue-on-the-rope.md, DEF-02); the load half of the
// criterion runs there too (US-003-3-2).

private _m4 = call skd_lib_acceptance_m04;
([] call (_m4 get "begin")) params ["_top", "_fy"];
["p1", { player setStamina 30; true }] call skd_fnc_on;
["p1", { abs (getStamina player - 30) < 1 }, "p1's stamina is 30 s of sprint before it fires", 5] call skd_fnc_waitUntil;
["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
([_top, _fy] call (_m4 get "onLine")) params ["_line"];

["riding up, holding and riding down leave the stamina as it was at get on", {
    private _m4 = call skd_lib_acceptance_m04;
    private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["agh_climbUp", 3] call (_m4 get "ride");
    [3] call (_m4 get "pass");
    ["agh_climbDown", 2] call (_m4 get "ride");
    private _r = ["p1", {
        params ["_t0"];
        private _on = acc_m02_log select { _x select 5 };
        if (_on isEqualTo []) exitWith { [-1, [], []] };
        private _s0 = (_on select 0) select 3;
        private _far = 0;
        { _far = _far max abs ((_x select 3) - _s0) } forEach _on;
        private _states = [];
        { _states pushBackUnique (_x select 1) } forEach _on;
        [_s0, _far, _states, _on apply { parseNumber ((_x select 3) toFixed 2) } select [0, 600]]
    }, [_t0]] call skd_fnc_on;
    ["[stamina at the first frame on the line, the most it moved from that, climb states, stamina each frame]", _r] call skd_fnc_evidence;
    [(_r select 0) > 0 && { (_r select 0) < 59 }, "==", true, "p1 got on the line with stamina neither empty nor full (the check's staging)"] call skd_fnc_expect;
    ["MOTOR_UP" in (_r select 2) && { "MOTOR_DOWN" in (_r select 2) } && { "HOLDING" in (_r select 2) }, "==", true, "p1 rode up, held and rode down"] call skd_fnc_expect;
    [_r select 1, "<=", 0.5, "p1's stamina stays what it was at get on, within 0.5 s, in every frame on the line"] call skd_fnc_expect;
}] call skd_fnc_step;
