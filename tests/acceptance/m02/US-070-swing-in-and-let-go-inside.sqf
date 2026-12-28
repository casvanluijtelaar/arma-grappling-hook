// @check US-070 A push off and a slide swing p1 into an opening in the wall below it: let go swinging in it lands inside unhurt, let go swinging out it falls outside
// @tags acceptance acceptance-m02 US-070 CLB-12 CLB-14 CLB-02 M02-006
// @setups sp-cba
// @timeout 120
//
// US-070 criteria 1 to 3. The opening is M02's "opening": a gap 2.5 m high between two
// VR blocks, its floor 9 m up. Criterion 4, the window, is US-007's check.

private _m2 = call skd_lib_acceptance_m02;
[] call ((call skd_lib_acceptance_m14) get "begin");
(call (_m2 get "opening")) params ["_g", "_top", "_fy"];

{
    [format ["let go swinging %1", _x select 0], {
        params ["_when", "_z", "_inside", "_g", "_top", "_fy"];
        private _r = [_when, _g, _top, _fy] call ((call skd_lib_acceptance_m02) get "swingIn");
        ["[[p1, its speed in, the furthest in it swung] at the let go, landed, the fall's hits]", _r] call skd_fnc_evidence;
        private _p = _r select 1;
        [(_p select 1) > _fy, "==", _inside, "p1 lands on the side it swung to"] call skd_fnc_expect;
        [abs ((_p select 2) - (_g + _z)), "<", 0.3, "p1 lands on the floor there"] call skd_fnc_expect;
        if (_inside) then { [_r select 2, "==", [], "p1 lands unhurt"] call skd_fnc_expect };
    }, _x + [_g, _top, _fy]] call skd_fnc_step;
} forEach [["in", 9, true], ["out", 0, false]];
