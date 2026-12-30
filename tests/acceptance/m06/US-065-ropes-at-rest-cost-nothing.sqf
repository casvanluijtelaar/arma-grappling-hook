// @check US-065-2 Ropes nobody is on and a hook that lies still add no per-frame script and send nothing, and among 20 ropes a climb adds little to a frame and its look for a top beside it stays short
// @tags acceptance acceptance-m06 US-065 PERF-02 PERF-05 PERF-06 CLB-15 M06-004 M06-010 M06-012
// @setups sp-cba
// @timeout 240
//
// US-065 criterion 2, and the two costs once found too high: a climb's every frame (PERF-02: 0.3 ms for the climb and 1.30 ms for drawing its rope) and a
// look for a top, under 5 ms, with the edge drop at 0.5 m and a low top beside the rope's foot, where it cost most.
// The backend holds the exact costs. Every frame is held 18 ms (acceptance_m06, "meter").

private _m6 = call skd_lib_acceptance_m06;
[] call ((call skd_lib_acceptance_m14) get "begin");
private _top = call ((call skd_lib_acceptance_m00) get "scene");
private _g = _top - 18;
// The least of 3 s: a handler of a moment, as one that ends the check before, is no part of what runs at rest.
private _idle = [];
for "_i" from 1 to 6 do {
    [0.5] call ((call skd_lib_acceptance_m03) get "pass");
    private _now = ["p1", { (call ((call skd_lib_acceptance_m06) get "running")) }] call skd_fnc_on;
    if (_idle isEqualTo [] || { (_now select 0) < (_idle select 0) }) then { _idle = _now };
};
["what runs with no rope up", _idle] call skd_fnc_evidence;
private _xs = _m6 get "XS";
private _all = [_top, _xs] call (_m6 get "ropes");
private _a = (_all select { abs (((getPosASL _x) select 0) - (_xs select 9)) < 0.1 }) select 0;

["20 ropes and a hook at rest", {
    params ["_idle", "_g"];
    [[130, 100, _g], 0] call ((call skd_lib_acceptance_m17) get "standAt");
    ["the throw", ["agh_hook_short", [130, 107, _g]] call ((call skd_lib_acceptance_m14) get "thrown")] call skd_fnc_evidence;
    ["server", { count (allMissionObjects "agh_anchor") == 21 && { (allMissionObjects "agh_hook_falling") isEqualTo [] } }, "20 ropes are up and the hook lies still with its rope", 20] call skd_fnc_waitUntil;
    ["p1", { call ((call skd_lib_acceptance_m06) get "running") }, "==", _idle, "nothing of the mod's runs in a frame beyond what ran with no rope up", 20] call skd_fnc_expectOn;
}, [_idle, _g]] call skd_fnc_step;

["a climb among them", {
    params ["_a", "_x", "_g"];
    private _m6 = call skd_lib_acceptance_m06;
    private _span = {
        private _t = ["p1", { diag_tickTime }] call skd_fnc_on;
        ["p1", { diag_tickTime > (_this select 0) + 6 }, "6 s of frames pass", 20, [_t]] call skd_fnc_waitUntil;
        (["p1", { _this call ((call skd_lib_acceptance_m06) get "spread") }, [_t, _t + 6, 12]] call skd_fnc_on) select 5
    };
    { ["Land_VR_Shape_01_cube_1m_F", [_x, 123, _g]] call ((call skd_lib_acceptance_m02) get "make") } forEach [_x + 1.2, _x + 2.2];
    ["agh_edgeDrop", 0.5] call ((call skd_lib_acceptance_m02) get "setting");
    ["p1", [_x, 123.5, _g], 0] call skd_fnc_place;
    ["p1", { [0.018] call ((call skd_lib_acceptance_m06) get "meter") }] call skd_fnc_on;
    private _stand = call _span;
    [_a, _x] call (_m6 get "getOn");
    [{ call ((call skd_lib_acceptance_m06) get "giveBack") }, [], "p1"] call skd_fnc_cleanup;
    ["p1", { ["agh_fnc_findStepTop"] call ((call skd_lib_acceptance_m06) get "time"); acc_m06_times = []; [player, "up"] call agh_fnc_setClimbInput; true }] call skd_fnc_on;
    private _climb = call _span;
    private _looks = ["p1", { [player, "none"] call agh_fnc_setClimbInput; private _l = acc_m06_times apply { _x select 1 }; call ((call skd_lib_acceptance_m06) get "giveBack"); call ((call skd_lib_acceptance_m06) get "meterStop"); _l }] call skd_fnc_on;
    private _sum = 0;
    { _sum = _sum + _x } forEach _looks;
    ["the mean frame standing and climbing, ms; each look for a top, ms", [_stand, _climb, _looks]] call skd_fnc_evidence;
    [_climb - _stand, "<", 1.6, "a climb among 20 ropes adds to a frame no more than PERF-02 allows the climb, 0.3 ms, and its rope's drawing, 1.30 ms"] call skd_fnc_expect;
    [count _looks, ">", 0, "the look for a top ran"] call skd_fnc_expect;
    [_sum / ((count _looks) max 1), "<", 5, "a look for a top takes under 5 ms, mean"] call skd_fnc_expect;
}, [_a, _xs select 9, _g]] call skd_fnc_step;
