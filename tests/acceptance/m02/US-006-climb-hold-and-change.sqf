// @check US-006 On a rope p1 climbs up, climbs down and slides while it holds the key, hangs still when it lets go, and changes between them at any point without leaving the rope
// @tags acceptance acceptance-m02 US-006 CLB-01 CLB-10 CTL-01
// @setups sp-cba
// @timeout 120
//
// US-006 criteria 1 to 3. The set speeds are the backend's to test; the check holds the direction, and
// that sliding is the faster way down.

private _m2 = call skd_lib_acceptance_m02;
[] call ((call skd_lib_acceptance_m14) get "begin");
(call (_m2 get "onRope")) params ["_top"];
["p1", { call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
acc_m14_rates = [];

{
    _x params ["_key", "_state", "_sign", "_secs"];
    [format ["%1 held %2 s, then let go", _key, _secs], {
        params ["_key", "_state", "_sign", "_secs"];
        private _a = ["p1", { [diag_tickTime, (getPosASL player) select 2] }] call skd_fnc_on;
        ["p1", "Grappling hooks", _key, "down"] call skd_fnc_pressKey;
        ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", _state, format ["%1 puts p1 %2", _key, _state], 3] call skd_fnc_expectOn;
        ["p1", { diag_tickTime > _this select 0 }, "the key is held", 15, [(_a select 0) + _secs]] call skd_fnc_waitUntil;
        private _b = ["p1", { [diag_tickTime, (getPosASL player) select 2] }] call skd_fnc_on;
        ["p1", "Grappling hooks", _key, "up"] call skd_fnc_pressKey;
        private _rate = _sign * ((_b select 1) - (_a select 1)) / ((_b select 0) - (_a select 0));
        acc_m14_rates pushBack _rate;
        [_rate, ">", 0.2, format ["%1 moves p1 its way, m/s", _key]] call skd_fnc_expect;
        ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "HOLDING", "letting the key go holds", 3] call skd_fnc_expectOn;
        ["p1", { call ((call skd_lib_acceptance_m02) get "still") }, "p1 hangs still", 10] call skd_fnc_waitUntil;
    }, _x] call skd_fnc_step;
} forEach [["agh_climbDown", "CLIMBING_DOWN", -1, 4], ["agh_slide", "SLIDING", -1, 1.5], ["agh_climbUp", "CLIMBING_UP", 1, 4], ["agh_slide", "SLIDING", -1, 1], ["agh_climbUp", "CLIMBING_UP", 1, 2]];

["p1 stays where it is with no key held, and never left the rope", {
    params ["_t0"];
    ["the speeds of each, m/s", acc_m14_rates] call skd_fnc_evidence;
    [acc_m14_rates select 1, ">", 2 * (acc_m14_rates select 0), "sliding goes down faster than climbing down"] call skd_fnc_expect;
    private _p = ["p1", { [diag_tickTime, getPosASL player] }] call skd_fnc_on;
    ["p1", { diag_tickTime > (_this select 0) + 5 }, "5 s pass", 10, _p] call skd_fnc_waitUntil;
    ["p1", { (getPosASL player) distance (_this select 1) }, "<", 0.03, "p1 hangs where it stopped", 1, _p] call skd_fnc_expectOn;
    ["p1", { count (([_this select 0] call ((call skd_lib_acceptance_m02) get "since")) select { !(_x select 5) }) }, "==", 0, "no frame has p1 off the rope", 1, [_t0]] call skd_fnc_expectOn;
}, [_t0]] call skd_fnc_step;
