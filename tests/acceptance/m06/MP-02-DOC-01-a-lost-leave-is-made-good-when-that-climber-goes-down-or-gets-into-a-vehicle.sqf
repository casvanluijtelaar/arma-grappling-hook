// @check MP-02 Where the server never heard that p1 let go, it frees the rope once p1 falls unconscious or gets into a vehicle, as the README tells an admin
// @tags acceptance acceptance-m06 MP-02 DOC-01 US-054 MP-05
// @setups sp-cba dedicated-hc-cba
// @timeout 120
//
// README.md, "Remote execution: the whitelist" (DOC-01): where agh_fnc_srvLeave is blocked, "nobody
// else can use that rope until that climber next chooses "Get on rope" at any rope, falls
// unconscious, dies, gets into a vehicle or leaves the game"; MP-02 ("Every way a player comes off a
// rope frees it on the server: ... unconsciousness ..., death, being put into a vehicle ..., and
// leaving the game"); and docs/multiplayer.md, "Disconnect": the server looks at the holder twice a
// second. The next request to get on is held by MP-02-a-leave-the-server-never-heard, a holder who
// dies by CLB-10-MP-02, leaving by M03's PLAT-09.
// A long rope hangs on M00's face. p1 gets on, agh_fnc_srvLeave is blocked on the server
// (acceptance_m06, "block") and stays blocked, and p1 lets go: 2 s later the server still has p1 as
// the holder. Then, once each, p1, on its feet on the ground:
// 1. falls unconscious: the server has the rope free within 2 s;
// 2. on the rope again and its leave lost again, gets into a quad bike: the same.

private _m6 = call skd_lib_acceptance_m06;
call (_m6 get "cleanup");
[{
    player setUnconscious false;
    if (vehicle player isNotEqualTo player) then { moveOut player };
}, [], "p1"] call skd_fnc_cleanup;
private _top = call ((call skd_lib_acceptance_m00) get "scene");
([_top, [99]] call (_m6 get "ropes")) params ["_a"];
private _p1 = ["p1"] call skd_fnc_player;
private _quad = ["B_Quadbike_01_F", [99, 115, getTerrainHeightASL [99, 115]]] call ((call skd_lib_acceptance_m02) get "make");

// (body) p1 gets on _a and lets go, and the server never hears it: it keeps p1 as the holder.
private _lost = {
    params ["_a", "_p1"];
    [_a, 99] call ((call skd_lib_acceptance_m06) get "getOn");
    ["server", { [["agh_fnc_srvLeave"]] call ((call skd_lib_acceptance_m06) get "block") }, "==", true, "the server does not run agh_fnc_srvLeave", 2] call skd_fnc_expectOn;
    ["p1", { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" && { call ((call skd_lib_acceptance_m00) get "landed") } }, "p1 is off the rope and lands", 15] call skd_fnc_waitUntil;
    ["server", { (acc_m06_blocked get "agh_fnc_srvLeave") > 0 }, "the server never runs p1's leave", 5] call skd_fnc_waitUntil;
    [2] call ((call skd_lib_acceptance_m03) get "pass");
    ["server", { (_this select 0) getVariable ["agh_holder", objNull] }, "==", _p1, "the server keeps p1 as the holder 2 s after the lost leave", 1, [_a]] call skd_fnc_expectOn;
};

["p1 falls unconscious", {
    params ["_a", "_p1", "_lost"];
    [_a, _p1] call _lost;
    ["p1", { player setUnconscious true; true }] call skd_fnc_on;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "==", true, "the server has the rope free once p1 is unconscious", 2, [_a]] call skd_fnc_expectOn;
    ["p1", { player setUnconscious false; true }] call skd_fnc_on;
    ["p1", { lifeState player in ["HEALTHY", "INJURED"] }, "p1 wakes", 20] call skd_fnc_waitUntil;
    ["server", { call ((call skd_lib_acceptance_m06) get "giveBack") }] call skd_fnc_on;
}, [_a, _p1, _lost]] call skd_fnc_step;

["p1 gets into a vehicle", {
    params ["_a", "_p1", "_lost", "_quad"];
    [_a, _p1] call _lost;
    ["p1", { player moveInDriver (_this select 0); true }, [_quad]] call skd_fnc_on;
    ["p1", { vehicle player isEqualTo (_this select 0) }, "p1 is in the vehicle", 5, [_quad]] call skd_fnc_waitUntil;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "==", true, "the server has the rope free once p1 is in a vehicle", 2, [_a]] call skd_fnc_expectOn;
    ["p1", { moveOut player; true }] call skd_fnc_on;
    ["server", { call ((call skd_lib_acceptance_m06) get "giveBack") }] call skd_fnc_on;
}, [_a, _p1, _lost, _quad]] call skd_fnc_step;
