// @check US-066-1 Holding move right or move left walks p1 along the wall that way at up to the sideways speed, until gravity holds it about 30 degrees off below the rope's top; released, it swings back past the top a little at most and comes to rest below it within 10 s; a watcher sees it smoothly
// @tags acceptance acceptance-m02 US-066 CLB-11 CLB-14 CLB-04 MP-06 MP-01 M02-005 M02-009 M17-017
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 240
//
// US-066 criteria 1, 2, 3 and, on a dedicated server, 8 as far as the server and the headless
// client watch (a second player and a late joiner wait on DEF-07). p1 hangs on the 18 m face
// with 6 m of rope above its hip, at rest. It holds move right (agh_moveRight) down: it walks
// east, to its right as it faces the wall, MOVING_SIDEWAYS, at the sideways speed agh_speedSide
// times (1 - agh_loadSlowdown x load), never below agh_loadFloor and never above 1 (CLB-04;
// M17-017): on average over the walk, in the swing's time (a frame over 0.05 s
// counts as 0.05 s), within 10 %, and over any
// 1 s no faster than that and half a frame of the wall-walk push, 4.9 m/s2, at the frame time p1
// runs at (the push acts while slower than the sideways speed, so a frame's push carries past
// it; tests/acceptance/docs/m02-suite.md); and comes to hold, still, where gravity's pull matches the push: 30 degrees off below
// the rope's top within 3 degrees (SPK-08's bar), to the side by half the rope above its hip
// within 15 %; it stays there 5 s with the key held (within 0.05 m). Released, it swings back
// under the top, past it by no more than 0.25 m and back over to the walked side no more than
// once, and comes to rest within 10 s, read in the swing's time as well, within 0.1 m of
// straight below it (the feet's brake on the face, CLB-11, spec/04, section 1). Then the same to
// the left, west. On a dedicated server the server and hc1 draw the walk and the swing back with
// no change of a frame's step over 0.1 m, and p1's rope lies within 1 m of the server's at ten
// readings of the walk.

private _acc = call skd_lib_acceptance_m02;
(call (_acc get "onRope")) params ["_top", "_anchor"];
private _dedicated = ["server", { isDedicated }] call skd_fnc_on;
private _unit = ["p1"] call skd_fnc_player;
[_top - 6 - 1.0] call (_acc get "holdAt");
private _x0 = ["p1", { (getPosASL player) select 0 }] call skd_fnc_on;
private _ax = (["server", { getPosASL (_this select 0) }, [_anchor]] call skd_fnc_on) select 0;

