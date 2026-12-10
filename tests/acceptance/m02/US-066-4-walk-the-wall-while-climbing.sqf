// @check US-066-4 While walking the wall p1 can climb up, climb down and slide; climbing toward the top the swing narrows with the rope and p1 reaches the top straight below the anchor
// @tags acceptance acceptance-m02 US-066 CLB-11 CLB-14 CLB-06
// @setups sp-cba sp-cba-ace
// @timeout 200
//
// US-066 criterion 4. p1 hangs with 6 m of rope above its hands and holds move right until
// gravity holds it; holding it on, it holds climb down 2 s (at least 0.4 m lower), then slide
// 0.5 s (at least 1 m lower), each moving it while it walks; then climb up until it is at the top.
// While it climbs up with move right held, how far it stands to the side of the anchor shrinks
// (over the last 2 s before the top less than half of the first 2 s), and it reaches AT_TOP
// within 0.1 m of straight below the anchor across the face, and holds still there.

private _acc = call skd_lib_acceptance_m02;
(call (_acc get "onRope")) params ["_top", "_anchor"];
private _ax = (["server", { getPosASL (_this select 0) }, [_anchor]] call skd_fnc_on) select 0;

["walking the wall, p1 climbs down, slides and climbs up to the top", {
    params ["_top", "_ax"];
    [_top - 6 - 1.6] call ((call skd_lib_acceptance_m02) get "holdAt");
    private _t0 = ["p1", { call ((call skd_lib_acceptance_m02) get "log"); diag_tickTime }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_moveRight", "down"] call skd_fnc_pressKey;
    ["p1", { diag_tickTime > (_this select 0) + 3 && { call ((call skd_lib_acceptance_m02) get "still") } }, "p1 walks until gravity holds it", 40, [_t0]] call skd_fnc_waitUntil;
    {
        _x params ["_key", "_secs", "_lower"];
        private _z = ["p1", { (getPosASL player) select 2 }] call skd_fnc_on;
        ["p1", "Grappling hooks", _key, "down"] call skd_fnc_pressKey;
        private _t = ["p1", { diag_tickTime }] call skd_fnc_on;
        ["p1", { diag_tickTime > (_this select 0) + (_this select 1) }, format ["%1 held %2 s", _key, _secs], _secs + 5, [_t, _secs]] call skd_fnc_waitUntil;
        ["p1", "Grappling hooks", _key, "up"] call skd_fnc_pressKey;
        private _dz = _z - (["p1", { (getPosASL player) select 2 }] call skd_fnc_on);
        [format ["%1 while walking: m lower", _key], _dz] call skd_fnc_evidence;
        [_dz, ">=", _lower, format ["walking the wall, %1 takes p1 down", _key]] call skd_fnc_expect;
    } forEach [["agh_climbDown", 2, 0.4], ["agh_slide", 0.5, 1]];
    private _t1 = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", "Grappling hooks", "agh_climbUp", "down"] call skd_fnc_pressKey;
    ["p1", { player getVariable ["agh_climbState", "OFF"] }, "==", "AT_TOP", "walking the wall, p1 climbs up to the top", 120] call skd_fnc_expectOn;
    private _t2 = ["p1", { diag_tickTime }] call skd_fnc_on;
    ["p1", { diag_tickTime > (_this select 0) + 2 }, "2 s at the top with both keys held", 5, [_t2]] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_climbUp", "up"] call skd_fnc_pressKey;
    ["p1", "Grappling hooks", "agh_moveRight", "up"] call skd_fnc_pressKey;
    private _r = ["p1", {
        params ["_t1", "_t2", "_ax"];
        private _acc = call skd_lib_acceptance_m02;
        private _side = { selectMax (_this apply { abs (((_x select 2) select 0) - _ax) }) };
        [([_t1, _t1 + 2] call (_acc get "since")) call _side, ([_t2 - 2, _t2] call (_acc get "since")) call _side, ((getPosASL player) select 0) - _ax, ([_t2 + 0.5] call (_acc get "since")) apply { _x select 1 } select { _x isNotEqualTo "AT_TOP" }]
    }, [_t1, _t2, _ax]] call skd_fnc_on;
    ["climbing up while walking: [most to the side over the first 2 s, over the last 2 s before the top, side at the top, states off AT_TOP after it]", _r] call skd_fnc_evidence;
    [(_r select 1), "<", 0.5 * (_r select 0), "the swing narrows as p1 climbs toward the top"] call skd_fnc_expect;
    [abs (_r select 2), "<=", 0.1, "p1 reaches the top straight below the anchor"] call skd_fnc_expect;
    [_r select 3, "==", [], "p1 stays AT_TOP"] call skd_fnc_expect;
}, [_top, _ax]] call skd_fnc_step;
