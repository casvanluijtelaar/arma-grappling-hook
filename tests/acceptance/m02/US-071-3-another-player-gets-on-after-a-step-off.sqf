// @check US-071-3 After p1 steps off its rope onto a ledge beside it, the rope hangs free and another player gets on it; a forged step off for p1 sent from p2's machine does nothing
// @tags acceptance acceptance-m02 US-071 US-073 CLB-15 ROPE-01 AUTH-03
// @setups dedicated-two-cba dedicated-two-cba-ace
// @timeout 240
//
// US-071 criterion 3 and US-073 criterion 3 from another player's machine; waits on DEF-07 for
// a machine that runs two players. The ledge of acceptance/m02/US-071 (two 1 m VR cubes beside
// M00's face, x 102 to 104, top 15 m above the sea). p1 hangs with 6.85 m of rope above its hip,
// its feet about 0.25 m above the ledge's top, as acceptance/m02/US-071 hangs it: with 6.6 m the feet
// hang at the 0.5 m bound of the reach to step off (tests/acceptance/docs/m17-suite.md);
// p2's machine calls agh_fnc_srvClimbOver [p1] on the server: nothing happens, p1 stays on the
// rope. p1 walks the wall to the ledge and steps off it with climb over. p2 sees the rope free
// (agh_holder objNull) and hanging from the lip, stands at the top and gets on with "Get on rope":
// p2 is on it, AT_TOP, and the server has p2 as the holder.

private _acc = call skd_lib_acceptance_m02;
["Land_VR_Shape_01_cube_1m_F", [102.5, 124.25, 14]] call (_acc get "make");
["Land_VR_Shape_01_cube_1m_F", [103.5, 124.25, 14]] call (_acc get "make");
(call (_acc get "onRope")) params ["_top", "_anchor"];
private _p1 = ["p1"] call skd_fnc_player;
private _p2 = ["p2"] call skd_fnc_player;
[_top - 6.85 - 1.0] call (_acc get "holdAt");

["a climb over for p1 forged on p2's machine does nothing", {
    params ["_anchor", "_p1"];
    ["p2", { [_this select 0] remoteExecCall ["agh_fnc_srvClimbOver", 2]; true }, [_p1]] call skd_fnc_on;
    private _t = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", { diag_tickTime > (_this select 0) + 3 }, "3 s pass", 6, [_t]] call skd_fnc_waitUntil;
    ["p1", { [player getVariable ["agh_climbState", "OFF"], !isNull (player getVariable ["agh_onRope", objNull])] }, "==", ["HOLDING", true], "p1 stays on the rope", 2] call skd_fnc_expectOn;
    ["server", { (_this select 0) getVariable ["agh_holder", objNull] }, "==", _p1, "the server still has p1 as the holder", 2, [_anchor]] call skd_fnc_expectOn;
}, [_anchor, _p1]] call skd_fnc_step;

["p1 steps off onto the ledge and p2 gets on the rope", {
    params ["_anchor", "_top", "_p2"];
    ["p1", "Grappling hooks", "agh_moveRight", "down"] call skd_fnc_pressKey;
    ["p1", { ["Climb over"] call ((call skd_lib_acceptance_m02) get "offered") }, "climb over is offered at the ledge", 20] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_climbOver"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "OFF", "p1 is over", 10] call skd_fnc_expectOn;
    ["p1", "Grappling hooks", "agh_moveRight", "up"] call skd_fnc_pressKey;
    ["p2", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "p2 sees the rope free", 5, [_anchor]] call skd_fnc_waitUntil;
    ["p2", { private _d = (_this select 0) getVariable ["agh_ropeDrawn", []]; count _d > 1 && { ((_d select (count _d - 1)) select 2) < ((_d select 0) select 2) - 10 } }, "p2 sees the rope hanging from its anchor", 5, [_anchor]] call skd_fnc_waitUntil;
    ["p2", [100, 125.6, _top], 180] call skd_fnc_place;
    ["p2", _p2, "Get on rope", 10] call skd_fnc_useAction;
    ["p2", { player getVariable ["agh_climbState", "OFF"] }, "==", "AT_TOP", "p2 gets on the rope", 10] call skd_fnc_expectOn;
    ["server", { (_this select 0) getVariable ["agh_holder", objNull] }, "==", _p2, "the server has p2 as the holder", 5, [_anchor]] call skd_fnc_expectOn;
    // p2 climbs back over at the top, so that the rope is free for the cleanup to retrieve.
    ["p2", "Grappling hooks", "agh_climbOver"] call skd_fnc_pressKey;
    ["p2", { player getVariable ["agh_climbState", "OFF"] }, "==", "OFF", "p2 climbs back over", 10] call skd_fnc_expectOn;
}, [_anchor, _top, _p2]] call skd_fnc_step;
