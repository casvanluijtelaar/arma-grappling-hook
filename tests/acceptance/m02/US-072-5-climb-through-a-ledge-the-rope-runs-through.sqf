// @check US-072-5 Sliding and climbing through a ledge the rope runs through, p1 passes it as the rope does and is not pushed out of it sideways
// @tags acceptance acceptance-m02 US-072 CLB-14 CLB-10 M02-003 M02-014
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 200
//
// US-072 criterion 5. A 1 m VR cube sticks out of M00's face 10 m above the ground, a ledge the
// rope from the anchor runs straight through (the posed rope is straight until M14 lays it over
// lips, CLB-13). p1 slides from the top to 3 m above the ground, through the ledge, then climbs
// back up through it to 3 m above it. Throughout, its feet stay within 0.1 m of the rope's line
// across the ground (x and y as they were at the top), and it stays on the rope.

private _acc = call skd_lib_acceptance_m02;
private _g = getTerrainHeightASL [100, 122];
["Land_VR_Shape_01_cube_1m_F", [100, 124.25, _g + 10]] call (_acc get "make");
(call (_acc get "onRope")) params ["_top", "_anchor"];

{
    _x params ["_z", "_how"];
    [format ["%1 through the ledge to %2 m above the ground", _how, _z - _g], {
        params ["_z", "_how", "_g"];
        private _p0 = ["p1", { getPosASL player }] call skd_fnc_on;
        private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
        private _end = [_z, _how] call ((call skd_lib_acceptance_m02) get "holdAt");
        private _r = ["p1", {
            params ["_t0", "_p0"];
            private _rows = [_t0] call ((call skd_lib_acceptance_m02) get "since");
            private _d = _rows apply { ((_x select 2) select [0, 2]) distance2D (_p0 select [0, 2]) };
            private _far = _rows select (_d find (selectMax _d));
            // The farthest frame, and each frame more than 0.1 m off, every 0.25 s at most: [s, feet ASL, climb state].
            private _off = [];
            private _next = 0;
            { if ((_d select _forEachIndex) > 0.1 && { (_x select 0) >= _next }) then { _off pushBack [(_x select 0) - _t0, _x select 2, _x select 1]; _next = (_x select 0) + 0.25 } } forEach _rows;
            [selectMax _d, count (_rows select { !(_x select 5) }), [(_far select 0) - _t0, _far select 2, _far select 1], _off]
        }, [_t0, _p0]] call skd_fnc_on;
        [format ["%1: [start, end [feet, state]], [farthest across the ground from where it started, frames off the rope, the farthest frame [s, feet, state], the frames over 0.1 m off]", _how], [_p0, _end, _r]] call skd_fnc_evidence;
        [abs (((_end select 0) select 2) - _z), "<", 0.3, format ["p1 %1s through the ledge to where it was going", _how]] call skd_fnc_expect;
        [_r select 0, "<=", 0.1, "p1 is not pushed out of the ledge sideways"] call skd_fnc_expect;
        [_r select 1, "==", 0, "p1 stays on the rope"] call skd_fnc_expect;
    }, [_z, _how, _g]] call skd_fnc_step;
} forEach [[_g + 3, "slide"], [_g + 13, "up"]];
