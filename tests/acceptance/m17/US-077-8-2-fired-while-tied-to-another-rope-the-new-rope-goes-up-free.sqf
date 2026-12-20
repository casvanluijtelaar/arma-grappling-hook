// @check US-077-8 Fired while tied on foot to another rope, the gun's new rope goes up free and the shooter stays tied to the first
// @tags acceptance acceptance-m17 US-077 GUN-02 GUN-01
// @setups sp-cba
// @timeout 180
//
// US-077 criterion 8 for a shooter tied on foot to another rope. Tied on foot to the short
// hook's rope at the "wall" scene with another short hook loaded, p1 fires again at the face
// 3 m east, 0.3 m below the lip: a second rope goes up free, and p1 is still tied on foot to the
// first, its feet within 0.1 m.

["fired while tied on foot to another rope", {
    private _m17 = call skd_lib_acceptance_m17;
    (["agh_gunhook_short", 10] call (_m17 get "tied")) params ["_top", "_fy", "_g", "_a"];
    ["p1", { player addMagazine "agh_gunhook_short"; true }] call skd_fnc_on;
    call (_m17 get "load");
    ["p1", { vectorMagnitude velocity player < 0.05 }, "p1 stands still", 5] call skd_fnc_waitUntil;
    private _before = ["p1", { [player getVariable ["agh_climbState", "OFF"], player getVariable ["agh_onRope", objNull], getPosASL player] }] call skd_fnc_on;
    private _seen = count (["server", "agh_decided"] call skd_fnc_events);
    private _shot = [[103, _fy, _top - 0.3]] call (_m17 get "fire");
    private _dec = [_seen] call ((call skd_lib_acceptance_m01) get "decided");
    ["server", { count (allMissionObjects "agh_anchor") == 2 }, "a second rope goes up", 5] call skd_fnc_tryWaitUntil;
    [1, "p1"] call ((call skd_lib_acceptance_m03) get "pass");
    private _s = ["server", { (allMissionObjects "agh_anchor") apply { [_x, _x getVariable ["agh_holder", objNull]] } }] call skd_fnc_on;
    private _after = ["p1", { [player getVariable ["agh_climbState", "OFF"], player getVariable ["agh_onRope", objNull], getPosASL player] }] call skd_fnc_on;
    ["tied: the shot, the decision; the ropes [anchor, holder]; p1 before and after [climb state, rope, feet]", [_shot, _dec, _s, _before, _after]] call skd_fnc_evidence;
    [_dec select 2, "==", "catch", "the second hook catches (the check's staging)"] call skd_fnc_expect;
    [count (_s select { ((_x select 0) isNotEqualTo _a) && { isNull (_x select 1) } }), "==", 1, "the second rope goes up free"] call skd_fnc_expect;
    [_after select [0, 2], "==", ["ON_FOOT", _a], "p1 stays tied on foot to the first rope"] call skd_fnc_expect;
    [(_after select 2) distance (_before select 2), "<", 0.1, "p1 is not moved"] call skd_fnc_expect;
}] call skd_fnc_step;
