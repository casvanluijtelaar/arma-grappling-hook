// @check ROPE-01 While p1 is on the rope the rope it draws runs from the lip to p1's drawn hip and straight down from there, at rest, climbing, held to the side of the wall and swung off it
// @tags acceptance acceptance-m05 ROPE-01 CLB-14 MP-01
// @setups sp-cba sp-cba-ace
// @timeout 120
//
// ROPE-01: while a player is on the rope it runs to their hip, as to a harness, and hangs down from
// there: taut from the lip to the hip, and from the hip straight down for the rest of its length.
// docs/climbing.md, "The rope at the hip": the rope is tied to the left hip. Each frame p1's machine
// logs the points it draws the rope through (agh_ropeDrawn, spec/07-tech-stack.md, section 6.4) and
// where the game draws p1's pelvis and left hip joint (selections pelvis and leftupleg). In every
// frame, at rest 6 m below the top, climbing down 1.5 m, walked to the side until gravity holds p1,
// and through a push off and its swing back:
// 1. the drawn rope passes within 0.3 m of p1's hip, the nearer of the two: the hip's own half
//    width and, moving, the frame between the log and the draw;
// 2. below the hip the rope hangs straight down: its points down to 0.5 m above the rope's lowest
//    one lie within 0.1 m, across the ground, of the point it leaves the hip by.

private _acc = call skd_lib_acceptance_m02;
(call (_acc get "onRope")) params ["_top", "_anchor"];

["p1", {
    params ["_a"];
    acc_m05_ropeLog = [];
    acc_m05_ropeA = _a;
    acc_m05_ropeEh = addMissionEventHandler ["EachFrame", {
        private _pts = acc_m05_ropeA getVariable ["agh_ropeDrawn", []];
        if (count _pts < 3 || { count acc_m05_ropeLog >= 6000 }) exitWith {};
        private _hips = ["pelvis", "leftupleg"] apply { player modelToWorldVisualWorld (player selectionPosition _x) };
        private _near = 1e9;
        private _at = [];
        private _iAt = 0;
        for "_i" from 1 to (count _pts - 1) do {
            private _p = _pts select (_i - 1);
            private _q = _pts select _i;
            private _d = _q vectorDiff _p;
            private _l = _d vectorDotProduct _d;
            {
                private _t = if (_l < 0.0001) then { 0 } else { ((((_x vectorDiff _p) vectorDotProduct _d) / _l) max 0) min 1 };
                private _c = _p vectorAdd (_d vectorMultiply _t);
                private _dist = _c distance _x;
                if (_dist < _near) then { _near = _dist; _at = _c; _iAt = _i };
            } forEach _hips;
        };
        private _low = selectMin (_pts apply { _x select 2 });
        private _below = (_pts select [_iAt + 1, count _pts]) select { (_x select 2) < (_at select 2) - 0.3 && { (_x select 2) > _low + 0.5 } };
        // Straight down: the points below against the first of them.
        private _off = 0;
        if (count _below > 1) then { private _f = _below select 0; { _off = _off max (_x distance2D _f) } forEach _below; _off = _off max (_f distance2D ([_at, (call { [acc_m05_ropeA] call agh_fnc_ropeHands })] select (([acc_m05_ropeA] call agh_fnc_ropeHands) isNotEqualTo []))) };
        acc_m05_ropeLog pushBack [diag_tickTime, player getVariable ["agh_climbState", "OFF"], _near, _off, count _below];
    }];
    true
}, [_anchor]] call skd_fnc_on;
[{ if (!isNil "acc_m05_ropeEh") then { removeMissionEventHandler ["EachFrame", acc_m05_ropeEh]; acc_m05_ropeEh = nil } }, [], "p1"] call skd_fnc_cleanup;

private _judge = {
    params ["_what", "_t0"];
    private _r = ["p1", {
        params ["_t0"];
        private _rows = acc_m05_ropeLog select { (_x select 0) >= _t0 };
        private _states = [];
        { _states pushBackUnique (_x select 1) } forEach _rows;
        [count _rows, selectMax (_rows apply { _x select 2 }), selectMax (_rows apply { _x select 3 }), selectMin (_rows apply { _x select 4 }), _states]
    }, [_t0]] call skd_fnc_on;
    [format ["%1: [frames, the most the drawn rope passed from p1's drawn hip m, the most it left straight down below it m, least points below, climb states]", _what], _r] call skd_fnc_evidence;
    [_r select 0, ">", 5, format ["%1: p1 draws the rope", _what]] call skd_fnc_expect;
    [_r select 3, ">", 1, format ["%1: the rope goes on below p1's hip", _what]] call skd_fnc_expect;
    [_r select 1, "<=", 0.3, format ["%1: the rope runs to p1's hip", _what]] call skd_fnc_expect;
    [_r select 2, "<=", 0.1, format ["%1: below p1's hip the rope hangs straight down", _what]] call skd_fnc_expect;
};
private _now = { ["p1", { diag_tickTime }] call skd_fnc_on };

["at rest and climbing down", {
    params ["_top", "_judge", "_now"];
    private _acc = call skd_lib_acceptance_m02;
    [_top - 6 - 1.0] call (_acc get "holdAt");
    private _t = call _now;
    ["p1", { diag_tickTime > (_this select 0) + 1 }, "1 s at rest", 5, [_t]] call skd_fnc_waitUntil;
    ["at rest", _t] call _judge;
    _t = call _now;
    [_top - 7.5 - 1.0, "down"] call (_acc get "holdAt");
    ["climbing down 1.5 m", _t] call _judge;
}, [_top, _judge, _now]] call skd_fnc_step;

["walked to the side and swung off the wall", {
    params ["_judge", "_now"];
    private _acc = call skd_lib_acceptance_m02;
    private _t = call _now;
    ["p1", "Grappling hooks", "agh_moveRight", "down"] call skd_fnc_pressKey;
    ["p1", { diag_tickTime > (_this select 0) + 3 && { call ((call skd_lib_acceptance_m02) get "still") } }, "p1 walks until gravity holds it", 40, [_t]] call skd_fnc_waitUntil;
    ["p1", "Grappling hooks", "agh_moveRight", "up"] call skd_fnc_pressKey;
    ["walking to the side and held there", _t] call _judge;
    ["p1", { diag_tickTime > (_this select 0) + 1.5 && { call ((call skd_lib_acceptance_m02) get "still") } }, "p1 comes to rest", 25, [call _now]] call skd_fnc_waitUntil;
    ([[], 4] call (_acc get "push")) params ["_t1"];
    ["a push off and the swing back", _t1] call _judge;
}, [_judge, _now]] call skd_fnc_step;
