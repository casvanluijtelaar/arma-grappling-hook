// @check US-070-4 At a window too low to stand in, with room to crouch on its sill, climb over steps p1 in through it, crouched on the sill and off the rope
// @tags acceptance acceptance-m02 US-070 US-071 CLB-08 CLB-15 M02-008
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 150
//
// US-070 criterion 4 and US-071 criterion 5's window sill (CLB-15, CLB-08). The window: at
// [190, 140] a VR block (Land_VR_Block_04_F) on the ground and another 10.4 m above its base,
// their south faces one plane, y = 134.75, leaving a gap 1.4 m high, too low to stand in, whose
// sill is the lower block's top, 9 m above the ground. The room to climb over by default, 1.0 m
// high from 0.15 m above the lip, 0.8 m deep and 0.6 m wide (spec/04-functional-requirements.md,
// section 1), fits in it. p1 places the long hook on the upper block's lip and climbs down from
// the top until climb over is offered with its feet near the sill, presses it, and ends crouched
// on the sill, inside the plane, off the rope. When climb over leaves p1 on the rope, the
// evidence holds p1's feet, its climb state, whether climb over is still offered and every
// agh_refused raised on p1.

private _acc = call skd_lib_acceptance_m02;
private _m0 = call skd_lib_acceptance_m00;
private _g = getTerrainHeightASL [190, 130];
private _FY = 134.75;
["Land_VR_Block_04_F", [190, 140, _g]] call (_acc get "make");
["Land_VR_Block_04_F", [190, 140, _g + 10.4]] call (_acc get "make");
call (_m0 get "cleanup");
[[190, 133.9, _g]] call (_acc get "cleanupAt");

["at a window too low to stand in, climb over steps p1 in onto the sill", {
    params ["_g", "_FY"];
    private _top2 = _g + 19.4;
    [[190, 135.6, _top2], 180, "agh_placed_long", "Place hook (30 m)"] call ((call skd_lib_acceptance_m02) get "putUpAt");
    [[190, 135.6, _top2], 180] call ((call skd_lib_acceptance_m02) get "getOnAt");
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "AT_TOP", "p1 hangs at the top", 5] call skd_fnc_expectOn;
    ["p1", "Grappling hooks", "agh_climbDown", "down"] call skd_fnc_pressKey;
    ["p1", { ["Climb over"] call ((call skd_lib_acceptance_m02) get "offered") }, "climb over is offered as p1's feet reach the sill", 60] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_climbDown", "up"] call skd_fnc_pressKey;
    private _feet = ["p1", { getPosASL player }] call skd_fnc_on;
    ["p1", { call ((call skd_lib_acceptance_m02) get "listen") }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_climbOver"] call skd_fnc_pressKey;
    private _over = ["p1", { player getVariable ["agh_climbState", "OFF"] isEqualTo "OFF" }, "p1 is over", 10] call skd_fnc_tryWaitUntil;
    if (!_over) then {
        ["climb over did nothing: [feet, climb state, climb over still offered, agh_refused raised]", ["p1", { [getPosASL player, player getVariable ["agh_climbState", "OFF"], ["Climb over"] call ((call skd_lib_acceptance_m02) get "offered"), acc_m02_refused] }] call skd_fnc_on] call skd_fnc_evidence;
    };
    ["p1", { call ((call skd_lib_acceptance_m02) get "unlisten") }] call skd_fnc_on;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "OFF", "p1 is over", 1] call skd_fnc_expectOn;
    private _r = ["p1", { [getPosASL player, stance player, isNull (player getVariable ["agh_onRope", objNull])] }] call skd_fnc_on;
    ["the window: feet when climb over was offered; feet, stance, off the rope after it", [_feet, _r]] call skd_fnc_evidence;
    [abs ((((_r select 0)) select 2) - (_g + 9)), "<", 0.3, "p1 is on the sill"] call skd_fnc_expect;
    [(((_r select 0)) select 1) - _FY, ">", 0, "p1 is in through the window"] call skd_fnc_expect;
    [_r select 1, "==", "CROUCH", "p1 ends crouched"] call skd_fnc_expect;
    [_r select 2, "==", true, "p1 is off the rope"] call skd_fnc_expect;
}, [_g, _FY]] call skd_fnc_step;
