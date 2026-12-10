// @check US-006-2 Releasing the key holds p1 still for as long as it likes, and it changes between climbing up, down, sliding and holding at any point without leaving the rope
// @tags acceptance acceptance-m02 US-006 CLB-01 CLB-10
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 150
//
// US-006 criteria 2 and 3. Mid-rope p1 lets the climb-down key go and holds still: its feet move
// less than 0.03 m over 20 s, in HOLDING. Then, with no pause, climb down, slide, climb up and
// hold follow each other by the keys, each taking its state at once, and p1's frame log never
// has it off the rope.

private _acc = call skd_lib_acceptance_m02;
(call (_acc get "onRope")) params ["_top", "_anchor"];

["release holds still", {
    params ["_top"];
    ["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_climbDown", "down"] call skd_fnc_pressKey;
    ["p1", { ((getPosASL player) select 2) < (_this select 0) - 3.5 }, "p1 climbs down 1.5 m", 20, [_top]] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_climbDown", "up"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "HOLDING", "letting the key go holds", 3] call skd_fnc_expectOn;
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 10] call skd_fnc_waitUntil;
    private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", { diag_tickTime > (_this select 0) + 20 }, "20 s pass", 30, [_t0]] call skd_fnc_waitUntil;
    private _held = ["p1", {
        private _rows = [_this select 0] call ((call skd_lib_acceptance_m02) get "since");
        private _p0 = (_rows select 0) select 2;
        private _far = 0;
        { _far = _far max (((_x select 2) distance _p0)) } forEach _rows;
        [_far, count _rows, (_rows select { (_x select 1) isNotEqualTo "HOLDING" }) apply { _x select 1 }]
    }, [_t0]] call skd_fnc_on;
    ["held: farthest from the first position over 20 s, frames, states other than HOLDING", _held] call skd_fnc_evidence;
    [_held select 0, "<", 0.03, "p1 holds still at that point for 20 s"] call skd_fnc_expect;
    [_held select 2, "==", [], "p1 stays HOLDING all the while"] call skd_fnc_expect;
}, [_top]] call skd_fnc_step;

["climb down, slide, climb up and hold, one after the other", {
    private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
    {
        _x params ["_key", "_state", "_for"];
        ["p1", "Grappling hooks", _key, "down"] call skd_fnc_pressKey;
        ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", _state, format ["%1 puts p1 %2 at once", _key, _state], 2] call skd_fnc_expectOn;
        private _t = ["p1", { diag_tickTime }] call skd_fnc_on;
        ["p1", { diag_tickTime > (_this select 0) + (_this select 1) }, format ["p1 %1 for %2 s", _state, _for], 10, [_t, _for]] call skd_fnc_waitUntil;
        ["p1", "Grappling hooks", _key, "up"] call skd_fnc_pressKey;
    } forEach [["agh_climbDown", "CLIMBING_DOWN", 1], ["agh_slide", "SLIDING", 0.5], ["agh_climbUp", "CLIMBING_UP", 1], ["agh_climbDown", "CLIMBING_DOWN", 0.5]];
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "HOLDING", "and holds", 3] call skd_fnc_expectOn;
    private _off = ["p1", { count (([_this select 0] call ((call skd_lib_acceptance_m02) get "since")) select { !(_x select 5) || { (_x select 1) isEqualTo "OFF" } }) }, [_t0]] call skd_fnc_on;
    [_off, "==", 0, "no frame of all this has p1 off the rope"] call skd_fnc_expect;
}] call skd_fnc_step;
