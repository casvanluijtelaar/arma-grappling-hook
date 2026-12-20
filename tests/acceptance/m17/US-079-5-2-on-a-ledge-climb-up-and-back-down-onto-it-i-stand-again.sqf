// @check US-079-5 Standing tied on a ledge, climb up at the edge puts the climber back on the rope and takes them up, and climbing back down onto the ledge stands them on it again
// @tags acceptance acceptance-m17 US-079 CLB-16 M17-004
// @setups sp-cba
// @timeout 180
//
// US-079 criteria 5 (climb up) and 2 ("the same holds when I climb down ... onto a ledge"), CLB-16.
// The ledge of US-079 (the M17 library's "ledge"), p1 standing on it tied:
// 1. Climb up (agh_fnc_setClimbInput "up") puts it on the rope, CLIMBING_UP, within 3 s; 1.5 s on
//    its feet are more than 0.5 m above the ledge's top.
// 2. It climbs down again: it stands on the ledge, ON_FOOT, before its feet are 1 m under the
//    ledge's top, and never goes through it.

private _m17 = call skd_lib_acceptance_m17;
([] call (_m17 get "ledge")) params ["_top", "_g", "_a"];

["climb up at the edge", {
    params ["_g"];
    ["p1", { [player, "up"] call agh_fnc_setClimbInput; true }] call skd_fnc_on;
    private _on = ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "CLIMBING_UP" }, "p1 climbs up the rope from the ledge", 3] call skd_fnc_tryWaitUntil;
    [1.5, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    ["p1", { [player, "none"] call agh_fnc_setClimbInput; true }] call skd_fnc_on;
    private _r = ["p1", { [player getVariable ["agh_climbState", "OFF"], getPosASL player] }] call skd_fnc_on;
    ["climbed up from the ledge: [climbing up seen, [climb state, feet]]", [_on, _r]] call skd_fnc_evidence;
    [_on, "==", true, "climb up at the edge puts p1 back on the rope and takes it up"] call skd_fnc_expect;
    [((_r select 1) select 2), ">", _g + 8.5, "p1 is above the ledge"] call skd_fnc_expect;
}, [_g]] call skd_fnc_step;

["climbed back down onto the ledge p1 stands again", {
    params ["_g"];
    private _d = [_g + 7] call ((call skd_lib_acceptance_m17) get "downTo");
    ["back down: [climb state, feet, states]", _d] call skd_fnc_evidence;
    [_d select 0, "==", "ON_FOOT", "climbed down onto the ledge again, p1 stands on it tied"] call skd_fnc_expect;
}, [_g]] call skd_fnc_step;
