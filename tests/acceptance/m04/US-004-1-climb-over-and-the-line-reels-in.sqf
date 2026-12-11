// @check US-004-1 Climbing over at the top, the rider stands on the roof and the line reels into the gun, leaving nothing on the edge or the ground
// @tags acceptance acceptance-m04 US-004 US-003 GUN-02 GUN-03 CLB-06 CLB-08
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 180
//
// US-004 criterion 1, US-003 criterion 4's "until I climb over" and GUN-03. p1 rides the line to
// the top and presses climb over: it ends off the line on the block's top, standing, its feet
// within 0.5 m of the top's height and behind the lip. The server has the gun REELING and then
// LOADED after the line out, from the line anchor to the hands the server had just before, over
// the reel-in speed, within 0.5 s (spec/04-functional-requirements.md, section 1, "The grapple
// gun as a check times it"). Nothing of the line stays: no line anchor, rope or missed hook on
// the server, none on p1's machine, and p1 draws no rope segment at the face. p1's gun holds its
// hook again.

private _m4 = call skd_lib_acceptance_m04;
([] call (_m4 get "begin")) params ["_top", "_fy"];
([_top, _fy] call (_m4 get "onLine")) params ["_line"];
private _unit = ["p1"] call skd_fnc_player;

["p1 rides to the top and climbs over", {
    params ["_line", "_unit", "_top", "_fy"];
    private _m4 = call skd_lib_acceptance_m04;
    ["p1", "Grappling hooks", "agh_climbUp", "down"] call skd_fnc_pressKey;
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "AT_TOP" }, "p1 rides up the line to the top", 30] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_climbUp", "up"] call skd_fnc_pressKey;
    private _out = ["server", { (getPosASL (_this select 0)) distance ([_this select 0] call agh_fnc_ropeHands) }, [_line]] call skd_fnc_on;
    ["server", { _this call ((call skd_lib_acceptance_m04) get "gsWatch") }, [_unit]] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_climbOver"] call skd_fnc_pressKey;
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" && { isNull (player getVariable ["agh_onRope", objNull]) } && { call ((call skd_lib_acceptance_m00) get "standing") } }, "p1 climbs over and stands", 20] call skd_fnc_waitUntil;
    private _p = ["p1", { getPosASL player }] call skd_fnc_on;
    ["p1 after the climb over; the top; the lip's y", [_p, _top, _fy]] call skd_fnc_evidence;
    [abs ((_p select 2) - _top), "<", 0.5, "p1 stands on the top"] call skd_fnc_expect;
    [_p select 1, ">", _fy, "p1 stands behind the lip, on the roof"] call skd_fnc_expect;
    [_unit, _out, "the reel after the climb over"] call (_m4 get "reelHolds");
}, [_line, _unit, _top, _fy]] call skd_fnc_step;

["nothing of the line stays, and the gun holds its hook", {
    params ["_unit"];
    private _m4 = call skd_lib_acceptance_m04;
    [0, 0, "after the climb over:"] call (_m4 get "nothingLeft");
    ["p1", { player ammo "agh_gun" }, "==", 1, "p1's gun holds its hook again", 5] call skd_fnc_expectOn;
}, [_unit]] call skd_fnc_step;
