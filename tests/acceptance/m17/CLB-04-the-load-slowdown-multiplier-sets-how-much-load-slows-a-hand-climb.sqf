// @check CLB-04 The load slowdown multiplier sets how much load slows a hand climb: at its default, 0.5, a load slows climbing up and down by half its share, at 0 not at all, and at 1 by its whole share
// @tags acceptance acceptance-m17 CLB-04 US-042 M17-017
// @setups sp-cba
// @timeout 300
//
// CLB-04: "Hand climb speeds and the sideways speed, not the motor speed, are multiplied by
// (1 - multiplier x load), never below the load factor floor and never above 1 ... the multiplier
// is the load slowdown multiplier setting, 0.5 by default"; section 1, "Load slowdown multiplier",
// 0-2, agh_loadSlowdown (spec/07-tech-stack.md, section 6.2); US-042 criterion 5. p1 hangs at rest
// on the long placed rope of M00's 18 m face with the soldier's own rifle in hand, its backpack
// filled until its load is about 0.6. With the multiplier at its default, which is 0.5, then set
// on the server to 0 and to 1, it climbs down and then up, each 3 s from rest straight below the
// rope's top, read from 0.5 s after the press in the swing's time (a frame over 0.05 s counts as
// 0.05 s, as M02's CLB-04 reads it): each at its speed, agh_speedDown or agh_speedUp, times
// (1 - multiplier x load), never below agh_loadFloor and never above 1, within 10 %. At 0.6 the
// three multipliers give 0.7, 1 and 0.4, apart by more than the 10 % each.

private _acc = call skd_lib_acceptance_m02;
(call (_acc get "onRope")) params ["_top", "_anchor"];
[_top - 8] call (_acc get "holdAt");
private _load = ["p1", { [0.6] call ((call skd_lib_acceptance_m02) get "load") }] call skd_fnc_on;
["p1's load", _load] call skd_fnc_evidence;
[(_load >= 0.55) && { _load <= 0.7 }, "==", true, "p1's load is about 0.6"] call skd_fnc_expect;
[{ [0] call ((call skd_lib_acceptance_m02) get "load") }, [], "p1"] call skd_fnc_cleanup;

// (body) Climbs with the key _key for _secs s from rest and returns [m/s, frames over 0.05 s].
private _rate = {
    params ["_key", "_secs"];
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, format ["p1 is at rest before %1", _key], 20] call skd_fnc_waitUntil;
    private _p0 = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", "Grappling hooks", _key, "down"] call skd_fnc_pressKey;
    ["p1", { diag_tickTime > (_this select 0) + 0.5 }, "0.5 s to start", 5, [_p0]] call skd_fnc_waitUntil;
    private _a = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", { diag_tickTime > (_this select 0) + (_this select 1) }, format ["%1 held %2 s", _key, _secs], _secs + 5, [_a, _secs]] call skd_fnc_waitUntil;
    private _r = ["p1", {
        params ["_a"];
        private _rows = [_a] call ((call skd_lib_acceptance_m02) get "since");
        private _t = 0;
        private _long = [];
        for "_k" from 1 to (count _rows - 1) do {
            private _f = ((_rows select _k) select 0) - ((_rows select (_k - 1)) select 0);
            _t = _t + (_f min 0.05);
            if (_f > 0.05) then { _long pushBack _f };
        };
        private _d = (((_rows select (count _rows - 1)) select 2) select 2) - (((_rows select 0) select 2) select 2);
        [abs (_d / (_t max 0.001)), _long]
    }, [_a]] call skd_fnc_on;
    ["p1", "Grappling hooks", _key, "up"] call skd_fnc_pressKey;
    _r
};

{
    _x params ["_mult", "_label"];
    [format ["with the load slowdown multiplier %1", _label], {
        params ["_mult", "_label", "_rate"];
        if (_mult < 0) then {
            _mult = ["p1", { agh_loadSlowdown }] call skd_fnc_on;
            [abs (_mult - 0.5), "<=", 0.001, "the load slowdown multiplier is 0.5 by default"] call skd_fnc_expect;
        } else {
            ["agh_loadSlowdown", _mult] call ((call skd_lib_acceptance_m02) get "setting");
        };
        ["p1", { [player] call ((call skd_lib_acceptance_m02) get "rested") }] call skd_fnc_on;
        private _set = ["p1", { [agh_speedUp, agh_speedDown, agh_loadFloor, load player, agh_loadSlowdown] }] call skd_fnc_on;
        _set params ["_up", "_down", "_floor", "_load", "_m"];
        private _f = ((1 - _m * _load) max _floor) min 1;
        private _d = ["agh_climbDown", 3] call _rate;
        private _u = ["agh_climbUp", 3] call _rate;
        [format ["multiplier %1: [up, down, floor, load, multiplier], the factor, [m/s, frames over 0.05 s] down, up", _label], [_set, _f, _d, _u]] call skd_fnc_evidence;
        [abs ((_d select 0) / (_down * _f) - 1), "<=", 0.1, format ["with the multiplier %1 p1 climbs down at %2 m/s, its speed times %3, within 10 %%", _m, _down * _f, _f]] call skd_fnc_expect;
        [abs ((_u select 0) / (_up * _f) - 1), "<=", 0.1, format ["with the multiplier %1 p1 climbs up at %2 m/s, its speed times %3, within 10 %%", _m, _up * _f, _f]] call skd_fnc_expect;
    }, [_mult, _label, _rate]] call skd_fnc_step;
} forEach [[-1, "at its default"], [0, "0"], [1, "1"]];
