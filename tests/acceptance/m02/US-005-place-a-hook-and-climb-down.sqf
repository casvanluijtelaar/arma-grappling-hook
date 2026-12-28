// @check US-005 A hook placed at a roof's edge leaves a rope straight down the face, past a sill, to the first thing p1 can stand on, a balcony or else the ground, and p1 gets on it at the top and comes down onto its feet there
// @tags acceptance acceptance-m02 US-005 PLC-01 PLC-02 ROPE-01 CLB-07
// @setups sp-cba
// @timeout 150
//
// US-005 criteria 1 to 3. M00's face, 18 m high, with a sill 0.3 m deep at 13 m and at first a balcony 1 m deep
// at 9 m. p1 climbs down onto the balcony, then, the balcony gone, slides to the ground.

private _m14 = call skd_lib_acceptance_m14;
[] call (_m14 get "begin");
private _top = call ((call skd_lib_acceptance_m00) get "scene");
private _g = _top - 18;
{ ["Land_VR_Shape_01_cube_1m_F", [_x, 124.95, _g + 12]] call ((call skd_lib_acceptance_m02) get "make") } forEach [99, 100, 101];
private _balcony = [98, 99, 100, 101, 102] apply { ["Land_VR_Shape_01_cube_1m_F", [_x, 124.25, _g + 8]] call ((call skd_lib_acceptance_m02) get "make") };

{
    _x params ["_what", "_h", "_key"];
    [format ["down to the %1", _what], {
        params ["_what", "_h", "_key", "_top", "_g"];
        private _m14 = call skd_lib_acceptance_m14;
        private _a = [[100, 125.6, _top], 180] call (_m14 get "place");
        private _was = ["server", { _this call ((call skd_lib_acceptance_m14) get "read") }, [_a]] call skd_fnc_on;
        ["p1", { "agh_placed_long" in items player }, "==", false, "the hook has left p1's inventory", 3] call skd_fnc_expectOn;
        [(_was select 2) apply { [round (((_x select 0) select 2) - _g), round (((_x select 1) select 2) - _g)] }, "==", [[18, _h]], format ["the rope hangs from the edge past the sill to the %1", _what]] call skd_fnc_expect;
        [_was select 3, ">", 5, "its spare length lies there"] call skd_fnc_expect;
        private _s = [_a, [100, 125.6, _top], 180] call (_m14 get "getOn");
        [_s, "==", "AT_TOP", "p1 gets on from the top and hangs there"] call skd_fnc_expect;
        ["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
        [_key, ["OFF"], 60] call (_m14 get "until");
        // M02-014: nothing the rope runs past pushes p1 aside on the way.
        ["p1", { private _x0 = ((acc_m02_log select 0) select 2) select 0; selectMax ((acc_m02_log select { _x select 5 }) apply { abs (((_x select 2) select 0) - _x0) }) }, "<", 0.1, "p1 comes straight down the rope, m aside", 1] call skd_fnc_expectOn;
        private _now = [_a, _g + _h, _was, format ["down on the %1", _what]] call (_m14 get "offOnto");
        [[_now select 2, _now select 4], "==", ["STAND", 0], "p1 stands, unhurt"] call skd_fnc_expect;
        call (_m14 get "clean");
    }, _x + [_top, _g]] call skd_fnc_step;
    if (_forEachIndex isEqualTo 0) then {
        { deleteVehicle _x } forEach _balcony;
        ["p1", { (nearestObjects [ASLToAGL (_this select 0), ["Land_VR_Shape_01_cube_1m_F"], 1.5]) isEqualTo [] }, "the balcony is gone", 10, [[100, 124.25, _g + 8.5]]] call skd_fnc_waitUntil;
    };
} forEach [["balcony", 9, "agh_climbDown"], ["ground", 0, "agh_slide"]];
