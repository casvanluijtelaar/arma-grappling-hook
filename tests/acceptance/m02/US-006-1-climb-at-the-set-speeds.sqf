// @check US-006-1 Holding climb up, climb down and slide moves p1 at the climb-up, climb-down and slide speeds
// @tags acceptance acceptance-m02 US-006 CLB-01 CLB-04 CTL-01 M17-017
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 240
//
// On the rope of M00's face, p1 holds each key down with skd_fnc_pressKey for a while and the
// check reads p1's rate up or down the face from its own frame log, against the settings
// (spec/04-functional-requirements.md, section 1): climb up agh_speedUp and climb down
// agh_speedDown times (1 - agh_loadSlowdown x load), never below agh_loadFloor and never above 1
// (CLB-04; M17-017), and slide agh_speedSlide,
// which load does not slow. The rope hangs straight down the face, so the rate of the feet up or
// down is the rate the rope above the hip shortens or lengthens (CLB-01). Each within 10 %, read in
// the swing's time, in which a frame longer than 0.05 s counts as 0.05 s (spec/04, section 1, "The
// climber's swing"), so a stutter of p1's machine is not read as a slow climb.

private _acc = call skd_lib_acceptance_m02;
(call (_acc get "onRope")) params ["_top", "_anchor"];

private _rate = {
    params ["_key", "_state", "_secs"];
    ["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
    ["p1", "Grappling hooks", _key, "down"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", _state, format ["holding %1 puts p1 %2", _key, _state], 3] call skd_fnc_expectOn;
    private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", { diag_tickTime > (_this select 0) + (_this select 1) || { (player getVariable ["agh_climbState", "OFF"]) isNotEqualTo (_this select 2) } }, format ["p1 %1 for %2 s", _state, _secs], _secs + 10, [_t0, _secs, _state]] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", _key, "up"] call skd_fnc_pressKey;
    ["p1", {
        params ["_state"];
        private _rows = acc_m02_log select { (_x select 1) isEqualTo _state };
        if (count _rows < 20) exitWith { [0, count _rows, load player] };
        private _a = _rows select 5;
        private _b = _rows select (count _rows - 3);
        private _t = 0;
        for "_k" from 6 to (count _rows - 3) do { _t = _t + ((((_rows select _k) select 0) - ((_rows select (_k - 1)) select 0)) min 0.05) };
        [(((_b select 2) select 2) - ((_a select 2) select 2)) / (_t max 0.01), count _rows, load player]
    }, [_state]] call skd_fnc_on
};

["the rates against the settings", {
    params ["_rate", "_top"];
    private _set = ["p1", { [agh_speedUp, agh_speedDown, agh_speedSlide, agh_loadFloor, load player, agh_loadSlowdown] }] call skd_fnc_on;
    _set params ["_up", "_down", "_slide", "_floor", "_load", "_mult"];
    private _f = ((1 - _mult * _load) max _floor) min 1;
    private _d = ["agh_climbDown", "CLIMBING_DOWN", 6] call _rate;
    private _u = ["agh_climbUp", "CLIMBING_UP", 6] call _rate;
    private _s = ["agh_slide", "SLIDING", 2] call _rate;
    ["settings [up, down, slide, floor, load, load slowdown multiplier], and the rates read [m/s, frames, load] down, up, slide", [_set, _d, _u, _s]] call skd_fnc_evidence;
    [abs (-(_d select 0) - _down * _f) / (_down * _f), "<", 0.1, format ["climb down at the climb-down speed slowed by load, %1 m/s", _down * _f]] call skd_fnc_expect;
    [abs ((_u select 0) - _up * _f) / (_up * _f), "<", 0.1, format ["climb up at the climb-up speed slowed by load, %1 m/s", _up * _f]] call skd_fnc_expect;
    [abs (-(_s select 0) - _slide) / _slide, "<", 0.1, format ["slide at the slide speed, not slowed by load, %1 m/s", _slide]] call skd_fnc_expect;
}, [_rate, _top]] call skd_fnc_step;
