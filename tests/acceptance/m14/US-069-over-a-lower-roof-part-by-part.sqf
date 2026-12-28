// @check US-069 A hook fired onto a roof with a lower roof below its edge leaves a rope that hangs to the lower roof, lies across it and hangs on to the ground, and p1 climbs it part by part, up and down
// @tags acceptance acceptance-m14 US-069 ROPE-01 CLB-13 CLB-16 MP-01 M17-006
// @setups sp-cba
// @timeout 200
//
// US-069 criteria 1, 3, 4 and 5. A VR block stands on another, its face 3 m back, so a lower roof
// 9 m up and 3 m deep sticks out below the upper roof 18 m up. p1 fires the long gun hook from the
// ground. Then p1 goes all the way up by hand, a part at a time, and all the way down again.

private _m14 = call skd_lib_acceptance_m14;
[["agh_gunhook_long"], ["agh_gun"]] call (_m14 get "begin");
private _g = getTerrainHeightASL [130, 120];
private _boxes = [[130, 137, _g] call (_m14 get "block"), [130, 140, _g + 9] call (_m14 get "block")];
private _faceUp = 134.75;
private _faceLow = 131.75;

["p1 fires at the upper roof's edge from the ground, and the rope is up", {
    params ["_g", "_faceUp"];
    private _m14 = call skd_lib_acceptance_m14;
    private _m17 = call skd_lib_acceptance_m17;
    [[130, 118, _g]] call (_m17 get "standAt");
    call (_m17 get "load");
    private _before = call (_m14 get "ropes");
    ["the shot", [[130, _faceUp + 0.3, _g + 18.05]] call (_m17 get "fire")] call skd_fnc_evidence;
    acc_m14_rope = [_before] call (_m14 get "newRope");
}, [_g, _faceUp]] call skd_fnc_step;
private _a = acc_m14_rope;

["the rope hangs in two parts and runs through neither roof", {
    params ["_a", "_g", "_boxes"];
    private _m14 = call skd_lib_acceptance_m14;
    private _was = ["server", { _this call ((call skd_lib_acceptance_m14) get "read") }, [_a]] call skd_fnc_on;
    [_was select 0, "==", true, "the hook holds on the upper roof's edge"] call skd_fnc_expect;
    private _ends = (_was select 2) apply { [round (((_x select 0) select 2) - _g), round (((_x select 1) select 2) - _g)] };
    [_ends, "==", [[18, 9], [9, 0]], "the rope has a part from the upper roof to the lower one, and a part from there to the ground"] call skd_fnc_expect;
    [["server", { _this call ((call skd_lib_acceptance_m14) get "inside") }, [_a, _boxes]] call skd_fnc_on, "==", [0, 0], "no point of the rope lies inside a roof, or at the map's origin"] call skd_fnc_expect;
    private _alike = [_a, ["p1"]] call ((call skd_lib_acceptance_m03) get "seenAlike");
    [(_alike select 0) select 1, "<", 1, "p1 draws the rope within 1 m of the server's"] call skd_fnc_expect;
    acc_m14_was = _was;
}, [_a, _g, _boxes]] call skd_fnc_step;
private _was = acc_m14_was;

["up the lower part, over onto the lower roof", {
    params ["_a", "_g", "_faceLow", "_was"];
    private _m14 = call skd_lib_acceptance_m14;
    // Nothing in hand, so p1 climbs hand over hand.
    ["p1", { player action ["SwitchWeapon", player, player, 100]; true }] call skd_fnc_on;
    private _x = (((_was select 2) select 1) select 1) select 0;
    [_a, [_x, _faceLow - 1.2, _g], 0, 1] call (_m14 get "getOn");
    ["agh_climbUp", ["AT_TOP"], 40] call (_m14 get "until");
    private _z = ["p1", { (getPosASL player) select 2 }] call skd_fnc_on;
    [_z, "<", _g + 9, "p1 stops below the lower roof's edge"] call skd_fnc_expect;
    call (_m14 get "over");
    private _now = [_a, _g + 9, _was, "over onto the lower roof"] call (_m14 get "offOnto");
    [(_now select 1) select 1, ">", _faceLow, "p1 is on the lower roof, behind its edge"] call skd_fnc_expect;
}, [_a, _g, _faceLow, _was]] call skd_fnc_step;

["facing the wall, up the part above and down it again onto the lower roof", {
    params ["_a", "_g", "_faceLow", "_was"];
    private _m14 = call skd_lib_acceptance_m14;
    private _x = (((_was select 2) select 0) select 1) select 0;
    [_a, [_x, _faceLow + 1.4, _g + 9], 0, 0] call (_m14 get "getOn");
    ["agh_climbUp", ["AT_TOP"], 40] call (_m14 get "until");
    private _z = ["p1", { (getPosASL player) select 2 }] call skd_fnc_on;
    [abs (_z - (_g + 17)), "<", 1.2, "p1 hangs at the top of the part above, below the upper roof's edge"] call skd_fnc_expect;
    ["agh_climbDown", ["OFF"], 40] call (_m14 get "until");
    [_a, _g + 9, _was, "climbed down onto the lower roof"] call (_m14 get "offOnto");
}, [_a, _g, _faceLow, _was]] call skd_fnc_step;

["facing out, onto the lower part from its top and down to the ground", {
    params ["_a", "_g", "_faceLow", "_was"];
    private _m14 = call skd_lib_acceptance_m14;
    private _x = (((_was select 2) select 1) select 0) select 0;
    private _s = [_a, [_x, _faceLow + 1.2, _g + 9], 180, 1] call (_m14 get "getOn");
    [_s, "==", "AT_TOP", "p1 gets on the lower part from the top"] call skd_fnc_expect;
    ["agh_climbDown", ["OFF"], 60] call (_m14 get "until");
    private _now = [_a, _g, _was, "climbed down to the ground"] call (_m14 get "offOnto");
    [_now select 4, "==", 0, "p1 is unhurt"] call skd_fnc_expect;
}, [_a, _g, _faceLow, _was]] call skd_fnc_step;
