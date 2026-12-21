// @check CLB-04 A heavy load slows hand climbing and walking the wall to the load floor and no further; sliding is not slowed
// @tags acceptance acceptance-m02 CLB-04 CLB-01 CLB-11 US-006 US-066 M02-004 M17-017
// @setups sp-cba sp-cba-ace
// @timeout 90
//
// CLB-04 (docs/climbing.md, "Stamina and load"): hand climbing and walking the wall run at their
// speed times (1 - multiplier x load), the game's load and the load slowdown multiplier
// agh_loadSlowdown, never below agh_loadFloor. A load that takes a climber to the floor at the
// default multiplier, 0.5, is 1.4, more than a backpack holds, so the check sets the multiplier to
// 2, the most its range allows ("2 takes a half load to the floor", spec/04, section 1; M17-017).
// On the rope p1's backpack is filled until its load is at least 0.85, so 1 - 2 x load is below
// the floor of 0.3. Each from
// rest straight below the rope's top, over 3 s each,
// read in the swing's time (a frame over 0.05 s counts as 0.05 s),
// climbing down runs at agh_speedDown times the floor, climbing up at agh_speedUp times it, both
// within 10 %; walking the wall over its first 3 s no faster than agh_speedSide times the floor
// and 10 %; sliding, over 1 s from 1 s after the press, once the hip has caught up with the
// rope it pays out (CLB-14), at agh_speedSlide within 10 %, not slowed. US-006-1 holds the
// default load.

private _acc = call skd_lib_acceptance_m02;
(call (_acc get "onRope")) params ["_top", "_anchor"];

["with a heavy load", {
    params ["_top"];
    [_top - 8] call ((call skd_lib_acceptance_m02) get "holdAt");
    ["agh_loadSlowdown", 2] call ((call skd_lib_acceptance_m02) get "setting");
    private _set = ["p1", { [[0.85] call ((call skd_lib_acceptance_m02) get "load"), agh_loadFloor, agh_speedUp, agh_speedDown, agh_speedSlide, agh_speedSide, agh_loadSlowdown] }] call skd_fnc_on;
    _set params ["_load", "_floor", "_up", "_down", "_slide", "_side", "_mult"];
    ["load, floor, speeds up, down, slide, side, load slowdown multiplier", _set] call skd_fnc_evidence;
    [1 - _mult * _load, "<", _floor, "p1's load is heavy enough that the floor applies"] call skd_fnc_expect;
    // Each rate is read over the swing's time, in which a frame longer than 0.05 s counts as
    // 0.05 s (spec/04-functional-requirements.md, section 1, "The climber's swing"), from p1's log,
    // which holdAt started; so a stutter of p1's machine is not read as a slow climb. Returns
    // [m/s, frames over 0.05 s].
    // Each starts with p1 at rest straight below the rope's top (CLB-14), so the feet's height
    // reads the climb or the slide alone and no swing left from the climb before, and is read
    // from _lead s after the press. A slide pays out rope faster than the hip follows at first:
    // the rope above them is slack, and they fall under gravity alone until it is taut again
    // (CLB-14), about 0.6 s at 3 m/s, catching up faster than the slide speed as they do. So the
    // slide is read from 1 s after the press, where the rope pays out and the hip follows it.
    private _rate = {
        params ["_key", "_secs", "_axis", ["_lead", 0.5]];
        ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, format ["p1 is at rest before %1", _key], 20] call skd_fnc_waitUntil;
        private _p0 = ["p1", { [getPosASL player, diag_tickTime] }] call skd_fnc_on;
        ["p1", "Grappling hooks", _key, "down"] call skd_fnc_pressKey;
        ["p1", { diag_tickTime > (_this select 0) + (_this select 1) }, format ["%1 s to start", _lead], 5, [_p0 select 1, _lead]] call skd_fnc_waitUntil;
        private _a = ["p1", { diag_tickTime }] call skd_fnc_on;
        ["p1", { diag_tickTime > (_this select 0) + (_this select 1) }, format ["%1 held %2 s", _key, _secs], _secs + 5, [_a, _secs]] call skd_fnc_waitUntil;
        private _r = ["p1", {
            params ["_a", "_axis"];
            private _rows = [_a] call ((call skd_lib_acceptance_m02) get "since");
            private _t = 0;
            private _long = [];
            for "_k" from 1 to (count _rows - 1) do {
                private _f = ((_rows select _k) select 0) - ((_rows select (_k - 1)) select 0);
                _t = _t + (_f min 0.05);
                if (_f > 0.05) then { _long pushBack _f };
            };
            private _d = (((_rows select (count _rows - 1)) select 2) select _axis) - (((_rows select 0) select 2) select _axis);
            [abs (_d / (_t max 0.001)), _long]
        }, [_a, _axis]] call skd_fnc_on;
        ["p1", "Grappling hooks", _key, "up"] call skd_fnc_pressKey;
        _r
    };
    private _rDown = ["agh_climbDown", 3, 2] call _rate;
    private _rUp = ["agh_climbUp", 3, 2] call _rate;
    private _rSlide = ["agh_slide", 1, 2, 1] call _rate;
    private _rSide = ["agh_moveRight", 3, 0] call _rate;
    private _vDown = _rDown select 0; private _vUp = _rUp select 0; private _vSlide = _rSlide select 0; private _vSide = _rSide select 0;
    ["measured m/s: down, up, slide, along the wall", [_vDown, _vUp, _vSlide, _vSide]] call skd_fnc_evidence;
    ["frames over 0.05 s: down, up, slide, along the wall", [_rDown select 1, _rUp select 1, _rSlide select 1, _rSide select 1]] call skd_fnc_evidence;
    [abs (_vDown / (_down * _floor) - 1), "<=", 0.1, "climbing down runs at the floor's speed"] call skd_fnc_expect;
    [abs (_vUp / (_up * _floor) - 1), "<=", 0.1, "climbing up runs at the floor's speed"] call skd_fnc_expect;
    [abs (_vSlide / _slide - 1), "<=", 0.1, "sliding is not slowed by load"] call skd_fnc_expect;
    [_vSide, "<=", _side * _floor * 1.1, "walking the wall runs no faster than the floor's speed"] call skd_fnc_expect;
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 20] call skd_fnc_waitUntil;
    ["p1", { [0] call ((call skd_lib_acceptance_m02) get "load") }] call skd_fnc_on;
}, [_top]] call skd_fnc_step;
