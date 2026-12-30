// @check US-005 A hook placed at a roof's edge leaves a rope straight down the face, past a sill, to the first thing p1 can stand on, a balcony or else the ground, and p1 gets on it at the top and comes down onto its feet there; Place hook comes as p1 walks up to the edge and goes as it walks away, of two lengths carried p1 places the one it chooses, and a hook it threw and took back it places
// @tags acceptance acceptance-m02 acceptance-m07 US-005 PLC-01 PLC-02 ROPE-01 CLB-07
// @setups sp-cba
// @timeout 150
//
// US-005 criteria 1 to 6. M00's face, 18 m high, with a sill 0.3 m deep at 13 m and at first a balcony 1 m deep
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
        ["p1", { "agh_hook_long" in magazines player }, "==", false, "the hook has left p1's inventory", 3] call skd_fnc_expectOn;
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

["the hook of the length p1 chooses, and one it threw", {
    params ["_top", "_g"];
    private _m07 = call skd_lib_acceptance_m07;
    private _m14 = call skd_lib_acceptance_m14;
    private _hooks = { private _c = magazines player; _c sort true; _c };
    ["p1", { { player removeMagazine _x } forEach (magazines player); { player addMagazine _x } forEach ["agh_hook_long", "agh_hook_short"]; true }] call skd_fnc_on;
    // Up to the edge on its own feet and back: the choice is there within a second of p1 standing at it, and as soon gone.
    private _titles = ["Place hook (15 m)", "Place hook (30 m)"];
    [[100, 129.75, _top], 180] call ((call skd_lib_acceptance_m17) get "standAt");
    [1.2] call ((call skd_lib_acceptance_m03) get "pass");
    {
        _x params ["_what", "_dir", "_y", "_first", "_last"];
        ["p1", { player setDir (_this select 0); true }, [_dir]] call skd_fnc_on;
        private _rows = [_y, _titles] call (_m07 get "walkTo");
        private _turn = _rows findIf { (_x select 2) isEqualTo _last };
        [format ["p1 walks %1: [first row, the row the menu is right for the end, last row], frames", _what], [_rows select 0, _rows param [_turn, []], _rows select (count _rows - 1), count _rows]] call skd_fnc_evidence;
        [(_rows select 0) select 2, "==", _first, format ["as p1 sets out %1, both lengths offered or not", _what]] call skd_fnc_expect;
        [(_rows select { (_x select 0) > 1 && { (_x select 2) isNotEqualTo _last } }), "==", [], format ["%1, the menu follows within a second of p1 standing there", _what]] call skd_fnc_expect;
    } forEach [["up to the edge", 180, 125.8, [false, false], [true, true]], ["away from it", 0, 129.5, [true, true], [false, false]]];
    [[100, 125.6, _top], 180] call ((call skd_lib_acceptance_m17) get "standAt");
    ["p1", { ["Place hook (15 m)", "Place hook (30 m)"] apply { [_x] call ((call skd_lib_acceptance_m00) get "offered") } }, "==", [true, true], "both lengths are offered", 3] call skd_fnc_expectOn;
    private _a = [[100, 125.6, _top], 180, "agh_hook_short"] call (_m14 get "place");
    ["p1", _hooks, "==", ["agh_hook_long"], "the hook of 15 m has left p1, and the hook of 30 m has not", 3] call skd_fnc_expectOn;
    ["server", { (_this select 0) getVariable ["agh_length", 0] }, "==", 15, "its rope is 15 m long", 3, [_a]] call skd_fnc_expectOn;
    [_a, "agh_hook_short"] call (_m07 get "back");

    // Thrown on the ground, and taken back.
    ["p1", { player removeMagazine "agh_hook_long"; true }] call skd_fnc_on;
    [[100, 105, _g], 180] call ((call skd_lib_acceptance_m17) get "standAt");
    private _before = call (_m14 get "ropes");
    ["agh_hook_short", [100, 95, _g]] call (_m14 get "thrown");
    _a = [_before] call (_m14 get "newRope");
    ["p1", _hooks, "==", [], "the thrown hook has left p1", 3] call skd_fnc_expectOn;
    private _hook = ["server", { ((_this select 0) getVariable "agh_corners") select 0 }, [_a]] call skd_fnc_on;
    [[_hook select 0, (_hook select 1) + 0.6, _g], 180] call ((call skd_lib_acceptance_m17) get "standAt");
    [0.6] call ((call skd_lib_acceptance_m03) get "pass");
    [_a, "agh_hook_short"] call (_m07 get "back");
    _a = [[100, 125.6, _top], 180, "agh_hook_short"] call (_m14 get "place");
    ["server", { ["agh_source", "agh_length"] apply { (_this select 0) getVariable [_x, ""] } }, "==", ["placed", 15], "the hook p1 threw is placed", 3, [_a]] call skd_fnc_expectOn;
}, [_top, _g]] call skd_fnc_step;
