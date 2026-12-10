// @check US-011-2 The rope a player put up stays, unchanged and free, after they climb up it and over the top, and another gets on it
// @tags acceptance acceptance-m03 US-011 ROPE-04 PLC-02
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 180
//
// US-011 criterion 2, its first half: "The rope stays after I climb over it." p1 puts the long rope
// up from the top, climbs down to its foot, gets on there, climbs up 3 m with the climb up key,
// is put back on the top and gets on from the top (PLC-02), and climbs over with its key. 5 s
// later the rope is up on the server with the state it had before p1 got on (holder free, length,
// bottom, item, source, facing, count), p1 still draws it, and the other (a soldier local to p1's
// machine) gets on it at its foot. The rope after the placer leaves the mission is US-031.

private _m0 = call skd_lib_acceptance_m00;
private _m3 = call skd_lib_acceptance_m03;
(call (_m3 get "rope")) params ["_top", "_anchor"];
[[100, 125.6, _top]] call ((call skd_lib_acceptance_m02) get "cleanupAt");
private _before = [_anchor] call (_m3 get "srvState");

["p1 climbs the rope and over the top", {
    params ["_top", "_m0", "_m3"];
    [] call (_m3 get "getOnFoot");
    ["p1 climbed to", [3] call (_m0 get "climbTo")] call skd_fnc_evidence;
    ["p1", { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
    ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
    [_top] call (_m0 get "getOnTop");
    ["p1", "Grappling hooks", "agh_climbOver"] call skd_fnc_pressKey;
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "OFF" && { ((getPosASL player) select 2) > (_this select 0) - 0.5 } }, "p1 climbs over onto the top", 20, [_top]] call skd_fnc_waitUntil;
}, [_top, _m0, _m3]] call skd_fnc_step;

["the rope stays as it was, and another gets on it", {
    params ["_anchor", "_before", "_m3"];
    [5] call (_m3 get "pass");
    private _after = [_anchor] call (_m3 get "srvState");
    private _drawn = ["p1", { count ((_this select 0) getVariable ["agh_ropeDrawn", []]) }, [_anchor]] call skd_fnc_on;
    ["the server's rope before p1 got on and 5 s after the climb over; points p1 draws", [_before, _after, _drawn]] call skd_fnc_evidence;
    [_after, "==", _before, "the rope stays up, free and unchanged after p1 climbs over"] call skd_fnc_expect;
    [_drawn, ">", 0, "p1 still draws the rope"] call skd_fnc_expect;
    ([] call (_m3 get "other")) params ["_who", "_other"];
    [_who, _other, _anchor] call (_m3 get "otherOn");
    [_who, _other, _anchor] call (_m3 get "otherOff");
}, [_anchor, _before, _m3]] call skd_fnc_step;
