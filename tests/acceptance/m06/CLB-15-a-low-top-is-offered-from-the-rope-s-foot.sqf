// @check CLB-15 With the edge drop set to 0.5 m, climb over is offered to a climber whose feet are 0 to 0.4 m above the ground beside a 1 m high top in reach, as it is from 0.6 m, and at the default drop of 1.5 m at none of those heights
// @tags acceptance acceptance-m06 CLB-15 ROPE-03 CFG-01 US-071 M06-011
// @setups sp-cba
// @timeout 120
//
// CLB-15: climb over "is offered while the player's own machine finds such a top in reach": a top
// with the drop of the edge check (ROPE-03, part 2, "nothing within the drop setting below the
// lip"), at a lip within the reach to step off, 1.0 m across the ground and from 0.5 m below the
// feet to 1.0 m above them (section 1). The drop setting, agh_edgeDrop, goes from 0.5 to 5 m.
// At 0.5 m a top 1 m above the ground has its drop, and p1 at the rope's foot has its lip in reach.
// Two 1 m VR cubes stand on the ground beside the rope, their near side 0.7 m to p1's right. p1
// gets on at the foot and climbs; at each height of its feet, standing still, climb over is offered
// within 2 s, the look running twice a second.
// 1. The control: with the feet 0.6 m up it is offered, so the top is one the mod takes.
// 2. With the feet 0, 0.2 and 0.4 m up, the lip 0.6 to 1.0 m above them, it is offered too.
// 3. At the default drop, 1.5 m, the ground 1 m below the lip lies within the drop, so the top is a
//    step and no edge (ROPE-03, part 2): it is offered at none of the four heights.

private _m2 = call skd_lib_acceptance_m02;
call ((call skd_lib_acceptance_m06) get "cleanup");
private _old = ["server", { agh_edgeDrop }] call skd_fnc_on;
[{ ["agh_edgeDrop", _this select 0, 0, "server", false] call CBA_settings_fnc_set }, [_old], "server"] call skd_fnc_cleanup;
(call (_m2 get "onRope")) params ["", "_anchor"];
["p1", { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
private _ground = ["p1", { getTerrainHeightASL [100, 124] }] call skd_fnc_on;
{ ["Land_VR_Shape_01_cube_1m_F", [_x, 124.25, _ground]] call (_m2 get "make") } forEach [101.2, 102.2];
["server", { ["agh_edgeDrop", 0.5, 0, "server", false] call CBA_settings_fnc_set; true }] call skd_fnc_on;
["p1", { agh_edgeDrop }, "==", 0.5, "p1 has the edge drop of 0.5 m", 5] call skd_fnc_expectOn;
// (body) p1 gets on at the foot and climbs: [the feet above the ground, climb over offered] at each height.
private _climb = {
    params ["_anchor", "_ground"];
    [_anchor, 100] call ((call skd_lib_acceptance_m06) get "getOn");
    private _out = [0, 0.2, 0.4, 0.6] apply {
        ["p1", { [player, "up"] call agh_fnc_setClimbInput; true }] call skd_fnc_on;
        ["p1", { (getPosASL player) select 2 >= (_this select 0) }, format ["p1's feet are %1 m up", _x], 10, [_ground + _x]] call skd_fnc_waitUntil;
        ["p1", { [player, "none"] call agh_fnc_setClimbInput; true }] call skd_fnc_on;
        private _ok = ["p1", { ["Climb over"] call ((call skd_lib_acceptance_m02) get "offered") }, "climb over is offered", 2] call skd_fnc_tryWaitUntil;
        [(["p1", { (getPosASL player) select 2 }] call skd_fnc_on) - _ground, _ok]
    };
    ["p1", { [player] call agh_fnc_letGo; true }] call skd_fnc_on;
    ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
    _out
};
private _read = [_anchor, _ground] call _climb;
["[the feet above the ground, m; climb over offered]; the lip is 1 m above it", _read] call skd_fnc_evidence;
[(_read select 3) select 1, "==", true, "climb over is offered with the feet 0.6 m up"] call skd_fnc_expect;
[(_read select [0, 3]) apply { _x select 1 }, "==", [true, true, true], "climb over is offered with the feet 0, 0.2 and 0.4 m up, the lip within 1.0 m above them"] call skd_fnc_expect;

["server", { ["agh_edgeDrop", 1.5, 0, "server", false] call CBA_settings_fnc_set; true }] call skd_fnc_on;
["p1", { agh_edgeDrop }, "==", 1.5, "p1 has the edge drop of 1.5 m", 5] call skd_fnc_expectOn;
private _default = [_anchor, _ground] call _climb;
["the same at the default drop of 1.5 m", _default] call skd_fnc_evidence;
[_default apply { _x select 1 }, "==", [false, false, false, false], "at the default drop the 1 m high top is no edge, and climb over is not offered"] call skd_fnc_expect;
