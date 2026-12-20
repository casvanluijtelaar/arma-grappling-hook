// @check US-079-1 A climber who climbs down onto a ledge the rope passes stands up on it still tied and steady, crouches there, lets go standing, and "Get on rope" puts them back on the rope
// @tags acceptance acceptance-m17 US-079 CLB-16 CLB-07 GUN-02
// @setups sp-cba
// @timeout 240
//
// US-079 criteria 1 and 2 (climbing down onto a ledge), 3 (on the climber's own machine) and 5
// (let go, Get on rope), CLB-16 and docs/climbing.md, "Ground under the feet". The ledge of US-079
// (the M17 library's "ledge": five 1 m cubes against M00's face under the long placed rope, their
// tops 8 m above the ground), p1 with the gun in hand climbing down onto it from the top:
// 1. It stands up on the ledge, ON_FOOT, standing, tied to the rope it climbed, its feet within
//    0.1 m of the ledge's top, and steady: over 2 s its feet move less than 0.05 m.
// 2. It crouches and stands again, ON_FOOT throughout.
// 3. It lets go: OFF, standing on the ledge, the rope up and free.
// 4. "Get on rope" (agh_fnc_getOn) puts it back on the rope, HOLDING or AT_END.
// US-079-5-1 holds climb down at the edge, US-079-5-2 climb up and back down, US-079-4 the walk.

private _m17 = call skd_lib_acceptance_m17;
([] call (_m17 get "ledge")) params ["_top", "_g", "_a"];

["p1 stands steady on the ledge, tied", {
    params ["_g", "_a"];
    ["p1", {
        acc_m17_steady = [];
        if (!isNil "acc_m17_watchEh") then { removeMissionEventHandler ["EachFrame", acc_m17_watchEh] };
        acc_m17_watchEh = addMissionEventHandler ["EachFrame", { acc_m17_steady pushBack getPosASL player }];
        true
    }] call skd_fnc_on;
    [2, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    private _s = ["p1", {
        removeMissionEventHandler ["EachFrame", acc_m17_watchEh]; acc_m17_watchEh = nil;
        private _p0 = acc_m17_steady select 0;
        [player getVariable ["agh_climbState", "OFF"], stance player, getPosASL player, selectMax (acc_m17_steady apply { _x distance _p0 }), player getVariable ["agh_onRope", objNull]]
    }] call skd_fnc_on;
    ["on the ledge: [climb state, stance, feet, most moved over 2 s, rope]", _s] call skd_fnc_evidence;
    [_s select [0, 2], "==", ["ON_FOOT", "STAND"], "p1 stands on the ledge, tied"] call skd_fnc_expect;
    [abs (((_s select 2) select 2) - (_g + 8)), "<=", 0.1, "p1's feet are on the ledge's top"] call skd_fnc_expect;
    [_s select 3, "<", 0.05, "p1 stands steady: no slide, no jitter"] call skd_fnc_expect;
    [_s select 4, "==", _a, "p1 is tied to the rope it climbed"] call skd_fnc_expect;
}, [_g, _a]] call skd_fnc_step;

["p1 crouches and stands on the ledge", {
    ["p1", { player playActionNow "PlayerCrouch"; true }] call skd_fnc_on;
    ["p1", { stance player isEqualTo "CROUCH" }, "p1 crouches", 5] call skd_fnc_waitUntil;
    ["p1", { player playActionNow "PlayerStand"; true }] call skd_fnc_on;
    ["p1", { stance player isEqualTo "STAND" }, "p1 stands", 5] call skd_fnc_waitUntil;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "ON_FOOT", "p1 stays tied on foot", 2] call skd_fnc_expectOn;
}] call skd_fnc_step;

["p1 lets go standing on the ledge", {
    params ["_g", "_a"];
    ["p1", { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" }, "p1 lets go", 3] call skd_fnc_waitUntil;
    [1, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    private _r = ["p1", { [stance player, getPosASL player] }] call skd_fnc_on;
    private _s = ["server", { [!isNull (_this select 0), (_this select 0) getVariable ["agh_holder", objNull]] }, [_a]] call skd_fnc_on;
    ["let go on the ledge: p1 [stance, feet]; the rope [up, holder]", [_r, _s]] call skd_fnc_evidence;
    [abs (((_r select 1) select 2) - (_g + 8)), "<=", 0.1, "p1 stands on the ledge after letting go"] call skd_fnc_expect;
    [_s, "==", [true, objNull], "the rope stays up and free"] call skd_fnc_expect;
}, [_g, _a]] call skd_fnc_step;

["Get on rope puts p1 back on the rope", {
    params ["_a"];
    ["p1", { [player, _this select 0] call agh_fnc_getOn; true }, [_a]] call skd_fnc_on;
    private _on = ["p1", { (player getVariable ["agh_climbState", "OFF"]) in ["HOLDING", "AT_END"] && { (player getVariable ["agh_onRope", objNull]) isEqualTo (_this select 0) } }, "Get on rope puts p1 back on the rope", 3, [_a]] call skd_fnc_tryWaitUntil;
    [_on, "==", true, "Get on rope puts p1 back on the rope from the ledge"] call skd_fnc_expect;
}, [_a]] call skd_fnc_step;
