// @check US-072-5 Sliding down onto a ledge the rope runs through, p1 stands on it, is not pushed out of it sideways, and climbing down from its edge and back up p1 passes it as the rope does
// @tags acceptance acceptance-m02 US-072 CLB-14 CLB-10 CLB-16 M02-003 M02-014 M17-006
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 240
//
// US-072 criterion 5, read with CLB-16 and CLB-14 ("a player whose feet come down onto a top with
// room above it goes onto their feet there (CLB-16), and one too shallow to stand on, such as a
// sill, they climb and slide past"); tests/acceptance/docs/m17-suite.md, "The earlier checks M17
// brought in step". A 1 m VR cube sticks out of M00's face 10 m above the ground, a ledge with room
// above it that the rope from the anchor runs straight through (ROPE-01).
// 1. p1 slides from the top: it goes onto its feet on the ledge, ON_FOOT, above the cube.
// 2. Climb down at the edge takes it back onto the rope and down through the ledge to 3 m above the
//    ground.
// 3. It climbs back up through the ledge to 3 m above it.
// Throughout, its feet stay within 0.1 m of the rope's line across the ground (x and y as they were
// on the rope at the top in steps 1 and 2, at the start of step 3), and in steps 2 and 3 it stays on the rope.

private _acc = call skd_lib_acceptance_m02;
private _g = getTerrainHeightASL [100, 122];
["Land_VR_Shape_01_cube_1m_F", [100, 124.25, _g + 10]] call (_acc get "make");
(call (_acc get "onRope")) params ["_top", "_anchor"];

// (p1) [farthest across the ground from _p0 since _t0, frames off the rope, the farthest frame
// [s, feet, state], the frames over 0.1 m off every 0.25 s at most].
acc_m02_072 = nil;
private _across = {
    params ["_t0", "_p0"];
    ["p1", {
        params ["_t0", "_p0"];
        private _rows = [_t0] call ((call skd_lib_acceptance_m02) get "since");
        private _d = _rows apply { ((_x select 2) select [0, 2]) distance2D (_p0 select [0, 2]) };
        private _far = _rows select (_d find (selectMax _d));
        private _off = [];
        private _next = 0;
        { if ((_d select _forEachIndex) > 0.1 && { (_x select 0) >= _next }) then { _off pushBack [(_x select 0) - _t0, _x select 2, _x select 1]; _next = (_x select 0) + 0.25 } } forEach _rows;
        [selectMax _d, count (_rows select { !(_x select 5) }), [(_far select 0) - _t0, _far select 2, _far select 1], _off]
    }, [_t0, _p0]] call skd_fnc_on
};

["slide down onto the ledge, p1 stands on it", {
    params ["_g", "_across"];
    private _p0 = ["p1", { getPosASL player }] call skd_fnc_on;
    acc_m02_072 = _p0;
    private _t0 = ["p1", { call ((call skd_lib_acceptance_m02) get "log"); [player, "slide"] call agh_fnc_setClimbInput; diag_tickTime }] call skd_fnc_on;
    private _ok = ["p1", { ((player getVariable ["agh_climbState", "OFF"]) isEqualTo "ON_FOOT") || { ((getPosASL player) select 2) < (_this select 0) + 9 } }, "p1 stops on the ledge or passes it", 40, [_g]] call skd_fnc_tryWaitUntil;
    ["p1", { [player, "none"] call agh_fnc_setClimbInput; true }] call skd_fnc_on;
    private _end = ["p1", { [getPosASL player, player getVariable ["agh_climbState", "OFF"]] }] call skd_fnc_on;
    private _r = [_t0, _p0] call _across;
    ["slide: [start, end [feet, state]], [farthest across the ground, frames off the rope, the farthest frame, the frames over 0.1 m off]", [_p0, _end, _r]] call skd_fnc_evidence;
    [_end select 1, "==", "ON_FOOT", "sliding down onto the ledge, p1 goes onto its feet on it (CLB-16)"] call skd_fnc_expect;
    [((_end select 0) select 2), ">", _g + 10, "p1 stands above the cube, not in it"] call skd_fnc_expect;
    [_r select 0, "<=", 0.1, "p1 is not pushed out of the ledge sideways"] call skd_fnc_expect;
}, [_g, _across]] call skd_fnc_step;

["climb down at the edge, through the ledge to 3 m above the ground", {
    params ["_g", "_across"];
    // Measured from the rope's line, where p1 was on the rope at the top: standing on the ledge
    // puts its feet a little out from the line, which is no push.
    private _p0 = acc_m02_072;
    private _t0 = ["p1", { call ((call skd_lib_acceptance_m02) get "log"); [player, "down"] call agh_fnc_setClimbInput; diag_tickTime }] call skd_fnc_on;
    ["p1", { (player getVariable ["agh_climbState", "OFF"]) isEqualTo "CLIMBING_DOWN" }, "climb down at the edge puts p1 on the rope", 3] call skd_fnc_waitUntil;
    ["p1", { _this call ((call skd_lib_acceptance_m02) get "feetTo") }, [_g + 3, "down"]] call skd_fnc_on;
    ["p1", { isNil "acc_m02_goEh" }, format ["p1 climbs to feet at %1 m ASL", _g + 3], 90] call skd_fnc_waitUntil;
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest on the rope", 20] call skd_fnc_waitUntil;
    private _end = ["p1", { [getPosASL player, player getVariable ["agh_climbState", "OFF"]] }] call skd_fnc_on;
    private _r = [_t0, _p0] call _across;
    ["down: [start, end [feet, state]], [farthest across the ground, frames off the rope, the farthest frame, the frames over 0.1 m off]", [_p0, _end, _r]] call skd_fnc_evidence;
    [abs (((_end select 0) select 2) - (_g + 3)), "<", 0.3, "p1 climbs down through the ledge to where it was going"] call skd_fnc_expect;
    [_r select 0, "<=", 0.1, "p1 is not pushed out of the ledge sideways"] call skd_fnc_expect;
    [_r select 1, "==", 0, "p1 stays on the rope"] call skd_fnc_expect;
}, [_g, _across]] call skd_fnc_step;

["up through the ledge to 3 m above it", {
    params ["_g", "_across"];
    private _p0 = ["p1", { getPosASL player }] call skd_fnc_on;
    private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
    private _end = [_g + 13, "up"] call ((call skd_lib_acceptance_m02) get "holdAt");
    private _r = [_t0, _p0] call _across;
    ["up: [start, end [feet, state]], [farthest across the ground, frames off the rope, the farthest frame, the frames over 0.1 m off]", [_p0, _end, _r]] call skd_fnc_evidence;
    [abs (((_end select 0) select 2) - (_g + 13)), "<", 0.3, "p1 climbs up through the ledge to where it was going"] call skd_fnc_expect;
    [_r select 0, "<=", 0.1, "p1 is not pushed out of the ledge sideways"] call skd_fnc_expect;
    [_r select 1, "==", 0, "p1 stays on the rope"] call skd_fnc_expect;
}, [_g, _across]] call skd_fnc_step;
