// @check CLB-04 A heavy load slows hand climbing and walking the wall to the load floor and no further; sliding is not slowed
// @tags acceptance acceptance-m02 CLB-04 CLB-01 CLB-11 US-006 US-066 M02-004
// @setups sp-cba sp-cba-ace
// @timeout 200
//
// CLB-04 (docs/climbing.md, "Stamina and load"): hand climbing and walking the wall run at their
// speed times (1 - load), the game's load, never below agh_loadFloor. On the rope p1's backpack
// is filled until its load is at least 0.85, so 1 - load is below the floor of 0.3. Over 3 s each,
// climbing down runs at agh_speedDown times the floor, climbing up at agh_speedUp times it, both
// within 10 %; walking the wall over its first 3 s no faster than agh_speedSide times the floor
// and 10 %; sliding at agh_speedSlide within 10 %, not slowed. US-006-1 holds the default load.

private _acc = call skd_lib_acceptance_m02;
(call (_acc get "onRope")) params ["_top", "_anchor"];

["with a heavy load", {
    params ["_top"];
    [_top - 8] call ((call skd_lib_acceptance_m02) get "holdAt");
    private _set = ["p1", { [[0.85] call ((call skd_lib_acceptance_m02) get "load"), agh_loadFloor, agh_speedUp, agh_speedDown, agh_speedSlide, agh_speedSide] }] call skd_fnc_on;
    _set params ["_load", "_floor", "_up", "_down", "_slide", "_side"];
    ["load, floor, speeds up, down, slide, side", _set] call skd_fnc_evidence;
    [1 - _load, "<", _floor, "p1's load is heavy enough that the floor applies"] call skd_fnc_expect;
    private _rate = {
        params ["_key", "_secs", "_axis"];
        private _p0 = ["p1", { [getPosASL player, diag_tickTime] }] call skd_fnc_on;
        ["p1", "Grappling hooks", _key, "down"] call skd_fnc_pressKey;
        ["p1", { diag_tickTime > (_this select 0) + 0.5 }, "0.5 s to start", 3, [_p0 select 1]] call skd_fnc_waitUntil;
        private _a = ["p1", { [getPosASL player, diag_tickTime] }] call skd_fnc_on;
        ["p1", { diag_tickTime > (_this select 0) + (_this select 1) }, format ["%1 held %2 s", _key, _secs], _secs + 5, [_a select 1, _secs]] call skd_fnc_waitUntil;
        private _b = ["p1", { [getPosASL player, diag_tickTime] }] call skd_fnc_on;
        ["p1", "Grappling hooks", _key, "up"] call skd_fnc_pressKey;
        abs ((((_b select 0) select _axis) - ((_a select 0) select _axis)) / ((_b select 1) - (_a select 1)))
    };
    private _vDown = ["agh_climbDown", 3, 2] call _rate;
    private _vUp = ["agh_climbUp", 3, 2] call _rate;
    private _vSlide = ["agh_slide", 1, 2] call _rate;
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 20] call skd_fnc_waitUntil;
    private _vSide = ["agh_moveRight", 3, 0] call _rate;
    ["measured m/s: down, up, slide, along the wall", [_vDown, _vUp, _vSlide, _vSide]] call skd_fnc_evidence;
    [abs (_vDown / (_down * _floor) - 1), "<=", 0.1, "climbing down runs at the floor's speed"] call skd_fnc_expect;
    [abs (_vUp / (_up * _floor) - 1), "<=", 0.1, "climbing up runs at the floor's speed"] call skd_fnc_expect;
    [abs (_vSlide / _slide - 1), "<=", 0.1, "sliding is not slowed by load"] call skd_fnc_expect;
    [_vSide, "<=", _side * _floor * 1.1, "walking the wall runs no faster than the floor's speed"] call skd_fnc_expect;
    ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 comes to rest", 20] call skd_fnc_waitUntil;
    ["p1", { [0] call ((call skd_lib_acceptance_m02) get "load") }] call skd_fnc_on;
}, [_top]] call skd_fnc_step;
