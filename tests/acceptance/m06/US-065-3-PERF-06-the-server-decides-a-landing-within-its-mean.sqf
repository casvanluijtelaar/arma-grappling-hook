// @check US-065-3 Over 16 thrown hooks that catch and miss, the server takes under 1 ms on average to decide a landing
// @tags acceptance acceptance-m06 US-065 PERF-06 ROPE-03
// @setups sp-cba dedicated-hc-cba
// @timeout 270
//
// US-065 criterion 3 and PERF-06, "Deciding one catch or miss costs the server under 1 ms on average
// over the decisions of a run, on the machine the checks run on". On M17's scene "wall", a face
// 9 m high, p1 throws the long hook 16 times from 8.75 m, 0.25 m under the lip and at mid-face by
// turns, each 0.5 m further along the face. The server decides a landing by its own edge check,
// agh_fnc_findEdge (docs/thrown-hook.md, "The server's decision", step 3, after two distances), and
// then puts up the rope or lays the missed hook. The edge check is timed where it runs, in the
// call itself (acceptance_m06, "time"). It only answers, so each landing runs it 20 times and takes
// their mean: the game's clock moves in steps of about 1 ms. Each landing leaves one rope or one
// missed hook, which holds that nothing but an answer ran 20 times. At least 6 were catches and 6
// misses. The mean is held, PERF-06's target; the single readings are in the evidence, and the
// whole of each landing, what it puts up among it.

private _m6 = call skd_lib_acceptance_m06;
call (_m6 get "cleanup");
private _top = (call ((call skd_lib_acceptance_m17) get "wall")) select 0;
private _mean = { private _s = 0; { _s = _s + _x } forEach _this; _s / ((count _this) max 1) };

["landings", {
    params ["_top", "_mean"];
    private _m6 = call skd_lib_acceptance_m06;
    private _g = _top - 9;
    ["server", { ["agh_fnc_srvLanding"] call ((call skd_lib_acceptance_m06) get "time"); ["agh_fnc_findEdge", 20] call ((call skd_lib_acceptance_m06) get "time") }] call skd_fnc_on;
    private _left = [];
    for "_i" from 0 to 15 do {
        private _x = 96 + _i * 0.5;
        private _n = ["server", { count acc_m06_times }] call skd_fnc_on;
        private _catch = _i % 2 == 0;
        ["p1", [_x, 116, _g], 0] call skd_fnc_place;
        ["p1", "agh_hook_long", [_x, 124.75, _g + ([4, 8.75] select _catch)]] call ((call skd_lib_acceptance_m01) get "throw");
        ["server", { count acc_m06_times > (_this select 0) }, "the server ran the landing", 10, [_n]] call skd_fnc_waitUntil;
        _left pushBack (["server", { [count (allMissionObjects "agh_anchor"), count (allMissionObjects "agh_hook_holder")] }] call skd_fnc_on);
        ["server", { call ((call skd_lib_acceptance_m06) get "clear") }] call skd_fnc_on;
        ["server", { (allMissionObjects "agh_anchor") isEqualTo [] }, "the landing's rope is gone", 5] call skd_fnc_waitUntil;
    };
    private _all = ["server", { +acc_m06_times }] call skd_fnc_on;
    private _dec = (_all select { (_x select 0) isEqualTo "agh_fnc_findEdge" }) apply { _x select 1 };
    private _r = _all select { (_x select 0) isEqualTo "agh_fnc_srvLanding" };
    private _said = _r apply { (_x select 2) param [2, "none"] };
    ["the decisions, ms; the landings: [ms in all less 19 of the 20 edge checks, decided, reason]; [ropes, missed hooks] each left; the mean ms of a decision", [_dec, _r apply { [(_x select 1) - 19 * (_dec param [_r find _x, 0]), (_x select 2) param [2, "none"], (_x select 2) param [3, ""]] }, _left, _dec call _mean]] call skd_fnc_evidence;
    [_left findIf { (_x select 0) + (_x select 1) != 1 }, "==", -1, "a landing leaves one rope or one missed hook, so what was timed only answers"] call skd_fnc_expect;
    [{ _x isEqualTo "catch" } count _said, ">=", 6, "at least 6 of the landings are catches"] call skd_fnc_expect;
    [{ _x isEqualTo "miss" } count _said, ">=", 6, "at least 6 of the landings are misses"] call skd_fnc_expect;
    [count _dec, ">=", 16, "every landing's decision was timed"] call skd_fnc_expect;
    [_dec call _mean, "<", 1, "the server decides a landing in under 1 ms on average"] call skd_fnc_expect;
    ["server", { call ((call skd_lib_acceptance_m06) get "giveBack") }] call skd_fnc_on;
}, [_top, _mean]] call skd_fnc_step;
