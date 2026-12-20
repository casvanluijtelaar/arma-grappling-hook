// @check US-077-8 Fired while hanging on a rope, the gun's rope goes up free and the shooter stays as they are
// @tags acceptance acceptance-m17 US-077 GUN-02 GUN-01
// @setups sp-cba
// @timeout 240
//
// US-077 criterion 8 for a shooter on a rope (US-077-8-2 holds one tied on foot); one in a
// vehicle cannot fire a handgun from the driver's seat, and a passenger's seat that lets them is
// the vehicle's own, so that case is the user's in G7.
// 1. p1 hangs on the long placed rope of M00's 18 m face, 9 m below the top, with the short hook
//    in the gun, looks away from the wall (setDir, as a player turns their view; a hook leaving
//    0.8 m before the eyes of a climber facing the wall starts inside it) and fires at a 9 m
//    block 11 m behind it, 0.3 m below its lip: a second rope goes up, free (no holder), and p1 is
//    still on the first rope, in the same climb state, its feet within 0.3 m.

private _m17 = call skd_lib_acceptance_m17;

["fired while hanging on a rope", {
    private _m17 = call skd_lib_acceptance_m17;
    ([["agh_gunhook_short"]] call (_m17 get "placed")) params ["_top", "_a"];
    [_top - 9 - 1] call ((call skd_lib_acceptance_m02) get "holdAt");
    call (_m17 get "load");
    private _before = ["p1", { [player getVariable ["agh_climbState", "OFF"], player getVariable ["agh_onRope", objNull], getPosASL player] }] call skd_fnc_on;
    private _seen = count (["server", "agh_decided"] call skd_fnc_events);
    // A climber faces the wall, where a hook leaving 0.8 m before the eyes would start inside it;
    // p1 looks away from the wall, south, as a player turns their view, and fires at the 9 m
    // block 11 m behind it, 0.3 m below its lip.
    private _g = _top - 18;
    ["Land_VR_Block_04_F", [100, 108.5, _g]] call ((call skd_lib_acceptance_m02) get "make");
    ["p1", { player setDir 180; true }] call skd_fnc_on;
    private _shot = [[100, 113.75, _g + 8.7]] call (_m17 get "fire");
    private _dec = [_seen] call ((call skd_lib_acceptance_m01) get "decided");
    ["server", { count (allMissionObjects "agh_anchor") == 2 }, "a second rope goes up", 5] call skd_fnc_tryWaitUntil;
    private _s = ["server", { (allMissionObjects "agh_anchor") apply { [_x getVariable ["agh_source", ""], _x getVariable ["agh_holder", objNull]] } }] call skd_fnc_on;
    private _after = ["p1", { [player getVariable ["agh_climbState", "OFF"], player getVariable ["agh_onRope", objNull], getPosASL player] }] call skd_fnc_on;
    ["hanging: the shot, the decision; the ropes [source, holder]; p1 before and after [climb state, rope, feet]", [_shot, _dec, _s, _before, _after]] call skd_fnc_evidence;
    [_dec select 2, "==", "catch", "the gun's hook catches (the check's staging)"] call skd_fnc_expect;
    [_s select { (_x select 0) isEqualTo "gun" }, "==", [["gun", objNull]], "the gun's rope goes up free"] call skd_fnc_expect;
    [_after select [0, 2], "==", _before select [0, 2], "p1 stays on its rope as it was"] call skd_fnc_expect;
    [(_after select 2) distance (_before select 2), "<", 0.3, "p1 is not moved"] call skd_fnc_expect;
}] call skd_fnc_step;

