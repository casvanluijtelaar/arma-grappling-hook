// @check US-067-2 Holding move left or move right as p1 pushes off pushes it off at 45 degrees toward that side, and it swings out and along the wall that way
// @tags acceptance acceptance-m02 US-067 CLB-12 CLB-11 CLB-14
// @setups sp-cba sp-cba-ace
// @timeout 180
//
// US-067 criterion 2. p1 hangs on the 18 m face with 6 m of rope above its hands, at rest. It
// holds move right down and presses push off: over its first 0.3 s it moves off the wall at 45
// degrees toward its right, east, within 15 degrees, and its swing takes it out at least 0.5 m
// and along the wall that way at least 0.5 m; it comes back onto the wall, on the rope. Then the
// same with move left, toward the west.

private _acc = call skd_lib_acceptance_m02;
(call (_acc get "onRope")) params ["_top", "_anchor"];

{
    _x params ["_key", "_sign"];
    [format ["push off with %1 held", _key], {
        params ["_key", "_sign", "_top"];
        private _acc = call skd_lib_acceptance_m02;
        [_top - 6 - 1.6] call (_acc get "holdAt");
        ["p1", { call ((call skd_lib_acceptance_m02) get "rested") }] call skd_fnc_on;
        ([[_key], 6] call (_acc get "push")) params ["_t0", "_s"];
        private _r = ["p1", {
            params ["_t0"];
            private _rows = [_t0] call ((call skd_lib_acceptance_m02) get "since");
            private _i = _rows findIf { (_x select 0) >= _t0 + 0.3 };
            private _a = (_rows select 0) select 2;
            private _b = (_rows select (_i max 1)) select 2;
            [((_b select 0) - (_a select 0)), ((_a select 1) - (_b select 1)), count (_rows select { !(_x select 5) })]
        }, [_t0]] call skd_fnc_on;
        _r params ["_dx", "_dout", "_off"];
        private _angle = (_dx * _sign) atan2 _dout;
        [format ["%1: the swing [out at rest, farthest out, s to it, s back, nearest, most along the wall, z0, z1, away after back, rows]; the first 0.3 s [along, out]; frames off the rope", _key], [_s, _r]] call skd_fnc_evidence;
        [abs (_angle - 45), "<=", 15, format ["p1 pushes off at 45 degrees toward its %1 (%2 degrees)", ["left", "right"] select (_sign > 0), _angle]] call skd_fnc_expect;
        [(_s select 1) >= 0.5 && { ((_s select 5) * _sign) >= 0.5 }, "==", true, "p1 swings out and along the wall that way"] call skd_fnc_expect;
        [_s select 3, ">=", 0, "p1 comes back onto the wall"] call skd_fnc_expect;
        [_off, "==", 0, "p1 stays on the rope"] call skd_fnc_expect;
        ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 20] call skd_fnc_waitUntil;
    }, [_key, _sign, _top]] call skd_fnc_step;
} forEach [["agh_moveRight", 1], ["agh_moveLeft", -1]];
