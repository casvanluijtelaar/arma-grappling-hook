// @check US-067-7 With no wall within reach of the feet, at the top, while swinging away from the wall or while climbing over, push off does nothing, and move left and move right do nothing
// @tags acceptance acceptance-m02 US-067 US-066 CLB-11 CLB-12
// @setups sp-cba sp-cba-ace
// @timeout 240
//
// US-067 criterion 7 and US-066 criterion 6 (the grapple gun's line comes with M04). On the free
// hang (the lower 9 m of the rope 3.4 m out from the wall below an overhang): at the top, AT_TOP,
// push off and 2 s of move right change nothing, AT_TOP and still within 0.05 m; with the feet
// 5 m above the ground, hanging free of the wall, push off and 2 s each of move right and move
// left change nothing: never PUSHING_OFF or MOVING_SIDEWAYS, still within 0.05 m. With 4.4 m of
// rope above the hands against the upper block's face, p1 pushes off once and comes back; then
// pushes off and presses push off again 0.3 s later, swinging away: it goes out as far as the
// single push, within 0.1 m. At the top, push off pressed just after climb over leaves the climb
// over as it is: p1 never pushes off and ends crouched on the top.

private _acc = call skd_lib_acceptance_m02;
(call (_acc get "freeHang")) params ["_top", "_anchor", "_g"];

private _nothing = {
    params ["_what", "_keys", "_state"];
    ["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
    private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
    {
        if (_x isEqualTo "agh_pushOff") then {
            ["p1", "Grappling hooks", _x] call skd_fnc_pressKey;
            private _t = ["p1", { diag_tickTime }] call skd_fnc_on;
            ["p1", { diag_tickTime > (_this select 0) + 2 }, "2 s pass", 5, [_t]] call skd_fnc_waitUntil;
        } else {
            ["p1", "Grappling hooks", _x, "down"] call skd_fnc_pressKey;
            private _t = ["p1", { diag_tickTime }] call skd_fnc_on;
            ["p1", { diag_tickTime > (_this select 0) + 2 }, "2 s pass", 5, [_t]] call skd_fnc_waitUntil;
            ["p1", "Grappling hooks", _x, "up"] call skd_fnc_pressKey;
        };
    } forEach _keys;
    private _r = ["p1", {
        params ["_t0", "_state"];
        private _rows = [_t0] call ((call skd_lib_acceptance_m02) get "since");
        private _p0 = (_rows select 0) select 2;
        [(_rows select { (_x select 1) isNotEqualTo _state }) apply { _x select 1 }, selectMax (_rows apply { (_x select 2) distance _p0 }), 124.75 + 7 - (_p0 select 1)]
    }, [_t0, _state]] call skd_fnc_on;
    [format ["%1: states off %2, the most p1 moved", _what, _state], _r] call skd_fnc_evidence;
    [_r select 0, "==", [], format ["%1: %2 does nothing, p1 stays %3", _what, _keys, _state]] call skd_fnc_expect;
    [_r select 1, "<", 0.05, format ["%1: p1 does not move", _what]] call skd_fnc_expect;
};

["at the top", {
    params ["_nothing"];
    ["at the top", ["agh_pushOff", "agh_moveRight"], "AT_TOP"] call _nothing;
}, [_nothing]] call skd_fnc_step;

["swinging away from the wall", {
    params ["_top"];
    private _acc = call skd_lib_acceptance_m02;
    [_top - 4.4 - 1.6, "slide"] call (_acc get "holdAt");
    ([[], 4] call (_acc get "push")) params ["", "_once"];
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 20] call skd_fnc_waitUntil;
    ["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
    private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_pushOff"] call skd_fnc_pressKey;
    ["p1", { diag_tickTime > (_this select 0) + 0.3 }, "0.3 s pass", 5, [_t0]] call skd_fnc_waitUntil;
    private _away = ["p1", { private _r = acc_m02_log select { true }; private _n = count _r; if (_n < 3) exitWith { 0 }; (((_r select (_n - 3)) select 2) select 1) - (((_r select (_n - 1)) select 2) select 1) }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_pushOff"] call skd_fnc_pressKey;
    ["p1", { diag_tickTime > (_this select 0) + 4 }, "the swing ends", 10, [_t0]] call skd_fnc_waitUntil;
    // The face here is the upper block's, 3 m further south than M00's: "swing" reads the feet
    // against M00's plane, so only the distances out beyond rest compare.
    private _twice = ["p1", { [_this select 0] call ((call skd_lib_acceptance_m02) get "swing") }, [_t0]] call skd_fnc_on;
    ["one push off, and one pressed again 0.3 s into it [.., farthest out beyond rest, ..]; moving away when pressed again (m over two frames)", [_once, _twice, _away]] call skd_fnc_evidence;
    [_away, ">", 0, "p1 was moving away from the wall when it pressed again"] call skd_fnc_expect;
    [abs ((_twice select 1) - (_once select 1)), "<=", 0.1, "push off while swinging away does nothing: p1 goes out as far as one push takes it"] call skd_fnc_expect;
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 20] call skd_fnc_waitUntil;
}, [_top]] call skd_fnc_step;

["hanging free of the wall", {
    params ["_nothing", "_g"];
    [_g + 5, "slide"] call ((call skd_lib_acceptance_m02) get "holdAt");
    ["hanging free of the wall", ["agh_pushOff", "agh_moveRight", "agh_moveLeft"], "HOLDING"] call _nothing;
}, [_nothing, _g]] call skd_fnc_step;

["while climbing over", {
    params ["_top"];
    // p1 lets go, its fall read and not dealt, and gets on again from the top.
    ["p1", { call ((call skd_lib_acceptance_m00) get "recStart") }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_letGo"] call skd_fnc_pressKey;
    ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
    ["p1", { call ((call skd_lib_acceptance_m00) get "recStop") }] call skd_fnc_on;
    [[130, 132.6, _top], 180] call ((call skd_lib_acceptance_m02) get "getOnAt");
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "AT_TOP", "p1 hangs at the top", 5] call skd_fnc_expectOn;
    ["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_climbOver"] call skd_fnc_pressKey;
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) in ["CLIMBING_OVER", "OFF"] }, "p1 starts to climb over", 5] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_pushOff"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "OFF", "p1 is over", 10] call skd_fnc_expectOn;
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 10] call skd_fnc_waitUntil;
    private _r = ["p1", { [(acc_m02_log apply { _x select 1 }) select { _x isEqualTo "PUSHING_OFF" }, stance player, getPosASL player] }] call skd_fnc_on;
    ["climb over with push off pressed: PUSHING_OFF frames, stance, feet ASL", _r] call skd_fnc_evidence;
    [count (_r select 0), "==", 0, "p1 never pushes off while climbing over"] call skd_fnc_expect;
    [_r select 1, "==", "CROUCH", "p1 ends crouched"] call skd_fnc_expect;
    [abs (((_r select 2) select 2) - _top), "<", 0.3, "p1 ends on the top"] call skd_fnc_expect;
}, [_top]] call skd_fnc_step;
