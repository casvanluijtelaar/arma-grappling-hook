// @check CLB-11 Released at the far side of a walk along the wall, on 3 m and on 10 m of rope, the climber swings back under the top, past it by no more than 0.25 m and back over no more than once, and is at rest within 10 s
// @tags acceptance acceptance-m17 CLB-11 US-066 M17-017
// @setups sp-cba
// @timeout 240
//
// CLB-11 and section 1 of spec/04, "The feet's brake on the face": "Released at the far side of a
// walk, a climber swings back under the top, past it by no more than 0.25 m and back over no more
// than once, and is at rest within 10 s on a rope of 3 m to 10 m"; US-066 criterion 3. The ends of
// that range, since acceptance/m02/US-066-1 holds the middle, 6 m. p1 hangs at rest on the long
// placed rope of M00's 18 m face with 10 m, then 3 m, of rope above its hip, and holds move right
// until gravity holds it at the far side of the walk (at rest with the key held, at least 3 s),
// then lets it go. From the release, in the swing's time (a frame over 0.05 s counts as 0.05 s, as
// US-066-1 reads it), across the face from below the rope's top: p1 goes past below the top, to
// the side it did not walk to, by no more than 0.25 m; it goes over below the top, a side counted
// once p1 is more than 0.02 m out to it, no more than twice (past it, and back over once); it is
// at rest (M02's "still", 1 s under 0.05 m/s) within 10 s, within 0.1 m of below the top.

private _acc = call skd_lib_acceptance_m02;
(call (_acc get "onRope")) params ["_top", "_anchor"];
private _ax = (["server", { getPosASL (_this select 0) }, [_anchor]] call skd_fnc_on) select 0;

{
    private _len = _x;
    [format ["with %1 m of rope above the hip", _len], {
        params ["_len", "_top", "_ax"];
        [_top - _len - 1] call ((call skd_lib_acceptance_m02) get "holdAt");
        ["p1", { call ((call skd_lib_acceptance_m02) get "rested") }] call skd_fnc_on;
        private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
        ["p1", "Grappling hooks", "agh_moveRight", "down"] call skd_fnc_pressKey;
        ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "MOVING_SIDEWAYS", "move right held puts p1 MOVING_SIDEWAYS", 3] call skd_fnc_expectOn;
        ["p1", { diag_tickTime > (_this select 0) + 3 && { call ((call skd_lib_acceptance_m02) get "still") } }, "p1 walks until gravity holds it", 40, [_t0]] call skd_fnc_waitUntil;
        private _side0 = ["p1", { ((getPosASL player) select 0) - (_this select 0) }, [_ax]] call skd_fnc_on;
        ["p1", "Grappling hooks", "agh_moveRight", "up"] call skd_fnc_pressKey;
        private _t2 = ["p1", { diag_tickTime }] call skd_fnc_on;
        ["p1", { diag_tickTime > (_this select 0) + 1.5 && { call ((call skd_lib_acceptance_m02) get "still") } }, "p1 comes to rest after the release", 25, [_t2]] call skd_fnc_waitUntil;
        private _r = ["p1", {
            params ["_t2", "_ax"];
            private _rows = [_t2] call ((call skd_lib_acceptance_m02) get "since");
            private _past = _rows apply { ((_x select 2) select 0) - _ax };
            private _swingT = 0;
            for "_k" from 1 to (count _rows - 1) do { _swingT = _swingT + ((((_rows select _k) select 0) - ((_rows select (_k - 1)) select 0)) min 0.05) };
            private _over = 0;
            private _was = 0;
            { private _s = if (abs _x <= 0.02) then { 0 } else { [-1, 1] select (_x > 0) }; if (_s != 0) then { if (_was != 0 && { _s != _was }) then { _over = _over + 1 }; _was = _s } } forEach _past;
            [_swingT - 1, ((getPosASL player) select 0) - _ax, selectMin _past, selectMax _past, _over, count ((acc_m02_longs select { (_x select 0) >= _t2 }))]
        }, [_t2, _ax]] call skd_fnc_on;
        [format ["%1 m: the side at the far side of the walk; released: [s of the swing's time until at rest, side at rest, least and most side on the way, times over below the top, frames over 0.05 s]", _len], [_side0, _r]] call skd_fnc_evidence;
        [_side0, ">", 0.5, format ["move right walks p1 out to its right (%1 m)", _len]] call skd_fnc_expect;
        [(_r select 2) min 0, ">=", -0.25, format ["p1 swings past the top by no more than 0.25 m (%1 m)", _len]] call skd_fnc_expect;
        [_r select 4, "<=", 2, format ["p1 goes past the top and back over no more than once (%1 m)", _len]] call skd_fnc_expect;
        [_r select 0, "<=", 10, format ["p1 is at rest within 10 s (%1 m)", _len]] call skd_fnc_expect;
        [abs (_r select 1), "<", 0.1, format ["p1 rests below the rope's top (%1 m)", _len]] call skd_fnc_expect;
    }, [_len, _top, _ax]] call skd_fnc_step;
} forEach [10, 3];
