// @check GUN-07 With ACE's advanced fatigue on, climbing by the grapple gun's motor goes at the motor speed and costs the climber none of ACE's reserve
// @tags acceptance acceptance-m17 GUN-07 US-003 CLB-04
// @setups sp-cba-ace
// @timeout 180
//
// GUN-07's "With ACE the same holds; ACE's fatigue counts a climber at rest either way (DEF-02)",
// the one check of M17 in sp-cba-ace (plan/milestones/m17.md, exit criteria). With ACE's
// advanced fatigue on (ace_advanced_fatigue_enabled), p1 hangs on the long placed rope of M00's
// 18 m face with the gun in hand and climbs down by motor for 3 s and up for 3 s: each at
// agh_speedMotor within 10 %, and ACE's anaerobic reserve on p1's machine
// (ace_advanced_fatigue_anReserve) is no lower after each climb than before it, within 0.5 % of
// its value, as ACE counts work only for a unit touching the ground (docs/climbing.md, "Stamina
// and load").

private _m17 = call skd_lib_acceptance_m17;
["p1", { missionNamespace getVariable ["ace_advanced_fatigue_enabled", false] }, "==", true, "ACE's advanced fatigue is on", 5] call skd_fnc_expectOn;
([] call (_m17 get "placed")) params ["_top", "_a"];
private _speed = ["p1", { agh_speedMotor }] call skd_fnc_on;

["by motor with ACE's fatigue: the motor speed and no reserve spent", {
    params ["_speed"];
    {
        _x params ["_key", "_state", "_label"];
        private _r0 = ["p1", { missionNamespace getVariable ["ace_advanced_fatigue_anReserve", -1] }] call skd_fnc_on;
        private _r = [_key, 3, [_state]] call ((call skd_lib_acceptance_m17) get "climb");
        private _r1 = ["p1", { missionNamespace getVariable ["ace_advanced_fatigue_anReserve", -1] }] call skd_fnc_on;
        [format ["climbing %1 by motor: [rate, states, stamina]; ACE's reserve before and after", _label], [_r, _r0, _r1]] call skd_fnc_evidence;
        [_r0, ">", 0, "ACE keeps a reserve for p1"] call skd_fnc_expect;
        [abs (((_r select 0) select 0) - _speed), "<=", 0.1 * _speed, format ["p1 climbs %1 at the motor speed, %2 m/s, within 10 %%", _label, _speed]] call skd_fnc_expect;
        [_r1, ">=", _r0 - 0.005 * _r0, format ["climbing %1 by motor costs none of ACE's reserve", _label]] call skd_fnc_expect;
    } forEach [["agh_climbDown", "CLIMBING_DOWN", "down"], ["agh_climbUp", "CLIMBING_UP", "up"]];
}, [_speed]] call skd_fnc_step;
