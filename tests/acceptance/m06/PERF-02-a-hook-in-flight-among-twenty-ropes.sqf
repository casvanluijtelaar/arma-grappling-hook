// @check PERF-02 With 20 ropes up where it flies, a hook thrown and a gun's hook fired cost p1's machine under 2.0 ms a frame, from the shot until the hook lies still
// @tags acceptance acceptance-m06 PERF-02 ROPE-11 US-065
// @setups sp-cba
// @timeout 240
//
// PERF-02: "The loose rope of a hook in flight or falling (ROPE-11) ... costs each machine that
// makes it under 2.0 ms a frame, the engine's work and the mod's handler together ... until its
// hook lies still or has caught, with the 20 ropes of PERF-05 up where it flies too".
// 20 long ropes hang on M00's face. From 8 m p1 throws the long hook three times, and from 12 m
// fires the gun's long hook three times, at the foot of the face, where there is no edge: each
// misses. Every frame of p1's is held 18 ms (acceptance_m06, "meter"), so a display that caps the
// frame rate hides nothing. A flight's cost is the mean frame from the shot until the missed hook
// is laid, less the mean frame of the 2 s before the shot, p1 standing still with the hook in
// hand. The missed hook and its loose rope go before the next. The mean of the three throws and
// the mean of the three shots are each held under 2.0 ms; each reading is in the evidence.

private _m6 = call skd_lib_acceptance_m06;
private _m17 = call skd_lib_acceptance_m17;
call (_m6 get "cleanup");
private _top = call ((call skd_lib_acceptance_m00) get "scene");
private _g = _top - 18;
[_top] call (_m6 get "ropes");

// (body) Three misses by _how, "thrown" or "fired": the cost of each, ms.
private _cost = {
    params ["_how", "_g"];
    private _m6 = call skd_lib_acceptance_m06;
    private _m17 = call skd_lib_acceptance_m17;
    private _out = [];
    for "_n" from 1 to 3 do {
        private _at = [[100, 116.75], [100, 112.75]] select (_how isEqualTo "fired");
        [[_at select 0, _at select 1, _g], 0] call (_m17 get "standAt");
        if (_how isEqualTo "fired") then { ["p1", { [["agh_gunhook_long"]] call ((call skd_lib_acceptance_m17) get "kit") }] call skd_fnc_on; call (_m17 get "load") };
        ["p1", { [0.018] call ((call skd_lib_acceptance_m06) get "meter") }] call skd_fnc_on;
        private _still = [2] call (_m6 get "over");
        private _shot = if (_how isEqualTo "fired") then { [[100, 124.75, _g + 1.5]] call (_m17 get "fire") } else { ["p1", "agh_hook_long", [100, 124.75, _g + 1.5]] call ((call skd_lib_acceptance_m01) get "throw") };
        private _h = [20] call (_m17 get "laid");
        private _t1 = ["p1", { diag_tickTime }] call skd_fnc_on;
        private _t0 = (_shot select 0) select 0;
        private _fly = ["p1", { _this call ((call skd_lib_acceptance_m06) get "mean") }, [_t0, _t1]] call skd_fnc_on;
        ["p1", { call ((call skd_lib_acceptance_m06) get "meterStop") }] call skd_fnc_on;
        _out pushBack [_still, _fly, (_fly select 0) - (_still select 0)];
        ["server", { deleteVehicle (_this select 0); true }, [_h select 0]] call skd_fnc_on;
        ["p1", { (allMissionObjects "agh_loose_end") isEqualTo [] }, "the missed hook and its loose rope are gone", 5] call skd_fnc_waitUntil;
    };
    _out
};

{
    [format ["hooks %1", _x], {
        params ["_how", "_g", "_cost"];
        private _r = [_how, _g] call _cost;
        private _mean = 0;
        { _mean = _mean + (_x select 2) / 3 } forEach _r;
        [format ["hooks %1 among 20 ropes: per flight [[ms a frame before, frames], [ms a frame until laid, frames], cost ms]; the mean cost", _how], [_r, _mean]] call skd_fnc_evidence;
        { [(_x select 1) select 1, ">=", 15, format ["the flight is read over at least 15 frames (%1)", _how]] call skd_fnc_expect } forEach _r;
        [_mean, "<", 2.0, format ["a hook %1 costs under 2.0 ms a frame", _how]] call skd_fnc_expect;
    }, [_x, _g, _cost]] call skd_fnc_step;
} forEach ["thrown", "fired"];
