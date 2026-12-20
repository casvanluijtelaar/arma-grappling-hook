// @check US-079-5 Standing tied on a ledge, climb down at the edge puts the climber back on the rope and takes them down past the ledge
// @tags acceptance acceptance-m17 US-079 CLB-16
// @setups sp-cba
// @timeout 180
//
// US-079 criterion 5, climb down. The ledge of US-079 (the M17 library's "ledge"), p1 standing on
// it tied: climb down (agh_fnc_setClimbInput "down", the climb-down key) puts it on the rope,
// CLIMBING_DOWN, within 3 s, and 1 s on its feet are below the ledge's top.

private _m17 = call skd_lib_acceptance_m17;
([] call (_m17 get "ledge")) params ["_top", "_g", "_a"];

["climb down at the edge", {
    params ["_g"];
    ["p1", { [player, "down"] call agh_fnc_setClimbInput; true }] call skd_fnc_on;
    private _on = ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "CLIMBING_DOWN" }, "p1 climbs down the rope from the ledge", 3] call skd_fnc_tryWaitUntil;
    [1, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    ["p1", { [player, "none"] call agh_fnc_setClimbInput; true }] call skd_fnc_on;
    private _r = ["p1", { [player getVariable ["agh_climbState", "OFF"], getPosASL player] }] call skd_fnc_on;
    ["climbed down from the ledge: [climbing down seen, [climb state, feet]]", [_on, _r]] call skd_fnc_evidence;
    [_on, "==", true, "climb down at the edge puts p1 back on the rope and takes it down"] call skd_fnc_expect;
    [((_r select 1) select 2), "<", _g + 7.8, "p1 is below the ledge"] call skd_fnc_expect;
}, [_g]] call skd_fnc_step;
