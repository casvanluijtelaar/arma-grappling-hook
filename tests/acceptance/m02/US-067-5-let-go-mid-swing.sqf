// @check US-067-5 Letting go mid-swing leaves the rope with the velocity p1 has, so it jumps off the wall
// @tags acceptance acceptance-m02 US-067 CLB-02 CLB-12 CLB-14 US-070
// @setups sp-cba sp-cba-ace dedicated-hc-cba dedicated-hc-cba-ace
// @timeout 150
//
// US-067 criterion 5, CLB-02 mid-swing. p1 hangs with its feet 4 m above the ground and pushes
// off; 0.35 s later, swinging out fast, it lets go with the key. Its speed across the ground over
// its last three frames on the rope and over its frames 2 to 5 off it (positions, so gravity,
// which acts up and down, does not enter) match within 0.5 m/s, SPK-08's bar, and it was moving
// at least 1 m/s; it lands out from the wall, further than the push off had taken it when it let
// go (US-070 criterion 3: let go swinging away, it falls outside). The game's fall then acts as
// on any fall (US-064's checks hold its damage); here the damage is read and not dealt.

private _acc = call skd_lib_acceptance_m02;
(call (_acc get "onRope")) params ["_top", "_anchor"];
private _g = getTerrainHeightASL [100, 122];

["push off and let go swinging out", {
    params ["_top", "_g"];
    private _acc = call skd_lib_acceptance_m02;
    [_g + 4, "slide"] call (_acc get "holdAt");
    ["p1", { call ((call skd_lib_acceptance_m00) get "recStart"); call ((call skd_lib_acceptance_m02) get "log") }] call skd_fnc_on;
    private _t0 = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_pushOff"] call skd_fnc_pressKey;
    ["p1", { diag_tickTime > (_this select 0) + 0.35 }, "0.35 s pass", 5, [_t0]] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_letGo"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "OFF", "p1 lets go", 2] call skd_fnc_expectOn;
    ["p1", { call ((call skd_lib_acceptance_m00) get "landed") }, "p1 lands", 15] call skd_fnc_waitUntil;
    private _r = ["p1", {
        params ["_t0"];
        call ((call skd_lib_acceptance_m00) get "recStop");
        private _rows = [_t0] call ((call skd_lib_acceptance_m02) get "since");
        private _i = _rows findIf { (_x select 1) isEqualTo "OFF" };
        if (_i < 4 || { _i + 5 >= count _rows }) exitWith { [] };
        private _h = { params ["_a", "_b"]; private _d = ((_b select 2) vectorDiff (_a select 2)); _d set [2, 0]; _d vectorMultiply (1 / (((_b select 0) - (_a select 0)) max 0.001)) };
        private _on = [_rows select (_i - 4), _rows select (_i - 1)] call _h;
        private _off = [_rows select (_i + 1), _rows select (_i + 4)] call _h;
        [_on, _off, vectorMagnitude (_on vectorDiff _off), 124.75 - (((_rows select (_i - 1)) select 2) select 1), 124.75 - ((getPosASL player) select 1), call ((call skd_lib_acceptance_m00) get "hits")]
    }, [_t0]] call skd_fnc_on;
    ["the let go: velocity across the ground on the rope, off it, their difference, out from the wall at the let go, out where it landed, the fall's hits", _r] call skd_fnc_evidence;
    [count _r, ">", 0, "the log holds the let go with frames on either side"] call skd_fnc_expect;
    _r params ["_on", "_off", "_diff", "_outAt", "_outLanded"];
    [vectorMagnitude _on, ">=", 1, "p1 was swinging out fast when it let go"] call skd_fnc_expect;
    [_diff, "<=", 0.5, "p1 leaves the rope with the velocity it had"] call skd_fnc_expect;
    [_outLanded, ">", _outAt + 0.3, "p1 jumps off the wall and lands further out"] call skd_fnc_expect;
}, [_top, _g]] call skd_fnc_step;
