// @check US-005-2 From the edge p1 placed its hook on, it gets on from the top, hangs at the anchor, and climbs down or slides down to the ground, ending up standing
// @tags acceptance acceptance-m02 US-005 PLC-02 CLB-01 CLB-06 CLB-07
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 240
//
// US-005 criteria 2 and 3. p1 places the long hook on the 18 m face's top and, standing on the
// top, chooses "Get on rope": it hangs at the anchor, AT_TOP, its feet straight below the anchor
// along the face (within 0.1 m) and 1 to 2.5 m below it. From there it slides down with the key
// to 3 m above the ground and climbs down with the key to the ground: the climb ends there, off
// the rope, and p1 stands on the ground (CLB-07). Then again from the top, sliding with the key
// all the way to the ground.

private _m0 = call skd_lib_acceptance_m00;
call (_m0 get "cleanup");
private _top = call (_m0 get "scene");
private _anchor = [_top] call (_m0 get "putUp");

private _toGround = {
    params ["_key", "_anchor"];
    private _g = getTerrainHeightASL [100, 124];
    ["p1", "Grappling hooks", _key, "down"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "OFF", format ["%1 down to the ground ends the climb", _key], 30] call skd_fnc_expectOn;
    ["p1", "Grappling hooks", _key, "up"] call skd_fnc_pressKey;
    ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 is on the ground and still", 10] call skd_fnc_waitUntil;
    private _r = ["p1", { [getPosASL player, (getPosASL player select 2) - getTerrainHeightASL getPosASL player, lifeState player, animationState player, isNull (player getVariable ["agh_onRope", objNull])] }] call skd_fnc_on;
    [format ["on the ground after %1: feet ASL, height above the ground, life state, animation, off the rope", _key], _r] call skd_fnc_evidence;
    ["p1", { call ((call skd_lib_acceptance_m00) get "standing") }, "==", true, "p1 stands, awake and on its feet", 5] call skd_fnc_expectOn;
    [(_r select 1) < 0.2 && { _r select 4 }, "==", true, "p1 is on the ground, off the rope"] call skd_fnc_expect;
    ["server", { isNull ((_this select 0) getVariable ["agh_holder", objNull]) }, "==", true, "the server has the rope free", 5, [_anchor]] call skd_fnc_expectOn;
};

["get on from the top and hang at the anchor", {
    params ["_top", "_anchor"];
    [_top] call ((call skd_lib_acceptance_m00) get "getOnTop");
    private _d = ["p1", { (getPosASL player) vectorDiff (getPosASL (_this select 0)) }, [_anchor]] call skd_fnc_on;
    ["feet less the anchor, AT_TOP", _d] call skd_fnc_evidence;
    [abs (_d select 0) < 0.1 && { (_d select 2) < -1 } && { (_d select 2) > -2.5 }, "==", true, "p1 hangs at the anchor, straight below it"] call skd_fnc_expect;
}, [_top, _anchor]] call skd_fnc_step;

["slide to 3 m and climb down to the ground", {
    params ["_toGround", "_anchor"];
    [getTerrainHeightASL [100, 124] + 3, "slide"] call ((call skd_lib_acceptance_m02) get "holdAt");
    ["agh_climbDown", _anchor] call _toGround;
}, [_toGround, _anchor]] call skd_fnc_step;

["get on from the top again and slide to the ground", {
    params ["_toGround", "_anchor", "_top"];
    [_top] call ((call skd_lib_acceptance_m00) get "getOnTop");
    ["agh_slide", _anchor] call _toGround;
}, [_toGround, _anchor, _top]] call skd_fnc_step;

call (_m0 get "takeDown");
