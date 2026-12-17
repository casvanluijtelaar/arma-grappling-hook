// @check US-067-1 Push off swings p1 straight out from the wall and back onto it, about 2 m out and back in about 3.5 s with 10 m of rope above the hip, about 1.3 m and 2 s with 3 m; it stops against the wall with no bounce and stays on the rope; a watcher sees it smoothly
// @tags acceptance acceptance-m02 US-067 CLB-12 CLB-14 CLB-10 MP-06 MP-01
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 240
//
// US-067 criteria 1, 4 and, on a dedicated server, 9 as far as the server and the headless
// client watch (MP-06; a second player and a late joiner wait on DEF-07). On the 18 m face p1
// hangs with 10 m of rope above its hip, then with 3 m, comes to rest, and presses the push off
// key (agh_pushOff, by its mod and action names). From p1's frame log, against the face's plane:
// how far out it goes beyond where they rested, and when they are back within 0.05 m of it.
// "About" is read as the bar SPK-08 holds the 10 m push to: within 15 % of the distance and 0.5 s
// of the time (spec/04-functional-requirements.md, section 1, "Push off"). Back on the wall it
// stops: over the 3 s after it is back it moves away from the wall at no more than 0.1 m/s (no
// bounce), and its hip, straight above the unit's origin, never comes nearer the wall than the
// keep-out holds it, 0.7 m, less 0.05 m for a frame's step (it does not pass into it). It stays on
// the rope throughout, the rope never longer than the length above the hip. On a dedicated server, the server and hc1 each draw p1 with no change of a frame's step
// over 0.1 m while it moves (SPK-08's reading of "without jumps"), and p1 draws the rope within
// 1 m of the server's rope (MP-01) at each of ten readings during the push.

private _acc = call skd_lib_acceptance_m02;
(call (_acc get "onRope")) params ["_top", "_anchor"];
private _dedicated = ["server", { isDedicated }] call skd_fnc_on;
private _unit = ["p1"] call skd_fnc_player;

{
    _x params ["_above", "_out", "_back"];
    [format ["push off with %1 m of rope above the hip", _above], {
        params ["_above", "_out", "_back", "_top", "_anchor", "_dedicated", "_unit"];
        private _acc = call skd_lib_acceptance_m02;
        // The rope's top the climber swings about is level with the anchor; the hip 1 m above the feet.
        [_top - _above - 1.0] call (_acc get "holdAt");
        private _watchers = [];
        if (_dedicated) then {
            _watchers = ["server", "hc1"];
            { [_x, { [_this select 0] call ((call skd_lib_acceptance_m02) get "watch") }, [_unit]] call skd_fnc_on } forEach _watchers;
        };
        ["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
        private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
        ["p1", "Grappling hooks", "agh_pushOff"] call skd_fnc_pressKey;
        private _apart = [];
        if (_dedicated) then {
            for "_i" from 1 to 10 do {
                private _pose = ["server", { [_this select 0, [_this select 0] call agh_fnc_ropeHands] call agh_fnc_ropePose }, [_anchor]] call skd_fnc_on;
                _apart pushBack (["p1", { _this call ((call skd_lib_acceptance_m02) get "apart") }, [_anchor, _pose]] call skd_fnc_on);
            };
        };
        ["p1", { diag_tickTime > (_this select 0) + (_this select 1) + 3.5 }, "the swing ends and 3 s more pass", (_back + 15), [_t0, _back]] call skd_fnc_waitUntil;
        private _r = ["p1", {
            params ["_t0", "_a"];
            private _acc = call skd_lib_acceptance_m02;
            private _s = [_t0] call (_acc get "swing");
            private _rows = [_t0] call (_acc get "since");
            // docs/climbing.md, "The swing": the rope's top is 0.71 m out over the drop from the
            // anchor, and the hip is 1 m straight above the unit's origin.
            private _top = (getPosASL _a) vectorAdd [0, -0.71, 0];
            [_s, count (_rows select { !(_x select 5) }), selectMax (_rows apply { (((_x select 2) vectorAdd [0, 0, 1.0]) distance _top) })]
        }, [_t0, _anchor]] call skd_fnc_on;
        _r params ["_s", "_offRope", "_far"];
        _s params ["_d0", "_peak", "_tPeak", "_tBack", "_min", "", "", "", "_away"];
        private _len = ["server", { (_this select 0) getVariable ["agh_rope_above", -1] }, [_anchor]] call skd_fnc_on;
        [format ["%1 m: [out at rest, farthest out beyond it, s to it, s until back, nearest, side, z0, z1, fastest away after back, rows], frames off the rope, farthest hip from the rope's top, the server's length above the hip", _above], [_s, _offRope, _far, _len]] call skd_fnc_evidence;
        [abs (_peak - _out), "<=", 0.15 * _out, format ["with %1 m above the hip p1 goes about %2 m out", _above, _out]] call skd_fnc_expect;
        [_tBack >= 0 && { abs (_tBack - _back) <= 0.5 }, "==", true, format ["with %1 m above the hip p1 is back on the wall in about %2 s (%3 s)", _above, _back, _tBack]] call skd_fnc_expect;
        [_away, "<=", 0.1, "back on the wall p1 stops against it, with no bounce"] call skd_fnc_expect;
        [_min, ">=", 0.65, "p1's hip never comes nearer the wall than the keep-out holds it, 0.7 m with 0.05 m for a frame step"] call skd_fnc_expect;
        [_offRope, "==", 0, "p1 stays on the rope"] call skd_fnc_expect;
        [_far, "<=", _above + 0.25 + 0.1, "the rope never stretches: the hip no further from the rope's top than the length above them"] call skd_fnc_expect;
        if (_dedicated) then {
            private _w = _watchers apply { [_x, { call ((call skd_lib_acceptance_m02) get "watchStop") }] call skd_fnc_on };
            ["the watchers server, hc1: [largest change of a frame's step, largest step, moving frames, fps]; p1's rope from the server's, m, ten readings", [_w, _apart]] call skd_fnc_evidence;
            { [(_x select 0), "<=", 0.1, format ["%1 draws the push off without jumps", _watchers select _forEachIndex]] call skd_fnc_expect } forEach _w;
            [selectMax _apart, "<", 1, "p1 draws the rope within 1 m of the server's rope during the push off (MP-01)"] call skd_fnc_expect;
        };
    }, [_above, _out, _back, _top, _anchor, _dedicated, _unit]] call skd_fnc_step;
} forEach [[3, 1.3, 2.0], [10, 2.0, 3.5]];
