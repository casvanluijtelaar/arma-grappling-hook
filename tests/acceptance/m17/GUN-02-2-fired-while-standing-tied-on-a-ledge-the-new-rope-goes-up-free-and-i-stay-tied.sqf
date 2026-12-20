// @check GUN-02-2 Fired while standing tied on a ledge, the gun's new rope goes up held by nobody, and the shooter stays tied on foot to the rope they stand on
// @tags acceptance acceptance-m17 GUN-02 GUN-01 CLB-16 M17-012
// @setups sp-cba
// @timeout 240
//
// GUN-02's "held by nobody, the shooter included" for a holder on foot (CLB-16). p1 stands tied
// on the ledge of US-079 (M00's 18 m face, the ledge 8 m up) with the short gun hook loaded,
// looks away from the wall (setDir, as a player turns their view) and fires at a 9 m block 11 m
// behind it, 0.3 m below its lip: a second rope goes up, held by nobody, and p1 is still ON_FOOT
// on the first rope, its feet within 0.1 m of where they were.

private _m17 = call skd_lib_acceptance_m17;
([["agh_gunhook_short"]] call (_m17 get "ledge")) params ["_top", "_g", "_a"];

["fired while standing tied on a ledge", {
    params ["_top", "_g", "_a"];
    private _m17 = call skd_lib_acceptance_m17;
    call (_m17 get "load");
    ["Land_VR_Block_04_F", [100, 108.5, _g]] call ((call skd_lib_acceptance_m02) get "make");
    ["p1", { player setDir 180; true }] call skd_fnc_on;
    ["p1", { vectorMagnitude velocity player < 0.05 && { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "ON_FOOT" } }, "p1 stands still, tied on the ledge", 5] call skd_fnc_waitUntil;
    private _before = ["p1", { [player getVariable ["agh_climbState", "OFF"], player getVariable ["agh_onRope", objNull], getPosASL player] }] call skd_fnc_on;
    private _seen = count (["server", "agh_decided"] call skd_fnc_events);
    private _shot = [[100, 113.75, _g + 8.7]] call (_m17 get "fire");
    private _dec = [_seen] call ((call skd_lib_acceptance_m01) get "decided");
    ["server", { count (allMissionObjects "agh_anchor") == 2 }, "a second rope goes up", 5] call skd_fnc_tryWaitUntil;
    [1, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    private _s = ["server", { (allMissionObjects "agh_anchor") apply { [_x, _x getVariable ["agh_source", ""], _x getVariable ["agh_holder", objNull]] } }] call skd_fnc_on;
    private _after = ["p1", { [player getVariable ["agh_climbState", "OFF"], player getVariable ["agh_onRope", objNull], getPosASL player] }] call skd_fnc_on;
    ["on the ledge: the shot, the decision; the ropes [anchor, source, holder]; p1 before and after [climb state, rope, feet]", [_shot, _dec, _s, _before, _after]] call skd_fnc_evidence;
    [_dec select 2, "==", "catch", "the gun's hook catches (the check's staging)"] call skd_fnc_expect;
    [(_s select { (_x select 0) isNotEqualTo _a }) apply { [_x select 1, _x select 2] }, "==", [["gun", objNull]], "the gun's rope goes up held by nobody"] call skd_fnc_expect;
    [_after select [0, 2], "==", ["ON_FOOT", _a], "p1 stays tied on foot to the rope it stands on"] call skd_fnc_expect;
    [(_after select 2) distance (_before select 2), "<", 0.1, "p1 is not moved"] call skd_fnc_expect;
}, [_top, _g, _a]] call skd_fnc_step;