{
    _x params ["_key", "_sign"];
    [format ["walk the wall with %1 and swing back", _key], {
        params ["_key", "_sign", "_top", "_anchor", "_dedicated", "_unit", "_ax"];
        private _watchers = if (_dedicated) then { ["server", "hc1"] } else { [] };
        { [_x, { [_this select 0] call ((call skd_lib_acceptance_m02) get "watch") }, [_unit]] call skd_fnc_on } forEach _watchers;
        ["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
        private _set =["p1", { [agh_speedSide, agh_loadFloor, load player, agh_loadSlowdown] }] call skd_fnc_on;
        private _v = (_set select 0) * (((1 - (_set select 3) * (_set select 2)) max (_set select 1)) min 1);
        private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
        ["p1", "Grappling hooks", _key, "down"] call skd_fnc_pressKey;
        ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "MOVING_SIDEWAYS", format ["%1 held puts p1 MOVING_SIDEWAYS", _key], 3] call skd_fnc_expectOn;
        private _apart = [];
        if (_dedicated) then {
            for "_i" from 1 to 10 do {
                private _pose = ["server", { [_this select 0] call agh_fnc_ropePose }, [_anchor]] call skd_fnc_on;
                _apart pushBack (["p1", { _this call ((call skd_lib_acceptance_m02) get "apart") }, [_anchor, _pose]] call skd_fnc_on);
            };
        };
        ["p1", { diag_tickTime > (_this select 0) + 3 && { call ((call skd_lib_acceptance_m02) get "still") } }, "p1 walks until gravity holds it", 40, [_t0]] call skd_fnc_waitUntil;
        private _t1 = ["p1", { diag_tickTime }] call skd_fnc_on;
        ["p1", { diag_tickTime > (_this select 0) + 5 }, "5 s pass with the key held", 15, [_t1]] call skd_fnc_waitUntil;
        private _held = ["p1", {
            params ["_t0", "_t1", "_ax", "_top", "_sign"];
            private _acc = call skd_lib_acceptance_m02;
            private _walk = [_t0, _t1] call (_acc get "since");
            private _hold = [_t1] call (_acc get "since");
            private _p = getPosASL player;
            private _side = ((_p select 0) - _ax);
            private _drop = _top - ((_p select 2) + 1.0);
            // The speed along the face, from the walk's start to where it has covered 80 % of the way,
            // over the swing's own time: a frame longer than 0.05 s counts as 0.05 s
            // (spec/04-functional-requirements.md, section 1, "The climber's swing"), so a stutter
            // of p1's machine is not read as a slow walk. The frames over 0.05 s are evidence.
            private _x0 = ((_walk select 0) select 2) select 0;
            private _i80 = _walk findIf { abs ((((_x select 2) select 0)) - _x0) >= 0.8 * abs ((_p select 0) - _x0) };
            private _swingT = 0;
            private _long = [];
            for "_k" from 1 to (_i80 max 0) do {
                private _f = ((_walk select _k) select 0) - ((_walk select (_k - 1)) select 0);
                _swingT = _swingT + (_f min 0.05);
                if (_f > 0.05) then { _long pushBack _f };
            };
            private _vAvg = if (_i80 > 5) then { abs (((((_walk select _i80) select 2) select 0)) - _x0) / (_swingT max 0.001) } else { -1 };
            // And the fastest over 1 s.
            private _vMax = 0;
            for "_i" from 0 to (count _walk - 1) do {
                private _j = _walk findIf { (_x select 0) >= ((_walk select _i) select 0) + 1 };
                if (_j > 0) then { _vMax = _vMax max (abs ((((_walk select _j) select 2) select 0) - (((_walk select _i) select 2) select 0)) / (((_walk select _j) select 0) - ((_walk select _i) select 0))) };
            };
            private _dt = (((_walk select (count _walk - 1)) select 0) - ((_walk select 0) select 0)) / ((count _walk - 1) max 1);
            [_side, _drop, (abs _side) atan2 _drop, _vAvg, _vMax, _dt, selectMax (_hold apply { (_x select 2) distance _p }), (_hold select { (_x select 1) isNotEqualTo "MOVING_SIDEWAYS" }) apply { _x select 1 }, _long]
        }, [_t0, _t1, _ax, _top, _sign]] call skd_fnc_on;
        ["p1", "Grappling hooks", _key, "up"] call skd_fnc_pressKey;
        _held params ["_side", "_drop", "_angle", "_vAvg", "_vMax", "_dt", "_moved", "_states", "_long"];
        [format ["%1 held: [side from below the anchor, hip below the top, angle, speed along the face to 80 %% in the swing's time, fastest over 1 s, mean frame time, moved while held 5 s, states off MOVING_SIDEWAYS, frames over 0.05 s to 80 %%], the bound speed", _key], [_held, _v]] call skd_fnc_evidence;
        [_side * _sign, ">", 0, format ["%1 walks p1 to its %2 as it faces the wall", _key, ["left", "right"] select (_sign > 0)]] call skd_fnc_expect;
        [abs (_vAvg - _v), "<=", 0.1 * _v, format ["p1 walks at the sideways speed slowed by load, %1 m/s, on average", _v]] call skd_fnc_expect;
        [_vMax, "<=", _v + 0.5 * 4.9 * (_dt min 0.05), format ["p1 walks no faster than the sideways speed slowed by load, %1 m/s, and half a frame's push", _v]] call skd_fnc_expect;
        [abs (_angle - 30), "<=", 3, "gravity holds p1 about 30 degrees off below the rope's top"] call skd_fnc_expect;
        [abs ((abs _side) - 0.5 * (_drop / cos _angle)), "<=", 0.15 * 0.5 * (_drop / cos _angle), "to the side by about half the rope above its hip"] call skd_fnc_expect;
        [_moved, "<", 0.05, "p1 stays there while it holds the key"] call skd_fnc_expect;
        [_states, "==", [], "p1 stays MOVING_SIDEWAYS while it holds the key"] call skd_fnc_expect;
        // Released: it swings back and comes to rest below the top.
        private _t2 = ["p1", { diag_tickTime }] call skd_fnc_on;
        ["p1", { diag_tickTime > (_this select 0) + 1.5 && { call ((call skd_lib_acceptance_m02) get "still") } }, "p1 comes to rest after the swing back", 25, [_t2]] call skd_fnc_waitUntil;
        private _rest = ["p1", {
            params ["_t2", "_ax"];
            private _rows = [_t2] call ((call skd_lib_acceptance_m02) get "since");
            private _past = (_rows apply { ((_x select 2) select 0) - _ax });
            private _longs = acc_m02_longs select { (_x select 0) >= _t2 };
            private _extra = 0;
            { _extra = _extra + (_x select 1) - 0.05 } forEach _longs;
            // The times p1 goes over below the top, from one side to the other: a side counts once
            // p1 is more than 0.02 m out to it, so the rest under the top is not read as crossings.
            private _over = 0;
            private _was = 0;
            { private _s = if (abs _x <= 0.02) then { 0 } else { [-1, 1] select (_x > 0) }; if (_s != 0) then { if (_was != 0 && { _s != _was }) then { _over = _over + 1 }; _was = _s } } forEach _past;
            [diag_tickTime - _t2 - 1 - _extra, ((getPosASL player) select 0) - _ax, selectMin _past, selectMax _past, _longs apply { [(_x select 0) - _t2, _x select 1] }, _over]
        }, [_t2, _ax]] call skd_fnc_on;
        [format ["released after %1: [s of the swing's time until at rest, side at rest, least and most side on the way, frames over 0.05 s as [s after the release, its time], times it went over below the top]", _key], _rest] call skd_fnc_evidence;
        // The feet's brake on the face (CLB-11, spec/04, section 1; US-066 criterion 3; M17-017):
        // released at the far side of a walk, p1 swings back under the top, past it by no more
        // than 0.25 m and back over no more than once, and is at rest within 10 s.
        [_rest select 0, "<=", 10, "released, p1 comes to rest within 10 s"] call skd_fnc_expect;
        [abs (_rest select 1), "<", 0.1, "p1 comes to rest straight below the rope's top"] call skd_fnc_expect;
        [(((_rest select 2) * _sign) min ((_rest select 3) * _sign)) min 0, ">=", -0.25, "p1 swings past the top by no more than 0.25 m"] call skd_fnc_expect;
        [_rest select 5, "<=", 2, "p1 goes past the top and back over to the walked side no more than once"] call skd_fnc_expect;
        if (_dedicated) then {
            private _w = _watchers apply { [_x, { call ((call skd_lib_acceptance_m02) get "watchStop") }] call skd_fnc_on };
            ["the watchers server, hc1: [largest change of a frame's step, largest step, moving frames, fps]; p1's rope from the server's, m", [_w, _apart]] call skd_fnc_evidence;
            { [(_x select 0), "<=", 0.1, format ["%1 draws the walk and the swing back without jumps", _watchers select _forEachIndex]] call skd_fnc_expect } forEach _w;
            [selectMax _apart, "<", 1, "p1 draws the rope within 1 m of the server's rope during the walk (MP-01)"] call skd_fnc_expect;
        };
    }, [_key, _sign, _top, _anchor, _dedicated, _unit, _ax]] call skd_fnc_step;
} forEach [["agh_moveRight", 1], ["agh_moveLeft", -1]];
